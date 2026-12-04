// swiftlint:disable file_length
// (hosts both the guarded reload contract and the reconcile paths;
// splitting the VM is future work, not this change.)
import Combine
import Foundation
import SwiftUI

/// View model for the Track capture screen: owns the `TrackState` machine and ticker; persistence via `TimerService`.
@MainActor
final class TrackViewModel: ObservableObject {
    /// Settable (not `private(set)`) so tests can seed exact `.ready`/`.error`
    /// states directly instead of driving them through async store paths.
    @Published var state: TrackState = .idle
    @Published var elapsed: TimeInterval = 0
    @Published var errorMessage: String?
    /// The name-field draft (trimmed at Start; a draft, never committed).
    @Published var nameDraft = ""
    /// The 10 exact-text recents (newest first, first-category icon data).
    /// Settable for the same test-seeding reason as `state`.
    @Published var recents: [ExactName] = []
    /// Every committed exact-text name, newest first, uncapped — the source
    /// for the shared name picker (dedicated-name-picker). The chips stay
    /// capped at `recentsLimit` (`recents`); the picker
    /// suggests everything ever used.
    @Published var allNames: [ExactName] = []
    /// Recents cap (timer-capture-experience): single source of truth,
    /// consumed by `storeRecents`, the `RecentActivitiesChips` default,
    /// the `RecentsFitPolicy` candidate clamp, and the test helpers — the
    /// compiler carries the invariant, not comments. Lives on the view model
    /// (not the view) so the persistence query never resolves domain policy
    /// through UI types.
    /// `nonisolated` so the `nonisolated` slice helper can default to it.
    nonisolated static let recentsLimit = 10
    /// The id→Category map used to resolve recents chip icons (design D5).
    @Published private(set) var categories: [String: Category] = [:]
    /// The explicit-resume title for a stashed account draft
    /// (optional-account-sync): set when the dataset holds a dormant draft
    /// (adoption overwrote a destination run) and no run is active. Nil
    /// otherwise — the affordance only exists in `.idle` with a dormant
    /// draft behind it.
    @Published private(set) var dormantResumeTitle: String?

    let service: TimerService
    private let connectivity: Connectivity
    private let nowProvider: () -> Date
    /// Calendar (with locale/time zone) for the Started caption and the start
    /// editor (screenshot-capture seam; production keeps `.current`).
    let calendar: Calendar
    private var ticker: AnyCancellable?
    private var savedResetTask: Task<Void, Never>?
    /// Serializes reloads (fix-track-empty-after-reinstall): the tab-return
    /// reload and the sync-exit reload race on every first-sync landing.
    /// `needsReload` starts true so the first appear loads; `invalidate()`
    /// marks the snapshot stale and the next `loadIfNeeded()` reloads it.
    /// A call arriving mid-load awaits `inFlightLoad` (see `loadIfNeeded`).
    private var inFlightLoad: Task<Void, Never>?
    private var needsReload = true
    /// The last applied snapshot: reloads resolving an identical snapshot
    /// publish nothing, so no-op sync cycles render literally nothing
    /// (steady-track-launch).
    private var lastSnapshot: TrackSnapshot?
    /// Notification surface for the sheet-converged draft reload
    /// (day-planner 15.2). Production uses `.default`; tests inject a
    /// private center so global posts cannot reload VMs under test.
    private let notifications: NotificationCenter
    /// Event-driven reload for sheet-converged drafts (day-planner 15.2):
    /// the editor sheet converged the linked run behind this view model,
    /// so the posted event invalidates the stale in-memory snapshot and
    /// the guarded reload republishes the converged tags and notes.
    /// Subscribed here — not in the view — so the path is unit-testable
    /// (History/planner precedent).
    private var draftConvergedCancellables = Set<AnyCancellable>()
    /// Whether a first snapshot has been applied (preloaded adoption or a
    /// completed load, success or failure alike). Gates the name row until
    /// the screen has something true to show.
    @Published private(set) var firstLoadSettled = false
    /// Test hook (nil in production): awaited while `.saving`, before the
    /// save — lets tests hold the save window open and interleave a `load()`
    /// or a chip tap deterministically. Debug-only so no Release caller can
    /// ever suspend a stop mid-save; never set outside tests.
#if DEBUG || SCREENSHOT_CAPTURE
    var stopGate: (@Sendable () async -> Void)?
#endif

    /// The running-notes editing session (preserve-running-notes-on-live-stop
    /// D2): lifted ownership of the running editor's baseline/current text,
    /// bound to the run identity. Lives only while the running notes editor
    /// is open (or a stop is resolving it); the editor closing without a
    /// stop abandons the tracked typing (ordinary cancel semantics), while a
    /// successful stop consumes it into `pendingReview` when dirty.
    struct RunningNotesEdit: Equatable {
        /// Last confirmed notes (at open / last ✓): dirty means exact-text
        /// inequality against this baseline (clearing counts, reverting does
        /// not), not non-empty content.
        var baseline: String
        /// Latest editor text (reported on every keystroke while open).
        var current: String
        /// Stop in flight: input/✓ frozen so the decision text cannot race
        /// the receipt.
        var frozen: Bool
        /// Run identity: only this run's editor may move the text.
        var runStartedAt: Date
    }

