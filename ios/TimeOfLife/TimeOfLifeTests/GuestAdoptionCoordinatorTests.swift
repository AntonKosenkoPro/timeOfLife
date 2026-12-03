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
            Issue.record("expected noGuestDataset without a commit handler")
        } catch let error as AdoptionError {
            #expect(error == .noGuestDataset)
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
}
