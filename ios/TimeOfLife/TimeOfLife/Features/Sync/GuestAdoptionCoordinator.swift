import Foundation
import OSLog

/// One-way guest → account adoption (optional-account-sync).
///
/// While authentication and destination preparation are pending, the guest
/// dataset stays fully usable — preparation stages the authenticated
/// destination (a separate `LocalStore` + `SyncController` pair) without
/// publishing the account shell or draining either outbox. The handoff
/// then claims the guest snapshot (retiring the guest file for writes),
/// imports it into the destination in one transaction with outbox work
/// and a durable receipt, and only afterwards rebinds the main store and
/// retires the guest file.
///
/// Crash recovery at every boundary:
/// - before the claim: nothing staged visibly; retry or cancel freely.
/// - claim written, receipt missing: clear the claim, guest continues.
/// - receipt present: skip the import, finish retirement + rebind.
///
/// Never redirects an in-flight adoption to a second account
/// (`enroll(accountID:)` while busy throws); cancellation is honored up
/// to the claim, after which the handoff runs to completion.
@MainActor
final class GuestAdoptionCoordinator: ObservableObject, AdoptionHandoffGate {
    /// Enrollment progress for UI (progress overlay + cancel).
    enum Phase: Equatable {
        case idle
        /// Staging the destination (pull-first preflight). Cancellable.
        case preparing
        /// Guest claimed, destination commit running. Not cancellable.
        case committing
        case done(accountID: String)
        case failed(String)
    }

    @Published private(set) var phase: Phase = .idle

    /// The account an in-flight enrollment targets (nil when idle/done).
    private(set) var pendingAccountID: String?
    /// Enrollment generation (optional-account-sync): `cancel()` bumps this
    /// without stopping the in-flight `enroll` task — cancellation is
    /// cooperative, and the task may already be past its last checkpoint.
    /// Every post-`await` decision in `enroll` checks the captured token, so
    /// a cancelled enrollment can neither claim against the account the user
    /// cancelled nor clobber a newer enrollment's phase (the stale task's
    /// `CancellationError` catch only touches the phase when the token still
    /// matches).
    private var enrollmentGeneration = 0
    /// Waiters parked while a commit is in flight (Stop serialization
    /// gate). An array: a UI Stop and an Island Stop (or overlapping
    /// retries) can hit the retired fence concurrently, and a single
    /// stored continuation would drop all but the last waiter.
    private var handoffWaiters: [CheckedContinuation<Void, Never>] = []
    private var handoffInFlight = false

    private let makeStaging: () -> LocalStore
    private let makeStagingSync: (LocalStore, String) -> SyncController
    /// Applies the handoff on the main store (rebind to the destination
    /// account, retire the guest, publish the account) — owned by the
    /// composition root, which holds the account lifecycle. Receives the
    /// adoption and the destination account id. Must be set before
    /// `enroll`; tests set it directly. Throwing: a failed rebind (or
    /// retire) rejects the commit so `enroll` records `.failed` instead of
    /// `.done` — the gate then offers retry/recovery instead of stranding
    /// a dead guest shell.
    var onCommit: (@MainActor (GuestAdoptionImport, String) async throws -> Void)?

    /// - Parameters:
    ///   - makeStaging: fresh unbound `LocalStore` for destination staging.
    ///   - makeStagingSync: `SyncController` for the staging store bound to
    ///     the given account id (session provider returns that id).
    init(
        makeStaging: @escaping () -> LocalStore = { LocalStore() },
        makeStagingSync: @escaping (LocalStore, String) -> SyncController
    ) {
        self.makeStaging = makeStaging
        self.makeStagingSync = makeStagingSync
    }

    /// Stable transfer id for one guest → account pair: retries (and crash
    /// recovery) reuse it, so the destination receipt matches instead of
    /// importing twice. A different account yields a different id — an
    /// in-flight enrollment can never be redirected.
    static func transferID(guestDatasetID: String, accountID: String) -> String {
        "handoff:\(guestDatasetID)->\(accountID)"
    }

    var isBusy: Bool {
        switch phase {
        case .preparing, .committing: true
        case .idle, .done, .failed: false
        }
    }

