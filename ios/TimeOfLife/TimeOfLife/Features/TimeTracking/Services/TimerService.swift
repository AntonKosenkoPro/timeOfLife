// swiftlint:disable file_length
import Foundation
import UIKit

import LifioLiveActivityCore

/// Orchestrates the timer against the local database (local-first-store spec).
///
/// The service is the single entry point for view models. It writes only to
/// `LocalStore` — the device is the source of truth. Remote propagation is the
/// responsibility of the background `SyncController` (the outbox row is
/// written in the same transaction as the state change), so there is no
/// remote-push path here.
/// A handoff gate the adoption coordinator implements
/// (optional-account-sync): while a guest-to-account commit is in flight,
/// tracker writes against the retired guest dataset throw
/// `LocalStoreError.datasetRetired`. Stop is serialized through this gate —
/// it waits for the handoff decision, then retries against the rebound
/// store — so a Stop racing adoption lands exactly once in the intended
/// dataset instead of failing or double-writing.
protocol AdoptionHandoffGate: Sendable {
    /// Waits until no handoff commit is in flight (returns immediately
    /// when idle or when the handoff was cancelled). MainActor-bound: the
    /// flag + waiter state lives on the coordinator's isolation, so only
    /// MainActor callers may settle — enforced by the compiler, not by
    /// convention.
    @MainActor
    func settleHandoff() async
}

@MainActor
final class TimerService: ObservableObject {
    let store: LocalStore
    private let liveActivities: LiveActivityControlling
    /// Set by the composition root while a guest-to-account adoption is
    /// possible. Nil in ordinary account use (no handoff can fence the
    /// store, so Stop never waits).
    var handoffGate: (any AdoptionHandoffGate)?
    /// Notification surface for the linked-stop commit event (day-planner
    /// 14.2). Production uses `.default`; tests inject a private center so
    /// global posts from parallel suites cannot reload VMs under test.
    private let notifications: NotificationCenter

    init(
        store: LocalStore,
        liveActivities: LiveActivityControlling = LiveActivityService {
            UIApplication.shared.applicationState == .active
        },
        notifications: NotificationCenter = .default
    ) {
        self.store = store
        self.liveActivities = liveActivities
        self.notifications = notifications
    }

    /// Starts (or rewrites) the persisted running draft for the given
    /// trimmed text, ordered category snapshot, and notes snapshot (D3/D4)
    /// so it survives a crash and is readable by widgets and lock-screen
    /// Controls.
    ///
    /// Also mirrors the run on the Live Activity (live-activities spec):
    /// the singleton guard inside makes rewrites (mid-run retags, crash
    /// relaunches with the same text) safe no-ops.
    ///
    /// `plannerTaskID` carries a one-tap Start link (day-planner D3); nil
    /// (the ordinary path) preserves an existing link instead of clearing
    /// it, so mid-run rewrites never detach a linked run.
    func startTimerDraft(text: String, categoryIDs: [String], notes: String = "", startedAt: Date = Date(), plannerTaskID: String? = nil) async throws {
        try await store.saveTimerDraft(activityText: text, categoryIDs: categoryIDs, startedAt: startedAt, notes: notes, plannerTaskID: plannerTaskID)
        // Any committed Start flips the planner's `timerActive`: the
        // embedded wide pane never re-appears, so it needs the event
        // (linked or ordinary alike).
        notifications.post(name: .plannerTimerMutationCommitted, object: nil)
        await liveActivities.runStarted(
            text: text,
            iconSymbol: firstIconSymbol(for: categoryIDs),
            startedAt: startedAt,
            categoryChips: categoryChips(for: categoryIDs)
        )
        BackgroundReapScheduler.scheduleReapCheck()
    }

    /// Starts a planner task in one tap (day-planner D4): atomically claims
    /// the running draft for the task, or reports false when a run is
    /// already active, pending, or awaiting a Stop retry — a second Start
    /// never replaces anything at the mutation boundary. The caller stays
    /// usable (no navigation, no error banner) on false; only a real
    /// persistence failure throws. The task's name, ordered categories, and
    /// notes are copied into the draft (day-planner §15).
    func startLinkedTask(name: String, categoryIDs: [String], notes: String, taskID: String, startedAt: Date) async throws -> Bool {
        let claimed = try await store.claimTimerDraft(
            activityText: name,
            categoryIDs: categoryIDs,
            startedAt: startedAt,
            notes: notes,
            plannerTaskID: taskID
        )
        guard claimed else { return false }
        await liveActivities.runStarted(
            text: ActivityName.normalized(name),
            iconSymbol: firstIconSymbol(for: categoryIDs),
            startedAt: startedAt,
            categoryChips: categoryChips(for: categoryIDs)
        )
        BackgroundReapScheduler.scheduleReapCheck()
        return true
    }