    /// A retained post-stop notes decision (preserve-running-notes-on-live-stop
    /// D2–D4): the unconfirmed text bound to the exact completed entry UUID
    /// (never the newest row), fenced by account/run/entry identity. The
    /// prompt itself never saves; only the review editor's ✓ validates and
    /// writes through the notes-only LocalStore path.
    /// Review phase (one nesting level: beside the session, not inside it).
    enum NotesReviewPhase: Equatable {
        /// Decision offered (alert showing or resumable); nothing written.
        case awaitingDecision
        /// Review surface open; opening it neither validates nor writes.
        case reviewing
        /// Review write in flight: competing resolves disabled.
        case savingReview
    }

    struct PendingNotesReview: Equatable {
        var entryID: String
        var entryName: String
        var runStartedAt: Date
        var endedAt: Date
        var confirmedNotes: String
        var retainedText: String
        var accountUserID: String?
        var phase: NotesReviewPhase

        /// Whether the decision prompt should be presented (an implicit
        /// dismissal is not discard: the session persists and the decision
        /// stays resumable).
        var needsDecision: Bool { phase == .awaitingDecision }
    }

    /// The lifted running-notes editing session, if the editor is open.
    /// Settable for the same test-seeding reason as `state`.
    @Published var runningNotesEdit: RunningNotesEdit?
    /// The retained post-stop decision, if a dirty stop resolved to one.
    /// Settable for the same test-seeding reason as `state`.
    @Published var pendingReview: PendingNotesReview?
    /// One completion identity per logical stop sequence: generated at the
    /// first attempt and reused across `retryStop`, so a retried stop
    /// replays the same entry id instead of saving a second entry.
    /// Cleared on success, replacement runs, and external-stop reconciles.
    @Published private(set) var pendingStopEntryID: String?

    init(
        service: TimerService,
        connectivity: Connectivity,
        now: @escaping () -> Date = Date.init,
        calendar: Calendar = .current,
        notifications: NotificationCenter = .default
    ) {
        self.service = service
        self.connectivity = connectivity
        self.nowProvider = now
        self.calendar = calendar
        self.notifications = notifications
        observeDraftConvergence()
    }

    /// App-owned now for views (the Started caption, the start editor): the
    /// capture composition pins this; production reads the wall clock.
    var now: Date { nowProvider() }

    /// Short-time caption in the view model's calendar/locale (capture pins
    /// both; production follows the process locale like the static helper).
    /// One formatter for the view-model lifetime (`calendar` is a `let`):
    /// `timeText` runs per entry row and per ticker tick, and a fresh
    /// `DateFormatter` per call pays an ICU locale load on the main thread.
    func timeText(for date: Date) -> String {
        timeFormatter.string(from: date)
    }