    /// Runs the full enrollment: destination staging (pull-first preflight),
    /// guest claim, destination import, and the main-store commit. Throws
    /// on preflight failure (guest stays active, retryable) or when another
    /// enrollment is in flight. Cancellation before the claim aborts cleanly
    /// (guest untouched); after the claim the handoff runs to completion.
    func enroll(
        accountID: String,
        guest: LocalStore,
        guestDatasetID: String,
        stagingBaseURL: URL? = nil
    ) async throws {
        try await validateEnroll(guest: guest)
        enrollmentGeneration += 1
        let token = enrollmentGeneration
        phase = .preparing
        pendingAccountID = accountID
        let transferID = Self.transferID(guestDatasetID: guestDatasetID, accountID: accountID)
        let staging = makeStaging()
        do {
            try Task.checkCancellation()
            try await stageDestination(staging, accountID: accountID, stagingBaseURL: stagingBaseURL)
            // Generation-guarded (never the bare `.preparing` phase): a
            // `cancel()` followed by a re-enroll flips the phase back to
            // `.preparing` for the NEW enrollment — the stale task must not
            // claim against the cancelled account here.
            guard token == enrollmentGeneration, case .preparing = phase else { throw CancellationError() }
            try Task.checkCancellation()
            let snapshot = try await guest.claimGuestForHandoff(transferID: transferID)
            phase = .committing
            handoffInFlight = true
            try await runCommit(staging, guest: guest, snapshot: snapshot, accountID: accountID)
            phase = .done(accountID: accountID)
            pendingAccountID = nil
            // Success settles the store fence first (the commit rebound the
            // main store), so resumed Stops retry against the bound account
            // file — never against a stale retire fence.
            finishHandoff()
        } catch is CancellationError {
            await staging.closeAccount()
            // A cancel before the claim leaves the guest untouched; a
            // CancellationError after the claim cannot occur (no
            // cancellation check runs between claim and commit, and the
            // queue/store awaits in between are not cancellation-aware),
            // and `cancel()` itself no-ops once committing — the retired
            // guest can only move forward through the receipt. The
            // `.committing` arm below is therefore defensive-only (kept so
            // a future cancellation checkpoint cannot strand the fence up).
            //
            // Stale-task guard: a cancelled enrollment whose staging
            // finished AFTER a re-enroll started must not touch the new
            // enrollment's phase — only the current token may reset it.
            if token == enrollmentGeneration, case .preparing = phase {
                phase = .idle
                pendingAccountID = nil
            } else if case .committing = phase {
                await guest.reopenAfterFailedCommit()
                phase = .failed(AdoptionError.preflightFailed.message)
                finishHandoff()
            }
            throw AdoptionError.cancelled
        } catch {
            await staging.closeAccount()
            if case .committing = phase {
                // Defensive-only (`runCommit` owns real commit failures):
                // a future checkpoint that throws here must still lift the
                // fence before resuming parked Stops.
                await guest.reopenAfterFailedCommit()
                phase = .failed(Self.describe(error))
                pendingAccountID = nil
                finishHandoff()
            } else if token == enrollmentGeneration, case .preparing = phase {
                // Same stale-task guard as above: a late failure from a
                // superseded enrollment must not overwrite the new one.
                phase = .failed(Self.describe(error))
                pendingAccountID = nil
            }
            throw error
        }
    }

    /// Stages the destination (optional-account-sync): opens (creating if
    /// needed) + resumes dormant state, then pull-first preflight so the
    /// relay catalog and account changes precede collision resolution. The
    /// staging sync drains the destination's own pending work under normal
    /// recovery rules; the guest outbox is never touched (guest bindings
    /// enqueue nothing). Throws `preflightFailed` when the relay state
    /// could not be established — the guest stays active and retryable.
    private func stageDestination(
        _ staging: LocalStore,
        accountID: String,
        stagingBaseURL: URL?
    ) async throws {
        try await staging.openAccount(userID: accountID, in: stagingBaseURL)
        let stagingSync = makeStagingSync(staging, accountID)
        stagingSync.activate(userID: accountID)
        // Always parked, including on a `syncNow` throw (or task
        // cancellation): without this a background cycle keeps running
        // against a store the `catch` below then closes.
        defer { stagingSync.deactivate() }
        await stagingSync.syncNow(userID: accountID)
        // Capture before deactivating: `deactivate()` parks the
        // controller `.inactive`, which would hide a failed first sync.
        let stagingStatus = stagingSync.status
        if case .error = stagingStatus {
            throw AdoptionError.preflightFailed
        }
    }