    /// Rewrites the running draft's live category snapshot (a mid-run
    /// retag) and — when the run is linked to a planner task — the task's
    /// ordered set in the same chokepoint transaction with the single
    /// `retag` outbox row (day-planner 15.2, Track→task direction). The
    /// locked text, notes, and `started_at` are untouched; no draft-sync
    /// row is queued. The Live Activity chips re-mirror from the new set
    /// (mid-run retag refreshes chips in place). A linked run posts the
    /// task-converged event so the planner snapshot refreshes in place
    /// (day-planner 16.4); unlinked runs converge no task and post nothing.
    func retagRunningDraft(_ categoryIDs: [String]) async throws {
        let linked = try await store.timerDraft()?.plannerTaskID != nil
        try await store.updateRunningDraftCategories(categoryIDs, operationID: await store.newRecordID())
        // Posted before the re-mirror (which needs a start anchor the
        // store write never requires): the task already converged above.
        if linked {
            notifications.post(name: .plannerTaskConverged, object: nil)
        }
        guard let draft = try await store.timerDraft(), let startedAt = draft.startedAt else { return }
        await liveActivities.runStarted(
            text: draft.activityText,
            iconSymbol: firstIconSymbol(for: draft.categoryIDs),
            startedAt: startedAt,
            categoryChips: categoryChips(for: draft.categoryIDs)
        )
    }

    /// Rewrites only the persisted running draft's live notes snapshot (a
    /// mid-run notes save) and — when the run is linked to a planner task —
    /// the task's notes in the same chokepoint transaction with the single
    /// `notes` outbox row (day-planner 15.2, Track→task direction). The
    /// locked text, categories, and `started_at` are untouched. A linked
    /// run posts the task-converged event so the planner snapshot refreshes
    /// in place (day-planner 16.4); unlinked runs post nothing.
    func updateTimerDraftNotes(_ notes: String) async throws {
        let linked = try await store.timerDraft()?.plannerTaskID != nil
        try await store.updateRunningDraftNotes(notes, operationID: await store.newRecordID())
        if linked {
            notifications.post(name: .plannerTaskConverged, object: nil)
        }
    }

    /// Rewrites only the persisted draft's start time (a mid-run backdate)
    /// and re-anchors the Live Activity on the same singleton (chips and
    /// icon unchanged). The locked text, categories, and notes are
    /// untouched. The re-anchor fires whether or not the store write
    /// succeeds, so the Island matches the in-memory elapsed the Track
    /// screen shows (Track's own Stop derives from that same in-memory
    /// start). Two caveats, both confined to the failed-write path: the
    /// Island Stop intent derives its entry from the persisted draft, so
    /// after a failed write it keeps ticking from — and would save — the
    /// stale anchor until the next successful persist converges everything. No outbox row is written
    /// (Stop enqueues the single entry create).
    func updateTimerDraftStartedAt(_ startedAt: Date) async throws {
        do {
            try await store.updateTimerDraftStartedAt(startedAt)
        } catch {
            await liveActivities.runStartChanged(startedAt: startedAt)
            throw error
        }
        await liveActivities.runStartChanged(startedAt: startedAt)
    }

    /// The persisted running-timer draft, or nil when no timer is running.
    /// Read on app launch to resume the running-timer UI after a crash or
    /// relaunch (local-first-store spec).
    func runningTimerDraft() async throws -> RunningTimerDraft? {
        try await store.timerDraft()
    }

