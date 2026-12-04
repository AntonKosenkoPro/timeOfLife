import Testing
import Foundation
@testable import TimeOfLife

/// Stop serialization against guest → account adoption
/// (optional-account-sync): a Stop racing the handoff lands exactly once
/// in the intended dataset, and only completed entries ever sync.
@MainActor
@Suite("Guest Stop Serialization")
struct GuestStopSerializationTests {

    private func temporaryBaseDirectory() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
    }

    /// Settles the handoff by rebinding the same store to the destination
    /// account file (mirrors `AppContainer.completeAdoption` without the
    /// shell lifecycle).
    private final class RebindingGate: AdoptionHandoffGate, @unchecked Sendable {
        let store: LocalStore
        let base: URL
        let accountID: String
        init(store: LocalStore, base: URL, accountID: String) {
            self.store = store
            self.base = base
            self.accountID = accountID
        }
        @MainActor
        func settleHandoff() async {
            await store.closeAccount()
            try? await store.openAccount(userID: accountID, in: base)
        }
    }

    private func makeGuestStore(base: URL) async throws -> (LocalStore, String) {
        let datasetID = UUID().uuidString.lowercased()
        let store = LocalStore()
        try await store.openGuest(datasetID: datasetID, in: base)
        _ = try await store.seedStarterCategoriesIfNeeded(names: String.starterCategoryNames)
        return (store, datasetID)
    }

    @Test("stop before the claim saves to the guest with no relay work")
    func stopBeforeClaimStaysGuest() async throws {
        let base = temporaryBaseDirectory()
        let (store, _) = try await makeGuestStore(base: base)
        let service = TimerService(store: store)
        let startedAt = Date(timeIntervalSinceReferenceDate: 4_000)
        try await store.saveTimerDraft(activityText: "Jam", categoryIDs: [], startedAt: startedAt, notes: "n")
        let receipt = try await service.stopTimerDraft(
            text: "Jam", categoryIDs: [], startedAt: startedAt,
            endedAt: startedAt.addingTimeInterval(60), notes: "n", entryID: "entry-1"
        )
        #expect(receipt.entryID == "entry-1")
        let guestEntries = try await store.entries()
        #expect(guestEntries.count == 1)
        #expect(guestEntries[0].durationSeconds == 60)
        #expect(try await store.outboxRows().isEmpty)
    }

    @Test("stop after the claim lands exactly once in the account")
    func stopAfterClaimLandsInAccount() async throws {
        let base = temporaryBaseDirectory()
        let (store, _) = try await makeGuestStore(base: base)
        let startedAt = Date(timeIntervalSinceReferenceDate: 4_000)
        try await store.saveTimerDraft(activityText: "Jam", categoryIDs: [], startedAt: startedAt)
        _ = try await store.claimGuestForHandoff(transferID: "t-1")

        let service = TimerService(store: store)
        service.handoffGate = RebindingGate(store: store, base: base, accountID: "dest-1")
        let receipt = try await service.stopTimerDraft(
            text: "Jam", categoryIDs: [], startedAt: startedAt,
            endedAt: startedAt.addingTimeInterval(60), entryID: "entry-2"
        )
        #expect(receipt.entryID == "entry-2")
        #expect(receipt.accountUserID == "dest-1")

        // Exactly one completed entry in the account, with one outbox row.
        #expect(try await store.entries().count == 1)
        let rows = try await store.outboxRows()
        #expect(rows.count == 1)
        #expect(rows[0].resource == "entry")
        #expect(rows[0].op == "create")

        // A retry of the same logical stop converges without a duplicate.
        let replay = try await service.stopTimerDraft(
            text: "Jam", categoryIDs: [], startedAt: startedAt,
            endedAt: startedAt.addingTimeInterval(60), entryID: "entry-2"
        )
        #expect(replay.entryID == "entry-2")
        #expect(try await store.entries().count == 1)
        #expect(try await store.outboxRows().count == 1)
    }

    @Test("draft edits and transfers never queue running-entry uploads")
    func draftLifecycleQueuesNothing() async throws {
        let base = temporaryBaseDirectory()
        let (store, _) = try await makeGuestStore(base: base)
        let seeded = try await store.categories()
        let service = TimerService(store: store)
        try await service.startTimerDraft(text: "Jam", categoryIDs: [seeded[0].id])
        try await service.retagRunningDraft([seeded[1].id])
        try await service.updateTimerDraftNotes("humming")
        #expect(try await store.outboxRows().isEmpty)
        #expect(try await store.timerDraft() != nil)
    }

    @Test("linked stop after the claim completes the imported task once")
    func linkedStopAfterClaimCompletesOnce() async throws {
        let base = temporaryBaseDirectory()
        let (store, _) = try await makeGuestStore(base: base)
        let created = try await store.createPlannerTask(
            id: "task-9", name: "Linked", positionKey: PlannerPositionKey.initial,
            operationID: "op-1", categoryIDs: []
        )
        guard case .saved = created else {
            Issue.record("expected saved task")
            return
        }
        let startedAt = Date(timeIntervalSinceReferenceDate: 4_000)
        _ = try await store.claimTimerDraft(
            activityText: "Linked", categoryIDs: [], startedAt: startedAt,
            notes: "", plannerTaskID: "task-9"
        )
        // Stage what the adoption import writes: the task and the mapped
        // draft land in the destination file (task ids are preserved, so
        // the link survives the store switch).
        let scratch = LocalStore()
        try await scratch.openAccount(userID: "dest-1", in: base)
        _ = try await scratch.createPlannerTask(
            id: "task-9", name: "Linked", positionKey: PlannerPositionKey.initial,
            operationID: "import:task-9:create", categoryIDs: []
        )
        try await scratch.saveTimerDraft(
            activityText: "Linked", categoryIDs: [], startedAt: startedAt,
            notes: "", plannerTaskID: "task-9"
        )
        await scratch.closeAccount()
        _ = try await store.claimGuestForHandoff(transferID: "t-1")

        let service = TimerService(store: store)
        service.handoffGate = RebindingGate(store: store, base: base, accountID: "dest-1")
        _ = try await service.stopTimerDraft(
            text: "Linked", categoryIDs: [], startedAt: startedAt,
            endedAt: startedAt.addingTimeInterval(30), entryID: "entry-9"
        )
        // Exactly one completion is queued for the preserved task link
        // (the staged create stays; the stop adds the single complete).
        let task = try await store.plannerTask(id: "task-9")
        #expect(task?.completedOn != nil)
        let completions = try await store.outboxRows().filter {
            $0.resource == "planner_task" && $0.op == "update"
        }
        #expect(completions.count == 1)
    }

    @Test("stop after the claim remaps retired guest categories and prunes unknown ids")
    func stopAfterClaimRemapsCategories() async throws {
        let base = temporaryBaseDirectory()
        // Guest file: an untouched seeded starter on the running draft.
        // Untouched starters reuse the same-name destination row, so this
        // guest id will NOT exist in the destination catalog — exactly the
        // case the handoff remap exists for.
        let guest = LocalStore()
        let datasetID = UUID().uuidString.lowercased()
        try await guest.openGuest(datasetID: datasetID, in: base)
        let seeded: [Category]
        switch try await guest.seedStarterCategoriesIfNeeded(names: String.starterCategoryNames) {
        case .seeded(let categories):
            seeded = categories
        case .alreadySeeded:
            Issue.record("expected fresh guest seeding")
            return
        }
        guard let starter = seeded.first else {
            Issue.record("expected starter categories")
            return
        }
        let startedAt = Date(timeIntervalSinceReferenceDate: 4_000)
        try await guest.saveTimerDraft(
            activityText: "Jam", categoryIDs: [starter.id], startedAt: startedAt, notes: "n"
        )
        let snapshot = try await guest.claimGuestForHandoff(transferID: "t-catmap")

        // Destination file: a same-name rival for the untouched starter,
        // then the real import so the committed category map is exactly
        // what production writes.
        let scratch = LocalStore()
        try await scratch.openAccount(userID: "dest-1", in: base)
        let rival = Category(
            id: "dest-rival", name: starter.name, icon: "moonStars",
            createdAt: Date(timeIntervalSinceReferenceDate: 1_000),
            updatedAt: Date(timeIntervalSinceReferenceDate: 1_000)
        )
        _ = try await scratch.createCategory(rival)
        let mapping = GuestAdoptionCoordinator.resolveCategoryMapping(
            snapshot: snapshot,
            destinationCategories: try await scratch.categories()
        )
        try #require(mapping[starter.id] == rival.id)
        try await scratch.importGuestAdoption(GuestAdoptionImport(snapshot: snapshot, categoryMapping: mapping))
        await scratch.closeAccount()

        // A stop racing the handoff carries the stale guest id plus an
        // unknown id: after settle it must keep the mapped destination id
        // and prune the unknown one — never a silent loss of attribution.
        let service = TimerService(store: guest)
        service.handoffGate = RebindingGate(store: guest, base: base, accountID: "dest-1")
        let receipt = try await service.stopTimerDraft(
            text: "Jam", categoryIDs: [starter.id, "ghost-id"], startedAt: startedAt,
            endedAt: startedAt.addingTimeInterval(60), notes: "n", entryID: "entry-catmap"
        )
        #expect(receipt.entryID == "entry-catmap")
        #expect(receipt.accountUserID == "dest-1")
        #expect(try await guest.entry(id: "entry-catmap")?.categoryIDs == [rival.id])
    }
}