    /// Commits the claimed handoff: resolves the ordered category mapping
    /// against the pulled catalog (untouched guest starters reuse
    /// same-name destination rows case-insensitively; everything else
    /// imports as its own row with distinct names on collision), imports
    /// the snapshot with outbox work and the durable receipt in one
    /// destination transaction, then hands the adoption to the composition
    /// root (rebind, retire, publish).
    private func commitClaim(
        _ staging: LocalStore,
        snapshot: GuestHandoffSnapshot,
        accountID: String
    ) async throws {
        let mapping = Self.resolveCategoryMapping(
            snapshot: snapshot,
            destinationCategories: try await staging.categories()
        )
        let adoption = GuestAdoptionImport(snapshot: snapshot, categoryMapping: mapping)
        try await staging.importGuestAdoption(adoption)
        await staging.closeAccount()
        try await onCommit?(adoption, accountID)
    }

    /// Runs the post-claim commit: destination import plus the main-store
    /// handoff. A commit failure reopens the guest BEFORE resuming parked
    /// Stops, so the retry lands on the usable guest instead of a stale
    /// retire fence (the atomic import committed nothing).
    private func runCommit(
        _ staging: LocalStore,
        guest: LocalStore,
        snapshot: GuestHandoffSnapshot,
        accountID: String
    ) async throws {
        do {
            try await commitClaim(staging, snapshot: snapshot, accountID: accountID)
        } catch {
            // Impossible today (no checkpoint runs between claim and
            // commit) — route cancellation outward so the defensive
            // `.committing` arm in `enroll` owns the fence, like before.
            if error is CancellationError { throw error }
            await staging.closeAccount()
            await guest.reopenAfterFailedCommit()
            phase = .failed(Self.describe(error))
            pendingAccountID = nil
            finishHandoff()
            throw error
        }
    }

    /// Validates an enrollment request: no other enrollment in flight, a
    /// bound guest dataset to adopt, and a commit handler to publish the
    /// handoff. Never redirects an in-flight adoption to a second account.
    private func validateEnroll(guest: LocalStore) async throws {
        guard !isBusy else { throw AdoptionError.alreadyInProgress }
        guard await guest.isGuestBound else { throw AdoptionError.noGuestDataset }
        guard onCommit != nil else { throw AdoptionError.commitUnavailable }
    }

    /// Cancels a preparing enrollment. A committing handoff runs to
    /// completion (the guest is already retired for writes). Bumps the
    /// enrollment generation so an in-flight task that is past its last
    /// cancellation checkpoint still fails its post-staging guard instead
    /// of claiming against the cancelled account.
    func cancel() {
        guard case .preparing = phase else { return }
        enrollmentGeneration += 1
        phase = .idle
        pendingAccountID = nil
    }

    /// AdoptionHandoffGate: waits while a commit is in flight (fence-before-
    /// resume: waiters resume only after the store fence has settled, so a
    /// resumed Stop never observes a stale `datasetRetired` fence).
    ///
    /// The guard-then-park is atomic (no suspension point between the
    /// `handoffInFlight` check and the append — the coordinator is
    /// MainActor-isolated), so a commit finishing concurrently either
    /// resumes this waiter or clears the flag first and this returns
    /// immediately. Every exit path that clears `handoffInFlight`
    /// resumes all parked waiters exactly once.
    func settleHandoff() async {
        guard handoffInFlight else { return }
        await withCheckedContinuation { continuation in
            handoffWaiters.append(continuation)
        }
    }

    /// The single fence-before-resume site: clears the commit flag and
    /// resumes all parked Stops. Call only after the store fence has
    /// settled (rebind on success, reopen on failure).
    private func finishHandoff() {
        handoffInFlight = false
        let waiters = handoffWaiters
        handoffWaiters = []
        for waiter in waiters { waiter.resume() }
    }

    /// Surfaces a terminal enrollment outcome (e.g. user-cancelled) as a
    /// retryable failure. No-op while an enrollment is in flight.
    func fail(_ message: String) {
        guard !isBusy else { return }
        phase = .failed(message)
        pendingAccountID = nil
    }

    /// Resets to idle after the shell consumed `.done` (or surfaced
    /// `.failed`), so a later enrollment starts clean.
    func reset() {
        guard !isBusy else { return }
        phase = .idle
        pendingAccountID = nil
    }