    private lazy var timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = calendar.locale ?? .current
        formatter.timeZone = calendar.timeZone
        return formatter
    }()

    // MARK: - Recents model

    // MARK: - Lifecycle

    /// Loads the recents and categories and restores a persisted running
    /// draft (R2: the running draft survives app crashes). Reconciles an
    /// externally stopped timer: a `.running` state with no persisted draft
    /// (stopped through another existing path, e.g. an Island Stop while
    /// Track was suspended) returns to `.ready`/`.idle` instead of counting
    /// elapsed time forever. Call on appear.
    ///
    /// A failed load keeps the last good snapshot (mirror-only convergence):
    /// only the recoverable error surfaces, never blanked recents.
    ///
    /// Resolution and publication are separated (steady-track-launch): the
    /// snapshot resolves across awaits, then applies in one synchronous
    /// commit — the first paint after a load never shows a half-filled
    /// screen. An identical snapshot publishes nothing, so no-op reloads
    /// (including sync cycles that merge nothing new) render nothing.
    func load() async {
        do {
            // Seeding completes before the shell mounts (seed-before-reveal
            // in `RootView`), so this load never races it; the first-sync
            // pull still lands in the background, and the sync-exit reload
            // below converges on it. Seeding stays gate-owned — a second
            // racing call site here would only double file traffic on
            // every cold start.
            let snapshot = try await service.loadSnapshot(recentsLimit: Self.recentsLimit)
            defer { markSettled() }
            // Derive BEFORE the equality guard (and on the adopt path below):
            // the dormant title is not part of `TrackSnapshot`, so a
            // cold start with a stashed draft (adopted preloaded snapshot +
            // skipped appear load) or a tab-return reload resolving the
            // identical snapshot would otherwise never publish the resume
            // button. A throwing read (suspension, queue failure) propagates
            // to the suspension/`needsReload` handling below — it must never
            // collapse into "no dormant draft" and hide the affordance.
            try await refreshDormantResumeTitle(for: snapshot)
            guard snapshot != lastSnapshot else { return }
            applySnapshot(snapshot)
            if case .running = state, let draft = snapshot.draft, !(draft.activityText.isEmpty) {
                // Revived runs never pass through beginRunning, so no
                // Live Activity would exist for them (cold start, upgrade
                // install, relaunch) — re-mirror here. Singleton-guarded:
                // an already-live activity is a no-op. Gated on the revived
                // `.running` state (not just the draft's presence) so a
                // load landing mid-save never re-mirrors over `.saving`.
                await service.refreshLiveActivity(
                    text: draft.activityText,
                    categoryIDs: draft.categoryIDs,
                    startedAt: draft.startedAt ?? nowProvider()
                )
            } else if case let .running(draft, _) = state {
                await reconcileExternalStop(draft: draft)
            }
        } catch {
            markSettled()
            if DatabaseSuspension.isSuspensionError(error) {
                // Fail-fast suspension refusal: keep the last good snapshot
                // and stay stale so the resume re-trigger reloads instead
                // of surfacing a failure banner for a transient transition.
                needsReload = true
                return
            }
            errorMessage = L10n.text(in: .default, code: "error.unknown")
        }
    }

    /// Adopts a gate-preloaded snapshot without re-querying
    /// (steady-track-launch): synchronous single-commit assignments
    /// identical to `load()`'s, so a shell mounted with a snapshot paints
    /// complete on its first commit. Live-Activity re-mirroring rides a
    /// Task (it never throws); reconciliation cannot trigger (a freshly
    /// constructed view model starts idle, never stale-running).
    func adopt(_ snapshot: TrackSnapshot) {
        applySnapshot(snapshot)
        markSettled()
        // Adopted snapshots are fresh by construction: the appear-time
        // `loadIfNeeded` below would only re-resolve the identical snapshot
        // (a no-op publish), so skip the queries outright.
        needsReload = false
        // Adopt-path dormant derive (cold start with a stashed draft): no
        // appear load follows, and later reloads short-circuit on the
        // identical snapshot — derive here (async: a single metadata read)
        // instead of stranding the resume button. A suspension at mount
        // resolves on the next reload; the helper only publishes on change.
        Task { [weak self] in
            guard let self else { return }
            try? await self.refreshDormantResumeTitle(for: snapshot)
        }
        if let draft = snapshot.draft, !draft.activityText.isEmpty {
            Task { [weak self] in
                guard let self else { return }
                await self.service.refreshLiveActivity(
                    text: draft.activityText,
                    categoryIDs: draft.categoryIDs,
                    startedAt: draft.startedAt ?? self.nowProvider()
                )
            }
        }
    }

    /// (Re-)derives the dormant-resume affordance title from the dataset for
    /// a resolved snapshot: set when the dataset holds a stashed dormant
    /// draft and the snapshot carries no active run, nil otherwise. Publishes
    /// only on change, so no-op reloads (including sync cycles resolving the
    /// identical snapshot) still render nothing. Throwing reads propagate —
    /// callers map them to stale-retry, never to a hidden affordance.
    private func refreshDormantResumeTitle(for snapshot: TrackSnapshot) async throws {
        let title: String?
        if snapshot.draft == nil,
           let dormant = try await service.store.dormantTimerDraft(),
           !dormant.activityText.isEmpty {
            title = String(format: L10n.trackResumeDormant.text, dormant.activityText)
        } else {
            title = nil
        }
        if title != dormantResumeTitle {
            dormantResumeTitle = title
        }
    }

    /// Marks the first snapshot settled, once: repeated assignments would
    /// emit redundant `objectWillChange` signals and defeat the no-op
    /// reload suppression (steady-track-launch).
    private func markSettled() {
        if !firstLoadSettled {
            firstLoadSettled = true
        }
    }

    /// Applies a resolved snapshot in one synchronous commit: recents, names,
    /// categories, and the running state (if a draft persists) land together.
    /// A plain (draft-less) resolution never touches an in-flight typed
    /// `nameDraft` — typing is reconciled by `syncReadyFromDraft`, not here.
    private func applySnapshot(_ snapshot: TrackSnapshot) {
        recents = snapshot.recents
        allNames = snapshot.allNames
        categories = snapshot.categories
        lastSnapshot = snapshot
        if let draft = snapshot.draft, !draft.activityText.isEmpty {
            // An in-flight save owns `.saving`: reviving over it would
            // clobber the state back to `.running` and start a ticker no
            // later transition stops (ticking digits on an idle screen).
            // Lists above still apply; only the state transition is held.
            if !state.isSaving {
                let startedAt = draft.startedAt ?? nowProvider()
                state = .running(
                    TrackState.Draft(
                        text: draft.activityText,
                        categoryIDs: draft.categoryIDs,
                        notes: draft.notes
                    ),
                    startedAt: startedAt
                )
                nameDraft = draft.activityText
                startTicker(from: startedAt)
                // The session's run identity follows the live run anchor: a
                // restore converging on a moved anchor (e.g. an unpersisted
                // backdate losing to the stored draft) keeps tracking the
                // same run instead of going stale-quiet.
                if var edit = runningNotesEdit {
                    edit.runStartedAt = startedAt
                    runningNotesEdit = edit
                }
            }
        }
    }

    /// Reloads only when the snapshot is stale or was never loaded.
    /// Re-entrancy safe: never runs two loads concurrently. A call arriving
    /// mid-load awaits the in-flight load's task value instead of returning
    /// with an unloaded snapshot — callers awaiting this expect loaded state
    /// afterwards (fix-terminated-stop-saved-face Spike D: the cold-open
    /// island-stop bump lands while the first appear load still runs; an
    /// early return lets the sequenced `stop()` no-op on `.idle` while the
    /// late load repaints Running). Awaiting `Task<Void, Never>.value` is
    /// precise (no polling), never throws, and does not inherit caller
    /// cancellation — the load-then-stop sequencing holds even if the
    /// waiter was cancelled (e.g. sign-out teardown mid cold-open load).
    func loadIfNeeded() async {
        if let inFlightLoad {
            await inFlightLoad.value
        }
        // Fail-fast while suspended (fix-database-suspension-kill): starting
        // a load now would only refuse on the first store touch. Keep the
        // stale flag — the resume re-trigger retries with access guaranteed.
        guard needsReload, !DatabaseSuspension.shared.isSuspended else { return }
        needsReload = false
        let load = Task { await self.load() }
        inFlightLoad = load
        await load.value
        // Deliberately NOT cleared: resumption order after `load.value` is
        // unspecified, and nulling here can discard a NEWER in-flight load
        // installed by another waiter's mid-load resumption (an `invalidate()`
        // landing between its claim and this resumption) — breaking the
        // single-load invariant. Awaiting a completed task's `.value`
        // returns immediately, so a stale handle is harmless and is
        // overwritten at the next claim.
    }

    /// Marks the snapshot stale so the next `loadIfNeeded` reloads it.
    /// Call on tab return, Profile exit, and sync-cycle exit.
    func invalidate() {
        needsReload = true
    }

    /// Subscribes the sheet-converged draft reload (day-planner 15.2).
    private func observeDraftConvergence() {
        notifications.publisher(for: .plannerDraftConverged)
            .sink { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.invalidate()
                    await self?.loadIfNeeded()
                }
            }
            .store(in: &draftConvergedCancellables)
    }

    private func storeRecents() async throws -> [ExactName] {
        try await service.store.recents(limit: Self.recentsLimit)
            .map(ExactName.init(storeRecent:))
    }

    private func storeAllNames() async throws -> [ExactName] {
        try await service.store.allActivityNames().map(ExactName.init(storeRecent:))
    }

    /// Leaves a `.running` state whose persisted draft is gone (stopped
    /// through another existing path, e.g. an Island Stop): stops the
    /// elapsed ticker, re-enables the idle timer, resets elapsed to zero, and returns to `.ready` for the same
    /// text — or `.idle` when nothing was entered.
    /// `.saving`/`.error` are deliberately untouched: mid-flight own-stop
    /// states that self-resolve through their async paths.
    private func reconcileExternalStop(draft: TrackState.Draft) async {
        stopTicker()
        UIApplication.shared.isIdleTimerDisabled = false
        // The run was completed through another path: its stop sequence is
        // over — a later stop must mint a fresh completion identity.
        pendingStopEntryID = nil
        elapsed = 0
        // Same grammar as scheduleSavedReset: a restart must not inherit
        // the previous run's notes (e.g. mid-run notes preserved in memory
        // while the persisted draft was stopped through the app).
        state = draft.text.isEmpty
            ? .idle
            : .ready(TrackState.Draft(text: draft.text, categoryIDs: draft.categoryIDs))
        // The draft is gone so no run is active, but an Island may still be
        // live (a terminated app missed the foreground sweep): reap — the
        // entry-recency heuristic resolves Saved-vs-silent from the saved
        // entry itself (live-activities D8).
        await service.endOrphanedActivities()
    }

    // MARK: - Capture (plain text)

    /// True when the trimmed name draft is non-empty (the Start gate).
    var canStart: Bool {
        !trimmedName.isEmpty
    }

    private var trimmedName: String {
        nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Keeps the committed `.ready`/`.idle` state in step with the typed
    /// name draft while not running: a trimmed non-empty name prepares it
    /// (inheriting the exact recents match's categories), clearing the field
    /// returns to idle. Any edit re-derives the draft — including edits after
    /// a chip selection, which is just a fill. Typing never starts anything
    /// and never commits a partial draft. Called by the name field's
    /// edit/commit callbacks.
    func syncReadyFromDraft() {
        guard !state.isRunning, !state.isSaving else { return }
        let trimmed = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            if state != .idle {
                state = .idle
            }
            elapsed = 0
            return
        }
        let inherited = (recents.first { $0.text == trimmed }
            ?? allNames.first { $0.text == trimmed })?.categoryIDs ?? []
        let draft = TrackState.Draft(text: trimmed, categoryIDs: inherited)
        if state != .ready(draft) {
            state = .ready(draft)
            elapsed = 0
        }
    }

    /// Selects a recents chip: fills the exact text plus that recent's full
    /// ordered categories without starting timing and without creating
    /// anything. Ignored while saving (like `syncReadyFromDraft`): a
    /// mid-save tap must not flip to `.ready`, or the completing `stop()`
    /// no-ops and the run is never saved.
    func select(_ recent: ExactName) {
        guard !state.isRunning, !state.isSaving else { return }
        nameDraft = recent.text
        state = .ready(TrackState.Draft(text: recent.text, categoryIDs: recent.categoryIDs))
        elapsed = 0
        Haptics.selection()
    }

    /// Starts the prepared name (timer-capture-experience spec); typing or
    /// chip selection alone never starts timing. Start is gated on the
    /// trimmed text being non-empty. A committed `.ready` draft starts
    /// exactly as prepared — typing already inherited the exact-recents
    /// match (or empty) in `syncReadyFromDraft`, and chip selection filled
    /// it in `select` — so Start never re-derives categories behind the
    /// user's back. Only from `.idle` (a Start tap that raced the field's
    /// commit) is the field synced first; an invalid `.ready` draft
    /// (empty text) is left untouched and Start does nothing.
    ///
    /// Start is immediate: naming happens on the picker page (its keyboard
    /// dismisses on pop), so Start never competes with a keyboard slide.
    func start() {
        // Tap-time sync (see `syncReadyFromDraft`): a carried-over `.ready`
        // (e.g. after a stop) may hold a stale draft for the field's current
        // text. Matching text needs no sync — this preserves programmatically
        // prepared categories and the empty-text state. `.saved` is excluded:
        // the disabled Start button is the only caller and cannot fire there.
        switch state {
        case .idle:
            syncReadyFromDraft()
        case .ready(let draft) where draft.text != nameDraft:
            syncReadyFromDraft()
        default:
            break
        }
        guard case let .ready(draft) = state, canStart else { return }
        Haptics.selection()
        beginRunning(draft: draft, startedAt: nowProvider())
    }

    private func beginRunning(draft: TrackState.Draft, startedAt: Date) {        state = .running(draft, startedAt: startedAt)
        // A replacement run owns a fresh completion identity: the previous
        // stop sequence (if any) must never lend its id to this run — and a
        // still-pending notes decision belongs to the stopped run, never to
        // this one.
        pendingStopEntryID = nil
        pendingReview = nil
        runningNotesEdit = nil
        errorMessage = nil
        startTicker(from: startedAt)
        UIApplication.shared.isIdleTimerDisabled = true
        Task {
            do {
                try await service.startTimerDraft(
                    text: draft.text,
                    categoryIDs: draft.categoryIDs,
                    notes: draft.notes,
                    startedAt: startedAt
                )
            } catch {
                // Local persistence failure: keep the timer running in memory
                // so the user can still stop and retry (recoverable error).
                errorMessage = L10n.text(in: .default, code: "error.unknown")
            }
        }
    }

    /// Toggles a category on the running draft (D4): rewrites only the
    /// running draft snapshot — never an entry, history row, or recents —
    /// and, when the run is linked to a planner task, converges the task's
    /// ordered set in the same chokepoint transaction (day-planner 15.2).
    func toggleDraftCategory(_ categoryID: String) {
        guard case let .running(draft, startedAt) = state else { return }
        var updated = draft
        if let index = updated.categoryIDs.firstIndex(of: categoryID) {
            updated.categoryIDs.remove(at: index)
        } else {
            updated.categoryIDs.append(categoryID)
        }
        state = .running(updated, startedAt: startedAt)
        Task {
            try? await service.retagRunningDraft(updated.categoryIDs)
        }
    }

    /// Attaches an inline-created category (inline-category-creation):
    /// merges it into the pool and, while a draft is held (running or the
    /// recoverable error state), appends its id to the draft in tap order
    /// with the draft snapshot persisted (toggle + `updateDraftNotes`
    /// parity: both rewrite whichever draft the state holds). Draft-only —
    /// never an entry, history row, or recents. Outside a held draft
    /// (unreachable through the UI: the tag row is hidden and ignores hits)
    /// it only freshens the pool.
    func attachCreatedCategory(_ category: Category) {
        categories[category.id] = category
        switch state {
        case let .running(draft, startedAt):
            attachToDraft(category.id, draft: draft, startedAt: startedAt) { .running($0, startedAt: $1) }
        case let .error(draft, startedAt):
            attachToDraft(category.id, draft: draft, startedAt: startedAt) { .error($0, startedAt: $1) }
        case .idle, .ready, .saving, .saved:
            break
        }
    }

    /// Appends an id to a held draft and persists the snapshot, rewrapped
    /// into the state it came from. A linked run converges the task's set
    /// in the same chokepoint transaction (day-planner 15.2).
    private func attachToDraft(
        _ categoryID: String,
        draft: TrackState.Draft,
        startedAt: Date,
        rewrap: (TrackState.Draft, Date) -> TrackState
    ) {
        guard !draft.categoryIDs.contains(categoryID) else { return }
        var updated = draft
        updated.categoryIDs.append(categoryID)
        state = rewrap(updated, startedAt)
        Task {
            try? await service.retagRunningDraft(updated.categoryIDs)
        }
    }

    /// Saves notes on the running draft (separate-notes-editor): rewrites
    /// only the running draft notes snapshot — never an entry, history
    /// row, or recents. History learns the notes at Stop. Available in
    /// both recording states (running + error), preserving whichever holds.
    /// A persistence failure surfaces the recoverable error (the
    /// beginRunning grammar) with the in-memory notes intact — never a
    /// silent success, or a kill/external stop could lose the edit.
    func updateDraftNotes(_ notes: String) async {
        switch state {
        case let .running(draft, startedAt):
            var updated = draft
            updated.notes = notes
            state = .running(updated, startedAt: startedAt)
        case let .error(draft, startedAt):
            var updated = draft
            updated.notes = notes
            state = .error(updated, startedAt: startedAt)
        case .idle, .ready, .saving, .saved:
            return
        }
        do {
            try await service.updateTimerDraftNotes(notes)
            // Keep the lifted baseline in step with the confirmed snapshot:
            // a ✓-saved edit is no longer unconfirmed.
            if var edit = runningNotesEdit, state.isRunning, state.startedAt == edit.runStartedAt {
                edit.baseline = notes
                edit.current = notes
                runningNotesEdit = edit
            }
        } catch {
            // Local persistence failure: keep the notes in memory so the
            // user can retry (recoverable error), like beginRunning.
            errorMessage = L10n.text(in: .default, code: "error.unknown")
        }
    }

    // MARK: - Running-notes session (preserve-running-notes-on-live-stop)

    /// Captures the running editor's confirmed baseline when the notes page
    /// opens (synchronous: no await precedes it, so a stop racing the push
    /// still sees the session). Ordinary running-editor cancel/save
    /// semantics otherwise unchanged; History/Log Time never call this.
    func openRunningNotesEditor() {
        guard state.isRunning, let draft = state.draft, let startedAt = state.startedAt else { return }
        runningNotesEdit = RunningNotesEdit(
            baseline: draft.notes,
            current: draft.notes,
            frozen: false,
            runStartedAt: startedAt
        )
    }

    /// Reports the editor's live text (every keystroke while open). Ignored
    /// while the session is frozen (stop in flight — the decision text is
    /// locked to the receipt) and from stale callbacks for another run.
    func updateRunningNotesCurrent(_ text: String) {
        guard var edit = runningNotesEdit, !edit.frozen else { return }
        guard state.isRunning, state.startedAt == edit.runStartedAt else { return }
        edit.current = text
        runningNotesEdit = edit
    }

    /// The notes editor page closed (X / swipe-back) without a stop
    /// resolving it: abandon the tracked typing (ordinary cancel semantics).
    /// A pending post-stop review owns its retained text independently and
    /// survives (the view decides whether to discard it).
    func runningNotesEditorClosed() {
        runningNotesEdit = nil
    }

    /// Backdates the running start (editable-running-start-time): resolves
    /// the picked time through the shared rules (minute floor, future folds
    /// to yesterday — always `<= now` by construction), rewrites only the
    /// draft's `started_at` snapshot, restarts the ticker from the new
    /// anchor, and re-anchors the Live Activity. Text, categories, and notes
    /// are untouched; no outbox row is written (Stop enqueues the single
    /// entry create). Available in both recording states (running + error),
    /// preserving whichever holds. A persistence failure keeps the new start
    /// in memory with the recoverable error (the beginRunning grammar) —
    /// same as a mid-run notes save, whose in-memory value likewise stands
    /// until the next successful load converges from the store.
    func updateDraftStartedAt(_ picked: Date) {
        let now = nowProvider()
        let resolved = RunningStartTimeResolver.resolve(picked: picked, now: now, calendar: calendar)
        switch state {
        case let .running(draft, _):
            state = .running(draft, startedAt: resolved)
        case let .error(draft, _):
            state = .error(draft, startedAt: resolved)
        case .idle, .ready, .saving, .saved:
            return
        }
        // The session's run identity follows the live run anchor: a backdate
        // moves the run (same draft), so keystroke tracking and the later
        // receipt check must use the resolved anchor, not the stale one.
        if var edit = runningNotesEdit, state.isRunning, let anchor = state.startedAt {
            edit.runStartedAt = anchor
            runningNotesEdit = edit
        }
        elapsed = max(0, now.timeIntervalSince(resolved))
        startTicker(from: resolved)
        Task {
            do {
                try await service.updateTimerDraftStartedAt(resolved)
            } catch {
                errorMessage = L10n.text(in: .default, code: "error.unknown")
            }
        }
    }

    /// Stops the running timer and saves the completed entry locally with
    /// the final ordered categories, the final draft notes, and a single
    /// outbox row — then offers the retained unconfirmed running-notes text
    /// (if any) for review against the exact completed entry. Stop completes
    /// without waiting for the notes decision and later review/editing/
    /// resolution never moves the recorded end time.
    ///
    /// - Parameter onlyIfStartedAtBefore: stale-duplicate guard for the
    ///   Island-stop handler — a stop request raised before this run started
    ///   (a replacement run begun while the link was in flight) must not
    ///   stop it. Nil keeps the unconditional in-app/retry behavior.
    func stop(onlyIfStartedAtBefore bound: Date? = nil) async {
        guard case let .running(draft, startedAt) = state else { return }
        if let bound, startedAt > bound { return }
        // Capture the decision text synchronously — before the first await —
        // so in-flight keystrokes and the store pipeline cannot race the
        // receipt, and freeze the session's input/✓ for the same reason.
        let stoppingNotes = runningNotesEdit
        if var edit = runningNotesEdit { edit.frozen = true; runningNotesEdit = edit }
        state = .saving(draft, startedAt: startedAt)
        stopTicker()
#if DEBUG || SCREENSHOT_CAPTURE
        if let stopGate { await stopGate() }
#endif
        do {
            if pendingStopEntryID == nil {
                pendingStopEntryID = await service.store.newRecordID()
            }
            let receipt = try await service.stopTimerDraft(
                text: draft.text,
                categoryIDs: draft.categoryIDs,
                startedAt: startedAt,
                endedAt: nowProvider(),
                notes: draft.notes,
                entryID: pendingStopEntryID
            )
            await completeStop(draft: draft, startedAt: startedAt, receipt: receipt, stoppingNotes: stoppingNotes)
        } catch {
            // Recoverable: preserve running state so elapsed time is not lost,
            // unfreeze the session, and retain the unconfirmed text for the
            // retry (no decision is offered — nothing completed).
            if var edit = runningNotesEdit { edit.frozen = false; runningNotesEdit = edit }
            state = .error(draft, startedAt: startedAt)
            errorMessage = L10n.text(in: .default, code: "error.unknown")
            Haptics.error()
            startTicker(from: startedAt)
        }
    }

    /// Applies a successful stop receipt: the saved confirmation, list
    /// refreshes, and — when the running-notes editor held unconfirmed
    /// changes — the retained post-stop decision.
    private func completeStop(
        draft: TrackState.Draft,
        startedAt: Date,
        receipt: TimerService.StopReceipt,
        stoppingNotes: RunningNotesEdit?
    ) async {
        pendingStopEntryID = nil
        runningNotesEdit = nil
        // A concurrent revive may have restarted the ticker mid-save
        // (pre-revive-guard histories); it owns nothing now — kill it so
        // the saved confirmation (and the ready state after it) freezes.
        stopTicker()
        let duration = max(0, nowProvider().timeIntervalSince(startedAt))
        state = .saved(draft, duration: duration)
        elapsed = duration
        UIApplication.shared.isIdleTimerDisabled = false
        Haptics.success()
        scheduleSavedReset()
        recents = (try? await storeRecents()) ?? recents
        allNames = (try? await storeAllNames()) ?? allNames
        await beginPendingReviewIfDirty(
            stoppingNotes: stoppingNotes,
            receipt: receipt,
            entryName: draft.text,
            confirmedNotes: draft.notes
        )
    }

    /// Whether the receipt's dataset still owns this store: a store failure
    /// must never silently drop the pending notes review. Suspension keeps
    /// the review (the reload/confirm paths re-validate); any other
    /// failure falls back to the direct binding comparison so a torn-down
    /// account still drops it instead of retaining text for a dead file.
    private func ownsReceiptDataset(receipt: TimerService.StopReceipt) async -> Bool {
        do {
            return try await service.store.ownsDataset(receipt.accountUserID)
        } catch {
            if DatabaseSuspension.isSuspensionError(error) { return true }
            return await service.store.boundUserID == receipt.accountUserID
        }
    }

    /// Whether the review's dataset still owns this store: the same
    /// ownership the retain path uses, so a review retained across the
    /// adoption rebind (guest identity converging onto the account file)
    /// is not silently discarded on confirm. Suspension keeps the review
    /// (the write re-validates); any other failure falls back to the
    /// direct binding comparison.
    private func ownsReviewDataset(_ identity: String?) async -> Bool {
        do {
            return try await service.store.ownsDataset(identity)
        } catch {
            if DatabaseSuspension.isSuspensionError(error) { return true }
            return await service.store.boundUserID == identity
        }
    }

    /// Retains the unconfirmed running-notes text against the exact completed
    /// entry when the editor held changes at stop time. Clean sessions (no
    /// editor, unchanged or already-confirmed text) resolve with no decision.
    /// The account now must still own the receipt's file: a teardown between
    /// open and stop invalidates the session instead of offering it.
    private func beginPendingReviewIfDirty(
        stoppingNotes: RunningNotesEdit?,
        receipt: TimerService.StopReceipt,
        entryName: String,
        confirmedNotes: String
    ) async {
        guard let stopping = stoppingNotes,
              stopping.current != confirmedNotes,
              stopping.runStartedAt == receipt.runStartedAt,
              await ownsReceiptDataset(receipt: receipt)
        else { return }
        pendingReview = PendingNotesReview(
            entryID: receipt.entryID,
            entryName: entryName,
            runStartedAt: receipt.runStartedAt,
            endedAt: receipt.endedAt,
            confirmedNotes: confirmedNotes,
            retainedText: stopping.current,
            accountUserID: receipt.accountUserID,
            phase: .awaitingDecision
        )
    }

    /// Retries Stop after a recoverable save failure.
    func retryStop() async {
        guard case let .error(draft, startedAt) = state else { return }
        state = .running(draft, startedAt: startedAt)
        await stop()
    }

    /// Resumes the stashed account draft (optional-account-sync): the
    /// adoption-preserved run becomes the active run again — explicit only,
    /// from `.idle` with a dormant draft behind it. No-op when a run is
    /// already active or no dormant draft exists. The reload re-mirrors
    /// the Live Activity on the revived run (same cold-start path).
    func resumeDormantDraft() async {
        guard case .idle = state, dormantResumeTitle != nil else { return }
        // Consume the affordance before the store write: the follow-up
        // reload re-derives it while a dormant draft is still behind, so
        // a skipped reload (suspension, failure, unchanged snapshot) can
        // never leave a phantom resume button over a consumed draft.
        dormantResumeTitle = nil
        do {
            // A `false` (a run started or the dormant draft vanished
            // between load and tap) leaves the dormant draft behind, so
            // re-derive instead of stranding an affordance-free idle
            // screen: the reload republishes the button when appropriate.
            guard try await service.store.resumeDormantTimerDraft() else {
                invalidate()
                await loadIfNeeded()
                return
            }
            invalidate()
            await loadIfNeeded()
        } catch {
            // The write threw (the dormant draft was NOT consumed — the
            // resume is atomic), so re-derive instead of leaving a stale-idle
            // screen: the reload republishes the button when appropriate.
            // A suspension refusal is a transient lifecycle transition, not
            // a data failure: no error banner — the resume re-trigger reloads
            // and re-derives.
            invalidate()
            if DatabaseSuspension.isSuspensionError(error) {
                return
            }
            errorMessage = L10n.text(in: .default, code: "error.unknown")
            await loadIfNeeded()
        }
    }

    // MARK: - Post-stop notes resolution (preserve-running-notes-on-live-stop)

    /// Unified editor ✓ entry: pre-stop saves the running draft; post-stop
    /// confirms the reviewed text to the exact completed entry. Returns
    /// whether the editor page should pop: a failed review write keeps the
    /// page (and its text) open for correction/retry instead.
    func confirmNotesFromEditor(_ notes: String) async -> Bool {
        if pendingReview != nil {
            return await confirmReviewedNotes(notes)
        }
        // Frozen (stop in flight): the decision text is already captured —
        // popping is safe, writing would race the receipt.
        if runningNotesEdit?.frozen == true { return true }
        await updateDraftNotes(notes)
        return true
    }

    /// Opens the retained text for review: Review shows the editable text
    /// without validating or writing anything — only a later ✓ saves.
    func beginReview() {
        guard var review = pendingReview, review.phase == .awaitingDecision else { return }
        review.phase = .reviewing
        pendingReview = review
    }

    /// Validates (through the editor's existing 2000-scalar bound — the page
    /// never calls this over the limit) and saves the reviewed notes to the
    /// exact completed entry via the notes-only LocalStore path. Never
    /// touches another field, entry, or the running draft; never recreates a
    /// missing target. Returns true when resolved (the page should pop).
    /// A failed write or a torn-down account retains the text (or
    /// invalidates silently) — never a false success.
    func confirmReviewedNotes(_ notes: String) async -> Bool {
        guard var review = pendingReview, review.phase != .savingReview else { return false }
        // Claim the write synchronously (no await precedes this): MainActor
        // serialization makes a second concurrent ✓ see `.savingReview` and
        // stand down — at most one successful notes resolution.
        review.phase = .savingReview
        pendingReview = review
        guard await ownsReviewDataset(review.accountUserID) else {
            // Account teardown: invalidate — never write another account,
            // store generation, or replacement run.
            pendingReview = nil
            runningNotesEdit = nil
            return false
        }
        do {
            let updated = try await service.updateEntryNotes(
                id: review.entryID, notes: notes, now: nowProvider()
            )
            guard updated else {
                // Missing target or stale write: retain the reviewed text for
                // correction/retry via ✓ (or explicit discard via X/back).
                review.retainedText = notes
                review.phase = .reviewing
                pendingReview = review
                errorMessage = L10n.text(in: .default, code: "error.unknown")
                Haptics.error()
                return false
            }
            pendingReview = nil
            runningNotesEdit = nil
            Haptics.success()
            // Ordinary entry-change invalidation so History/search/notes
            // indicators converge after this ordinary update (the same event
            // the Island-stop link posts on completion).
            NotificationCenter.default.post(name: .timerStoppedExternally, object: nil)
            return true
        } catch {
            review.retainedText = notes
            review.phase = .reviewing
            pendingReview = review
            errorMessage = L10n.text(in: .default, code: "error.unknown")
            Haptics.error()
            return false
        }
    }

    /// Abandons the retained text (prompt Discard Changes, or X/back from
    /// the review surface): only the unconfirmed edits are abandoned — the
    /// completed entry keeps its confirmed notes and the timer stays stopped.
    /// An implicit prompt dismissal must NOT call this (retention, not discard).
    func discardPendingReview() {
        pendingReview = nil
        runningNotesEdit = nil
    }

    // MARK: - Ticker

    private func startTicker(from startedAt: Date) {
        ticker?.cancel()
        // Seed synchronously: the readout must be correct on the very first
        // paint — a restored minutes-old run shows its true elapsed, never
        // 00:00 until the first tick fires (steady-track-launch elapsed
        // seeding; the tick closure below only keeps it fresh).
        elapsed = max(0, nowProvider().timeIntervalSince(startedAt))
        ticker = Ticker.everySecond { [weak self] in
            guard let self else { return }
            self.elapsed = max(0, self.nowProvider().timeIntervalSince(startedAt))
        }
    }

    private func stopTicker() {
        ticker?.cancel()
        ticker = nil
    }

    /// Returns the state to ready for the same text after the brief saved
    /// confirmation (timer-capture-experience spec). The draft notes reset
    /// to empty: each run starts noteless, and a restart must not inherit
    /// the previous run's notes.
    private func scheduleSavedReset() {
        savedResetTask?.cancel()
        savedResetTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            guard !Task.isCancelled else { return }
            guard let self, case let .saved(draft, _) = self.state else { return }
            self.state = .ready(TrackState.Draft(text: draft.text, categoryIDs: draft.categoryIDs))
            self.elapsed = 0
        }
    }
}

#if DEBUG
extension TrackViewModel {
    static func preview(
        state: TrackState = .idle,
        recents: [ExactName] = [],
        categories: [String: Category] = [:],
        nameDraft: String = ""
    ) -> TrackViewModel {
        let url = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("preview.sqlite")
        // A preview must never crash: a store failure falls back to an
        // unbound store with the failure surfaced in the error banner slot.
        let bound = try? LocalStore(url: url, userID: "preview-user")
        let vm = TrackViewModel(
            service: TimerService(store: bound ?? LocalStore()),
            connectivity: MockConnectivity(connected: true)
        )
        if bound == nil {
            vm.errorMessage = L10n.text(in: .default, code: "error.unknown")
        }
        vm.state = state
        vm.recents = recents
        vm.categories = categories
        vm.nameDraft = nameDraft
        return vm
    }
}
#endif
