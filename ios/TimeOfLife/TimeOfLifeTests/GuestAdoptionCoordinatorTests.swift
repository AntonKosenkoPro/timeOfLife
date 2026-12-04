// swiftlint:disable file_length
import Testing
import Foundation
@testable import TimeOfLife

/// Guest → account adoption orchestration (optional-account-sync):
/// transfer identity, mapping precedence, preflight failure, cancel, and
/// the full staging handshake against a canned relay.
@MainActor
@Suite("Guest Adoption")
struct GuestAdoptionCoordinatorTests {

    // MARK: - Helpers

    private func temporaryBaseDirectory() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
    }

    /// A relay with no data: preflight pulls empty snapshots, writes
    /// succeed silently. Enough for the golden-path handshake.
    private struct EmptyCatalog: CatalogSending, Sendable {
        func fetchCategories() async throws -> [Category] { [] }
        func fetchEntries(modifiedSince: Date?) async throws -> [TimeEntry] { [] }
        func fetchEntryPage(modifiedSince: Date?, cursor: String?) async throws -> EntryPage {
            EntryPage(entries: [], nextCursor: nil)
        }
        func fetchDeletions(since: Date?) async throws -> [Deletion] { [] }
        func fetchCategory(id: String) async throws -> Category { throw URLError(.badURL) }
        func fetchEntry(id: String) async throws -> TimeEntry { throw URLError(.badURL) }
        func createCategory(_ category: Category) async throws {}
        func updateCategory(_ category: Category) async throws {}
        func deleteCategory(id: String) async throws {}
        func createEntry(_ entry: TimeEntry) async throws {}
        func updateEntry(_ entry: TimeEntry) async throws {}
        func deleteEntry(id: String) async throws {}
        func applyPlannerOperation(_ op: PlannerOperationPayload) async throws {}
        func fetchPlannerFeed(afterRevision: Int64, limit: Int) async throws -> PlannerFeedPage {
            PlannerFeedPage(changes: [], watermarkRevision: 0, hasMore: false)
        }
    }

    private func makeGuestWithData(base: URL) async throws -> (LocalStore, String) {
        let datasetID = UUID().uuidString.lowercased()
        let guest = LocalStore()
        try await guest.openGuest(datasetID: datasetID, in: base)
        _ = try await guest.seedStarterCategoriesIfNeeded(names: String.starterCategoryNames)
        let custom = Category(
            id: "guest-custom-1", name: "Band practice", icon: "tag",
            createdAt: Date(timeIntervalSinceReferenceDate: 1_000),
            updatedAt: Date(timeIntervalSinceReferenceDate: 1_000)
        )
        _ = try await guest.createCategory(custom)
        let entry = TimeEntry(
            id: "guest-entry-1", activityText: "Jam",
            startedAt: Date(timeIntervalSinceReferenceDate: 2_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 2_600),
            durationSeconds: 600, categoryIDs: [custom.id], notes: "loud",
            createdAt: Date(timeIntervalSinceReferenceDate: 2_600),
            updatedAt: Date(timeIntervalSinceReferenceDate: 2_600)
        )
        _ = try await guest.createEntry(entry)
        return (guest, datasetID)
    }

    private func makeCoordinator(
        remote: CatalogSending = EmptyCatalog(),
        onCommit: (@MainActor (GuestAdoptionImport, String) async throws -> Void)? = nil
    ) -> GuestAdoptionCoordinator {
        func stagingSync(_ staging: LocalStore, _ accountID: String) -> SyncController {
            SyncController(
                store: staging,
                remote: remote,
                connectivity: MockConnectivity(connected: true)
            ) { accountID }
        }
        let coordinator = GuestAdoptionCoordinator(
            makeStaging: { LocalStore() },
            makeStagingSync: stagingSync
        )
        coordinator.onCommit = onCommit
        return coordinator
    }

    // MARK: - Transfer identity

    @Test("transfer id is stable per pair and distinct per account")
    func transferIDStable() {
        let first = GuestAdoptionCoordinator.transferID(guestDatasetID: "g", accountID: "a")
        let second = GuestAdoptionCoordinator.transferID(guestDatasetID: "g", accountID: "a")
        let otherAccount = GuestAdoptionCoordinator.transferID(guestDatasetID: "g", accountID: "b")
        let otherGuest = GuestAdoptionCoordinator.transferID(guestDatasetID: "g2", accountID: "a")
        #expect(first == second)
        #expect(first != otherAccount)
        #expect(first != otherGuest)
    }

    // MARK: - Mapping precedence

    @Test("untouched starters map, edited and custom rows import")
    func mappingPrecedence() {
        let untouched = Category(id: "s-1", name: "Work", icon: "briefcase",
                                 createdAt: Date(), updatedAt: Date())
        let edited = Category(id: "s-2", name: "Jogging!", icon: "figureRun",
                              createdAt: Date(), updatedAt: Date())
        let custom = Category(id: "c-1", name: "Band", icon: "tag",
                              createdAt: Date(), updatedAt: Date())
        let snapshot = GuestHandoffSnapshot(
            transferID: "t", guestDatasetID: "g",
            categories: [untouched, edited, custom],
            fingerprints: [
                "s-1": SeedFingerprint(id: "s-1", name: "Work", icon: "briefcase"),
                "s-2": SeedFingerprint(id: "s-2", name: "Sport", icon: "figureRun"),
            ],
            entries: [], tasks: [], draft: nil
        )
        let dest = Category(id: "d-1", name: "work", icon: "bedDouble",
                            createdAt: Date(), updatedAt: Date())
        let mapping = GuestAdoptionCoordinator.resolveCategoryMapping(
            snapshot: snapshot, destinationCategories: [dest])
        // Untouched starter reuses the same-name account row (case-insensitive).
        #expect(mapping["s-1"] == "d-1")
        // Edited starter keeps its identity even with a colliding name.
        #expect(mapping["s-2"] == nil)
        // Customs always import as their own rows.
        #expect(mapping["c-1"] == nil)
    }

    @Test("translated starters never match across languages")
    func mappingNoTranslationInference() {
        let starter = Category(id: "s-1", name: "Work", icon: "briefcase",
                               createdAt: Date(), updatedAt: Date())
        let snapshot = GuestHandoffSnapshot(
            transferID: "t", guestDatasetID: "g",
            categories: [starter],
            fingerprints: ["s-1": SeedFingerprint(id: "s-1", name: "Arbeit", icon: "briefcase")],
            entries: [], tasks: [], draft: nil
        )
        let dest = Category(id: "d-1", name: "Work", icon: "briefcase",
                            createdAt: Date(), updatedAt: Date())
        let mapping = GuestAdoptionCoordinator.resolveCategoryMapping(
            snapshot: snapshot, destinationCategories: [dest])
        #expect(mapping["s-1"] == nil)
    }

    // MARK: - Guards

    @Test("enroll requires a bound guest dataset")
    func enrollRequiresGuestDataset() async {
        let account = LocalStore()
        try? await account.openAccount(userID: "u1", in: temporaryBaseDirectory())
        // A commit handler is set: only the guest-dataset guard can fail.
        let coordinator = makeCoordinator { _, _ in }
        do {
            try await coordinator.enroll(
                accountID: "u1", guest: account, guestDatasetID: "g",
                stagingBaseURL: temporaryBaseDirectory()
            )
            Issue.record("expected noGuestDataset for an account store")
        } catch let error as AdoptionError {
            #expect(error == .noGuestDataset)
        } catch {
            Issue.record("unexpected error: \(error)")
        }
    }

    @Test("enroll requires a commit handler")
    func enrollRequiresCommitHandler() async throws {
        let base = temporaryBaseDirectory()
        let (guest, datasetID) = try await makeGuestWithData(base: base)
        // A guest dataset is bound: only the commit-handler guard can fail.
        let coordinator = makeCoordinator()
        coordinator.onCommit = nil
        do {
            try await coordinator.enroll(
                accountID: "u1", guest: guest, guestDatasetID: datasetID,
                stagingBaseURL: temporaryBaseDirectory()
            )
            Issue.record("expected commitUnavailable without a commit handler")
        } catch let error as AdoptionError {
            // A composition-root wiring failure — distinct from
            // `.noGuestDataset`, which would mislead with "no on-device
            // history" for a present, usable guest.
            #expect(error == .commitUnavailable)
            // The guest stays usable: enrollment was refused, not started.
            #expect(try await guest.entries().count == 1)
            #expect(await guest.isGuestBound)
        } catch {
            Issue.record("unexpected error: \(error)")
        }
    }

    @Test("preflight failure keeps the guest usable and retryable")
    func preflightFailureKeepsGuest() async throws {
        let base = temporaryBaseDirectory()
        let (guest, datasetID) = try await makeGuestWithData(base: base)
        struct FailingCatalog: CatalogSending, Sendable {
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
        let coordinator = makeCoordinator(remote: FailingCatalog())
        coordinator.onCommit = { _, _ in Issue.record("commit must not run after preflight failure") }
        do {
            try await coordinator.enroll(
                accountID: "u1", guest: guest, guestDatasetID: datasetID,
                stagingBaseURL: temporaryBaseDirectory()
            )
            Issue.record("expected preflight failure")
        } catch is CancellationError {
            Issue.record("cancellation is not the preflight path")
        } catch let error as AdoptionError {
            // stageDestination maps a failed preflight sync to
            // preflightFailed: any other adoption error here means the
            // failure took the wrong path.
            #expect(error == .preflightFailed)
        } catch {
            Issue.record("unexpected error: \(error)")
        }
        guard case .failed = coordinator.phase else {
            Issue.record("expected failed phase, got \(coordinator.phase)")
            return
        }
        // The guest stays usable: tracking and a retry both work.
        #expect(try await guest.entries().count == 1)
        let stillBound = await guest.isGuestBound
        #expect(stillBound)
    }

    // MARK: - Cancel / re-enroll race

    /// Deterministic gate for the staging pull: the mock relay signals when
    /// preparation reaches the network and parks until the test releases —
    /// no wall-clock sleeps or yield-spins.
    private actor StageHold {
        private var entered = false
        private var enteredWaiters: [CheckedContinuation<Void, Never>] = []
        private var released = false
        private var releaseWaiters: [CheckedContinuation<Void, Never>] = []

        func signalEntered() {
            guard !entered else { return }
            entered = true
            let waiters = enteredWaiters
            enteredWaiters = []
            for waiter in waiters { waiter.resume() }
        }

        func waitForEntered() async {
            guard !entered else { return }
            await withCheckedContinuation { enteredWaiters.append($0) }
        }

        func waitForRelease() async {
            guard !released else { return }
            await withCheckedContinuation { releaseWaiters.append($0) }
        }

        func release() {
            released = true
            let waiters = releaseWaiters
            releaseWaiters = []
            for waiter in waiters { waiter.resume() }
        }
    }

    /// A relay that parks every fetch entry point on its hold until released,
    /// then answers empty (a successful preflight). Each enrollment gets its
    /// own hold so two overlapping enrollments are sequenced deterministically.
    private struct HoldCatalog: CatalogSending, Sendable {
        let hold: StageHold

        private func park() async {
            await hold.signalEntered()
            await hold.waitForRelease()
        }

        func fetchCategories() async throws -> [Category] { await park(); return [] }
        func fetchEntries(modifiedSince: Date?) async throws -> [TimeEntry] { await park(); return [] }
        func fetchEntryPage(modifiedSince: Date?, cursor: String?) async throws -> EntryPage {
            await park(); return EntryPage(entries: [], nextCursor: nil)
        }
        func fetchDeletions(since: Date?) async throws -> [Deletion] { await park(); return [] }
        func fetchCategory(id: String) async throws -> Category { await park(); throw URLError(.badURL) }
        func fetchEntry(id: String) async throws -> TimeEntry { await park(); throw URLError(.badURL) }
        func createCategory(_ category: Category) async throws {}
        func updateCategory(_ category: Category) async throws {}
        func deleteCategory(id: String) async throws {}
        func createEntry(_ entry: TimeEntry) async throws {}
        func updateEntry(_ entry: TimeEntry) async throws {}
        func deleteEntry(id: String) async throws {}
        func applyPlannerOperation(_ op: PlannerOperationPayload) async throws {}
        func fetchPlannerFeed(afterRevision: Int64, limit: Int) async throws -> PlannerFeedPage {
            await park(); return PlannerFeedPage(changes: [], watermarkRevision: 0, hasMore: false)
        }
    }

    /// Builds a coordinator whose first staging sync parks on `firstHold`
    /// and whose second parks on `secondHold`, reporting the commit. Lets a
    /// cancel/re-enroll race sequence deterministically: the stale
    /// enrollment and its replacement each hold their own gate.
    private func makeRacingCoordinator(
        firstHold: StageHold,
        secondHold: StageHold,
        onCommit: @escaping @MainActor (GuestAdoptionImport, String) -> Void
    ) -> GuestAdoptionCoordinator {
        var firstCall = true
        func stagingSync(_ staging: LocalStore, _ accountID: String) -> SyncController {
            let hold = firstCall ? firstHold : secondHold
            firstCall = false
            return SyncController(
                store: staging,
                remote: HoldCatalog(hold: hold),
                connectivity: MockConnectivity(connected: true)
            ) { accountID }
        }
        let coordinator = GuestAdoptionCoordinator(
            makeStaging: { LocalStore() },
            makeStagingSync: stagingSync
        )
        coordinator.onCommit = onCommit
        return coordinator
    }

    @Test("cancel during staging cannot claim; re-enroll to another account wins")
    func cancelDuringStagingThenReenroll() async throws {
        let base = temporaryBaseDirectory()
        let (guest, datasetID) = try await makeGuestWithData(base: base)
        let holdA = StageHold()
        let holdB = StageHold()
        var committedAccount: String?
        let coordinator = makeRacingCoordinator(firstHold: holdA, secondHold: holdB) { _, accountID in
            committedAccount = accountID
        }

        // First enrollment parks in staging; cancel it, then re-enroll to a
        // DIFFERENT account (also parked) before releasing either.
        let first = Task {
            try await coordinator.enroll(
                accountID: "cancelled-a", guest: guest, guestDatasetID: datasetID,
                stagingBaseURL: base.appendingPathComponent("staging-a")
            )
        }
        await holdA.waitForEntered()
        coordinator.cancel()
        #expect(!coordinator.isBusy)
        let second = Task {
            try await coordinator.enroll(
                accountID: "winner-b", guest: guest, guestDatasetID: datasetID,
                stagingBaseURL: base.appendingPathComponent("staging-b")
            )
        }
        await holdB.waitForEntered()
        await holdA.release()
        await holdB.release()

        // The stale enrollment fails closed WITHOUT touching the new one…
        await #expect(throws: AdoptionError.cancelled) { try await first.value }
        // …and the re-enroll commits to the account the user actually chose.
        try await second.value
        guard case .done(let accountID) = coordinator.phase, accountID == "winner-b" else {
            Issue.record("expected done(winner-b), got \(coordinator.phase)")
            return
        }
        #expect(committedAccount == "winner-b")
        // The guest is retired exactly once, by the winner.
        await #expect(throws: LocalStore.LocalStoreError.datasetRetired) {
            try await guest.categories()
        }
    }

    // MARK: - Mapping collisions

    @Test("duplicate lowercased destination names map first-wins without trapping")
    func duplicateLowercasedDestinationNames() {
        // Kelvin-sign U+212A lowercases to "k" in Swift but SQLite lower()
        // folds ASCII only — both rows survive the DB unique index, while the
        // old trapping dictionary build crashed after the claim.
        let first = Category(id: "d-kelvin", name: "K", icon: "tag",
                             createdAt: Date(), updatedAt: Date())
        let second = Category(id: "d-k", name: "k", icon: "tag",
                              createdAt: Date(), updatedAt: Date())
        let guest = Category(id: "g-1", name: "K", icon: "tag",
                             createdAt: Date(), updatedAt: Date())
        let snapshot = GuestHandoffSnapshot(
            transferID: "t", guestDatasetID: "g",
            categories: [guest],
            fingerprints: ["g-1": SeedFingerprint(id: "g-1", name: "K", icon: "tag")],
            entries: [], tasks: [], draft: nil
        )
        let mapping = GuestAdoptionCoordinator.resolveCategoryMapping(
            snapshot: snapshot, destinationCategories: [first, second])
        #expect(mapping["g-1"] == "d-kelvin")
    }

    // MARK: - Commit failure

    @Test("onCommit throwing records failed and leaves the guest usable and retryable")
    func onCommitThrowingKeepsGuestUsable() async throws {
        let base = temporaryBaseDirectory()
        let (guest, datasetID) = try await makeGuestWithData(base: base)
        struct Boom: Error {}
        let coordinator = makeCoordinator { _, _ in throw Boom() }
        do {
            try await coordinator.enroll(
                accountID: "dest-1", guest: guest, guestDatasetID: datasetID,
                stagingBaseURL: temporaryBaseDirectory()
            )
            Issue.record("expected the commit failure to throw")
        } catch is Boom {
        } catch {
            Issue.record("unexpected error: \(error)")
        }
        guard case .failed = coordinator.phase else {
            Issue.record("expected failed phase, got \(coordinator.phase)")
            return
        }
        // The claim fence lifted: the guest stays usable and retryable.
        #expect(try await guest.entries().count == 1)
        #expect(await guest.isGuestBound)

        // Retry with a working commit handler converges through the receipt.
        let stagingBase = temporaryBaseDirectory()
        var committed = false
        coordinator.reset()
        coordinator.onCommit = { _, _ in committed = true }
        try await coordinator.enroll(
            accountID: "dest-1", guest: guest, guestDatasetID: datasetID,
            stagingBaseURL: stagingBase
        )
        guard case .done = coordinator.phase else {
            Issue.record("expected done after retry, got \(coordinator.phase)")
            return
        }
        #expect(committed)
    }

    // MARK: - Golden path

    @Test("enroll stages, claims, imports, and commits")
    func enrollGoldenPath() async throws {
        let base = temporaryBaseDirectory()
        let (guest, datasetID) = try await makeGuestWithData(base: base)
        var committed: (GuestAdoptionImport, String)?
        let coordinator = makeCoordinator { adoption, accountID in
            committed = (adoption, accountID)
        }
        try await coordinator.enroll(
            accountID: "dest-1", guest: guest, guestDatasetID: datasetID,
            stagingBaseURL: temporaryBaseDirectory()
        )
        guard case .done(let accountID) = coordinator.phase, accountID == "dest-1" else {
            Issue.record("expected done phase, got \(coordinator.phase)")
            return
        }
        let (adoption, target) = try #require(committed)
        #expect(target == "dest-1")
        #expect(adoption.snapshot.entries.count == 1)
        #expect(adoption.snapshot.categories.count == 9)
        // The claim retired the guest for writes.
        do {
            _ = try await guest.categories()
            Issue.record("expected datasetRetired after commit")
        } catch let error as LocalStore.LocalStoreError {
            #expect(error == .datasetRetired)
        }
    }

    // MARK: - Guest dataset store

    @Test("guest choice persists, restores, and retires")
    func guestDatasetStoreCycle() {
        let defaults = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
        let store = GuestDatasetStore(defaults: defaults) { "fixed-id" }
        #expect(store.currentGuestDatasetID == nil)
        #expect(store.chooseNewGuest() == "fixed-id")
        let restored = GuestDatasetStore(defaults: defaults)
        #expect(restored.currentGuestDatasetID == "fixed-id")
        store.retire()
        #expect(store.currentGuestDatasetID == nil)
        #expect(GuestDatasetStore(defaults: defaults).currentGuestDatasetID == nil)
    }

    @Test("re-choosing returns the existing guest instead of orphaning it")
    func chooseNewGuestReusesExisting() {
        var calls = 0
        let defaults = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
        let store = GuestDatasetStore(defaults: defaults) {
            calls += 1
            return "id-\(calls)"
        }
        #expect(store.chooseNewGuest() == "id-1")
        // A second tap (e.g. after sign-out, when no dataset is active but
        // the choice names the old guest) restores the same file instead of
        // generating a new id and orphaning the old file on disk.
        #expect(store.chooseNewGuest() == "id-1")
        #expect(calls == 1)
    }

    @Test("pending cleanups stash, list, and clear")
    func pendingCleanupCycle() {
        let defaults = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
        let store = GuestDatasetStore(defaults: defaults)
        #expect(store.pendingCleanupIDs.isEmpty)
        store.stashPendingCleanup("g-1")
        store.stashPendingCleanup("g-1")
        store.stashPendingCleanup("g-2")
        #expect(store.pendingCleanupIDs == ["g-1", "g-2"])
        store.clearPendingCleanup("g-1")
        #expect(store.pendingCleanupIDs == ["g-2"])
    }
}