    /// Resolves everything Track's first paint needs in one query batch
    /// (steady-track-launch): recents, the full name list, the category
    /// map, and the persisted running draft. The launch gate preloads it
    /// before mounting the shell; `TrackViewModel.load()` consumes the
    /// same snapshot. Pure reads — no writes, no side effects.
    func loadSnapshot(recentsLimit: Int) async throws -> TrackSnapshot {
        let recents = try await store.recents(limit: recentsLimit).map(ExactName.init(storeRecent:))
        let allNames = try await store.allActivityNames().map(ExactName.init(storeRecent:))
        let categories = Dictionary(uniqueKeysWithValues: try await store.categories().map { ($0.id, $0) })
        let draft = try await store.timerDraft()
        let restoredName = draft.flatMap { $0.activityText.isEmpty ? nil : $0.activityText }
        return TrackSnapshot(
            recents: recents,
            allNames: allNames,
            categories: categories,
            draft: draft,
            restoredName: restoredName
        )
    }

    /// The receipt for one successfully completed stop
    /// (preserve-running-notes-on-live-stop D1/D2): proves an actual
    /// created/idempotently-existing entry with an atomically completed
    /// entry/outbox/draft-clear transition. Only a receipt binds the
    /// post-stop notes decision — a no-op, gated, or failed stop produces
    /// none. Timing is authoritative: later notes review, editing, or
    /// resolution never moves it.
    struct StopReceipt: Equatable, Sendable {
        /// The completed entry's UUID — the exact identity for later notes
        /// updates (never the newest row or a timer name).
        var entryID: String
        /// The run's start anchor (replacement-run identity).
        var runStartedAt: Date
        /// The recorded end time (authoritative for review and writes).
        var endedAt: Date
        var durationSeconds: Int
        /// The account file the entry landed in (fences later notes writes).
        var accountUserID: String?
    }

    /// A stop that completed nothing (no entry created, no draft cleared).
    /// The caller surfaces the existing recoverable error and keeps the
    /// run retryable; the Live Activity is NOT ended (no false Saved card).
    enum StopError: Error, Equatable {
        /// The entry write produced no created/idempotently-existing record
        /// (invalid text or a nonthrowing persistence failure).
        case notCompleted
    }

    /// Stops the running timer: atomically saves the completed entry (with
    /// the draft's final notes) in one transaction with its single outbox
    /// row and clears the persisted running draft, then ends the Live
    /// Activity with the Saved card (live-activities spec) — every Stop
    /// path (Track, retry, Island link) flows through here, so this is the
    /// single end call site. Returns the success receipt; throws (leaving
    /// the draft for retry) when no entry was actually created.
    /// `entryID` reuses one completion identity across retries of a single
    /// logical stop (nil generates a fresh one); a replay of an already
    /// committed id converges without a second entry or outbox row.
    /// Category ids that vanished mid-run (deleted elsewhere while timing)
    /// are pruned with the remainder kept — a stop never fails on a dead tag.
    @discardableResult
    func stopTimerDraft(
        text: String,
        categoryIDs: [String],
        startedAt: Date,
        endedAt: Date = Date(),
        notes: String = "",
        entryID: String? = nil
    ) async throws -> StopReceipt {
        do {
            return try await stopTimerDraftOnce(
                text: text, categoryIDs: categoryIDs, startedAt: startedAt,
                endedAt: endedAt, notes: notes, entryID: entryID
            )
        } catch let error as LocalStore.LocalStoreError where error == .datasetRetired {
            // Stop raced the adoption commit: the guest dataset retired
            // after this stop read it (or before it ran). Only a gated
            // service can settle the handoff — an ungated one (tests,
            // previews) has no commit to wait for, so the fence cannot
            // lift: surface the error instead of retrying blind against
            // a fence that is still up.
            //
            // The fence exists only post-claim, and the claim sets the
            // gate flag in the same MainActor turn — so at this catch the
            // commit is always in flight (or just finished and the waiters
            // resume after the rebind): `settleHandoff` cannot no-op
            // through the staging window, which never fences. A `.notBound`
            // from the retry (rebind failed between settle and retry) is
            // intentionally unmapped: the store is genuinely unbound and
            // the caller surfaces it as a retryable unknown.
            guard let gate = handoffGate else { throw error }
            await gate.settleHandoff()
            let remapped = try await remappedForCurrentDataset(categoryIDs)
            return try await stopTimerDraftOnce(
                text: text, categoryIDs: remapped, startedAt: startedAt,
                endedAt: endedAt, notes: notes, entryID: entryID
            )
        }
    }