    /// The ordered category mapping (guest id → destination id) for
    /// entries, tasks, and the draft. Untouched seeded starters reuse the
    /// same-name destination row; edited starters, customs, and ambiguous
    /// rows import as their own (distinct names on collision at import).
    ///
    /// First-wins on collisions: the destination catalog is NOT guaranteed
    /// unique under Swift's `lowercased()` — the DB unique index uses
    /// SQLite `lower()`, which folds ASCII only, so synced Unicode case
    /// variants (e.g. Kelvin-sign `K` vs `k`) can coexist in one catalog.
    /// A trapping `Dictionary(uniqueKeysWithValues:)` would crash the app
    /// after the guest is already claimed; grouping keeps the first row.
    static func resolveCategoryMapping(
        snapshot: GuestHandoffSnapshot,
        destinationCategories: [Category]
    ) -> [String: String] {
        let destByLower = Dictionary(grouping: destinationCategories) { $0.name.lowercased() }
            .compactMapValues { $0.first }
        var mapping: [String: String] = [:]
        for guest in snapshot.categories {
            guard let print = snapshot.fingerprints[guest.id],
                  print.name == guest.name, print.icon == guest.icon,
                  let dest = destByLower[guest.name.lowercased()]
            else { continue }
            mapping[guest.id] = dest.id
        }
        return mapping
    }

    private static func describe(_ error: Error) -> String {
        if let adoption = error as? AdoptionError { return adoption.message }
        return AdoptionError.preflightFailed.message
    }
}

/// Adoption failures (optional-account-sync). Surfaced secret-free.
/// Messages are localized (`L10n`): the adoption banner and the guest-erase
/// alert render them directly, so no case may hardcode user-facing copy.
enum AdoptionError: Error, Equatable {
    /// Another enrollment is already in flight — never redirect it.
    case alreadyInProgress
    /// No guest dataset is active (nothing to adopt).
    case noGuestDataset
    /// Destination preparation failed (auth, network, storage): the guest
    /// stays active and enrollment is retryable; sync is not enabled.
    case preflightFailed
    /// Enrollment was cancelled before the handoff commit.
    case cancelled
    /// The composition root did not install the commit handler: enrollment
    /// is refused before touching the guest (a wiring failure, never a user
    /// data state — hence distinct from `noGuestDataset`, which would
    /// mislead with "no on-device history").
    case commitUnavailable

    var message: String {
        switch self {
        case .alreadyInProgress: return L10n.syncEnrollmentErrorInProgress.text
        case .noGuestDataset: return L10n.syncEnrollmentErrorNoDataset.text
        case .preflightFailed: return L10n.syncEnrollmentErrorPreparation.text
        case .cancelled: return L10n.syncEnrollmentErrorCancelled.text
        case .commitUnavailable: return L10n.syncEnrollmentErrorUnavailable.text
        }
    }
}

/// Offline stub for graphs without a relay client (tests, previews):
/// every call throws, so staging preflight fails closed.
struct OfflineCatalog: CatalogSending {
    func fetchCategories() async throws -> [Category] { throw URLError(.notConnectedToInternet) }
    func fetchEntries(modifiedSince: Date?) async throws -> [TimeEntry] { throw URLError(.notConnectedToInternet) }
    func fetchEntryPage(modifiedSince: Date?, cursor: String?) async throws -> EntryPage { throw URLError(.notConnectedToInternet) }
    func fetchDeletions(since: Date?) async throws -> [Deletion] { throw URLError(.notConnectedToInternet) }
    func fetchCategory(id: String) async throws -> Category { throw URLError(.notConnectedToInternet) }
    func fetchEntry(id: String) async throws -> TimeEntry { throw URLError(.notConnectedToInternet) }
    func createCategory(_ category: Category) async throws { throw URLError(.notConnectedToInternet) }
    func updateCategory(_ category: Category) async throws { throw URLError(.notConnectedToInternet) }
    func deleteCategory(id: String) async throws { throw URLError(.notConnectedToInternet) }
    func createEntry(_ entry: TimeEntry) async throws { throw URLError(.notConnectedToInternet) }
    func updateEntry(_ entry: TimeEntry) async throws { throw URLError(.notConnectedToInternet) }
    func deleteEntry(id: String) async throws { throw URLError(.notConnectedToInternet) }
    func applyPlannerOperation(_ op: PlannerOperationPayload) async throws { throw URLError(.notConnectedToInternet) }
    func fetchPlannerFeed(afterRevision: Int64, limit: Int) async throws -> PlannerFeedPage { throw URLError(.notConnectedToInternet) }
}