    /// Category ids that survived adoption keep working unchanged; ids
    /// retired by the category mapping resolve to their destination
    /// counterparts. Unknown ids still prune (the existing stop rule).
    /// Throwing (never a silent empty map): a mapping read fails only on
    /// queue/binding failures, which the retry must surface as retryable —
    /// collapsing the throw into "no mapping" would let the stale guest
    /// ids fall through to the prune filter and save the entry with all
    /// category attribution silently lost.
    private func remappedForCurrentDataset(_ categoryIDs: [String]) async throws -> [String] {
        let map = try await store.adoptedCategoryMapping()
        guard !map.isEmpty else { return categoryIDs }
        return categoryIDs.compactMap { map[$0] ?? $0 }
    }

    private func stopTimerDraftOnce(
        text: String,
        categoryIDs: [String],
        startedAt: Date,
        endedAt: Date = Date(),
        notes: String = "",
        entryID: String? = nil
    ) async throws -> StopReceipt {
        let existing = Set(try await store.categories().map(\.id))
        let pruned = categoryIDs.filter { existing.contains($0) }
        let durationSeconds = Int(endedAt.timeIntervalSince(startedAt))
        let stopEntryID: String
        if let entryID {
            stopEntryID = entryID
        } else {
            stopEntryID = await store.newRecordID()
        }
        // The planner link rides the persisted draft (day-planner D3): when
        // the stopping run started from a task, the same transaction saves
        // the entry and completes exactly that task. Ordinary runs carry no
        // link and stop exactly as before.
        let plannerLink: LocalStore.PlannerStopLink?
        if let taskID = try await store.timerDraft()?.plannerTaskID {
            plannerLink = LocalStore.PlannerStopLink(
                taskID: taskID,
                operationID: await store.newRecordID(),
                completedOn: PlannerCivilDate.today()
            )
        } else {
            plannerLink = nil
        }
        let entry = TimeEntry(
            id: stopEntryID,
            activityText: text,
            startedAt: startedAt,
            endedAt: endedAt,
            durationSeconds: durationSeconds,
            categoryIDs: pruned,
            notes: notes
        )
        let mutation = try await store.stopRunningTimer(entry, plannerLink: plannerLink)
        guard case let .created(saved) = mutation else {
            throw StopError.notCompleted
        }
        // Any committed Stop flips the planner's `timerActive` back: tell the
        // planner projection to reload so the Track progress control and
        // the embedded wide pane refresh in place (day-planner 14.2,
        // extended to ordinary stops — the compact pushed Today reloads on
        // appear, the embedded wide pane never re-appears).
        notifications.post(name: .plannerTimerMutationCommitted, object: nil)
        await liveActivities.runEnded(startedAt: startedAt, durationSeconds: durationSeconds)
        BackgroundReapScheduler.cancelReapCheck()
        return StopReceipt(
            entryID: saved.id,
            // A replay converges on the already-committed row: its stored
            // timing is authoritative, never the retry's fresh clock.
            runStartedAt: saved.startedAt,
            endedAt: saved.endedAt ?? endedAt,
            durationSeconds: saved.durationSeconds ?? durationSeconds,
            accountUserID: await store.boundUserID
        )
    }

    /// Rewrites ONLY the notes of one exact existing entry (the post-stop
    /// review confirm path): preserves the entry's latest other fields and
    /// enqueues an ordinary outbox update. Returns false when the target is
    /// missing (never recreated) or the write is not strictly newer — the
    /// caller retains the reviewed text for correction/retry instead of
    /// reporting success.
    func updateEntryNotes(id: String, notes: String, now: Date = Date()) async throws -> Bool {
        try await store.updateEntryNotes(id: id, notes: notes, now: now)
    }

    /// Discards the running draft WITHOUT saving an entry, ends live
    /// activities immediately with no Saved card, and cancels the background
    /// reap chain (account-deletion cleanup: the deleted account's timer
    /// ends silently — no stop-created entry, no outbox mutation, no Saved
    /// face). The caller gates this on the deleted account: it must never
    /// run while another account is active.
    func discardTimerDraftForDeletedAccount() async {
        try? await store.clearTimerDraft()
        await liveActivities.endOrphanedActivities(knownDurationSeconds: nil)
        BackgroundReapScheduler.cancelReapCheck()
    }

    /// Re-mirrors an already-persisted run on the Live Activity without
    /// touching the draft (cold-start/restore path: `load()` revives
    /// `.running` from storage, and a fresh `request()` is the only thing
    /// that brings the Island back — restores never pass through
    /// `beginRunning`). The singleton guard inside makes repeats and
    /// already-live activities safe no-ops. Never throws: ActivityKit
    /// failures must not break loading Track.
    func refreshLiveActivity(text: String, categoryIDs: [String], startedAt: Date) async {
        await liveActivities.runStarted(
            text: text,
            iconSymbol: firstIconSymbol(for: categoryIDs),
            startedAt: startedAt,
            categoryChips: categoryChips(for: categoryIDs)
        )
    }
    /// Ends live activities whose persisted draft is gone (stopped from
    /// the Island — the intent can't end them itself, so the app reaps
    /// them on contact: Darwin signal, foreground, load-reconcile, and
    /// the background reap task). A present draft means the run is
    /// genuinely active: nothing is orphaned, nothing ends. Never throws.
    ///
    /// Fail-closed on read errors: `try? … == nil` would mistake a
    /// transient DB failure for "no draft" and dismiss a live Island —
    /// the exact blank-island report from the device.
    ///
    /// Nil-duration resolution (entry-recency heuristic): a nil caller
    /// duration means the stop arrived without one (catch-up sweep) — the
    /// most recent entry is then consulted, and when it ended within the
    /// last 10 minutes its true duration drives the Saved card; an older
    /// or absent entry keeps the silent immediate dismiss.
    ///
    /// Self-consistency: an in-app stop ends activities synchronously in
    /// `runEnded`, so a later sweep finds nothing live and no-ops; a crash
    /// between save and end leaves draft-nil + a recent entry + a live
    /// activity, which CORRECTLY yields the Saved card here. No marker
    /// file or new state — the entry is the record.
    func endOrphanedActivities(knownDurationSeconds: Int? = nil) async {
        let draft: RunningTimerDraft?
        do {
            draft = try await store.timerDraft()
        } catch {
            return
        }
        guard draft == nil else { return }
        var duration = knownDurationSeconds
        if duration == nil {
            duration = await recentlyEndedDuration()
        }
        await liveActivities.endOrphanedActivities(knownDurationSeconds: duration)
    }

    /// The recency window for the reap heuristic: only an entry that
    /// ended this recently counts as the orphan's Saved-card duration.
    private static let reapRecencySeconds = 600.0

    /// The entry-recency heuristic: the latest entry's duration when it
    /// ended within `reapRecencySeconds`, else nil. Fail-closed: any read
    /// error (or missing timing) yields nil — the silent dismiss path.
    private func recentlyEndedDuration() async -> Int? {
        guard let latest = try? await store.latestEntry(),
              let endedAt = latest.endedAt,
              let durationSeconds = latest.durationSeconds
        else { return nil }
        let now = Date()
        guard endedAt <= now, now.timeIntervalSince(endedAt) <= Self.reapRecencySeconds else { return nil }
        return durationSeconds
    }

    /// Ordered chips for the draft's category snapshot, in draft order;
    /// unknown ids drop (same prune rule as stop). Icons resolve through
    /// the validated display symbol, so the extension renders them as-is.
    /// Feeds the expanded Island chip row.
    private func categoryChips(for categoryIDs: [String]) async -> [LiveCategoryChip] {
        guard let all = try? await store.categories() else { return [] }
        let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })
        return categoryIDs.compactMap { id in
            guard let match = byID[id] else { return nil }
            return LiveCategoryChip(
                name: match.name,
                iconSymbol: CatalogIcon(validated: match.icon).displaySymbol
            )
        }
    }

    /// The first-position category's display icon for the Live Activity
    /// (recents-chip rule), or `"timer"` when the run has no categories
    /// or the category is unknown locally.
    private func firstIconSymbol(for categoryIDs: [String]) async -> String {
        guard let firstID = categoryIDs.first,
              let match = (try? await store.categories())?.first(where: { $0.id == firstID })
        else { return "timer" }
        return CatalogIcon(validated: match.icon).displaySymbol
    }
}
