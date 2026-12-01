import Testing
import Foundation
@testable import TimeOfLife

/// Day-planner §30.2: reentrant submit / next-draft guards. One logical
/// submit appends exactly one task and consumes only the draft it
/// dispatched — a draft (or staged set) typed while the round-trip was
/// pending survives. One logical sheet save creates exactly one task.
/// Async-let children interleave at suspension points on this actor, so
/// the second call deterministically lands inside the first round-trip.
@MainActor
@Suite("Planner section 30 (reentrant submit and save guards)", .serialized)
struct PlannerSection30Tests {
    @Test("concurrent Returns on the same draft save once")
    func concurrentSubmitsSaveOnce() async throws {
        let (vm, store, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        async let first: Void = vm.submit()
        async let second: Void = vm.submit()
        await first
        await second
        // One row, one outbox row carrying the create intent, one success
        // haptic — the second Return submitted nothing and queued no retry.
        #expect(vm.snapshot.tasks.map(\.name) == ["A"])
        #expect(vm.draft.isEmpty, "the untouched draft is consumed once")
        #expect(recorded.events == [.success])
        let rows = try await plannerOutboxRows(store)
        #expect(rows.count == 1)
        #expect(try intent(of: rows[0]) == PlannerIntent.create.rawValue)
    }

    @Test("the guard releases after the round-trip settles")
    func sequentialRepeatSubmitSavesAgain() async throws {
        let (vm, store, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        vm.draft = "A"
        await vm.submit()
        #expect(vm.snapshot.tasks.map(\.name) == ["A", "A"])
        #expect(try await plannerOutboxRows(store).count == 2)
    }

    @Test("text typed while pending survives the earlier success")
    func pendingDraftSurvivesSuccess() async throws {
        let (vm, store, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        // The haptic seam fires after the write commits but before the
        // clear: typing there is exactly "while pending".
        recorded.onEvent = { if $0 == .success { vm.draft = "B" } }
        await vm.submit()
        #expect(vm.snapshot.tasks.map(\.name) == ["A"])
        #expect(vm.draft == "B", "text typed while pending survives")
        let rows = try await plannerOutboxRows(store)
        #expect(rows.count == 1)
        // The survived draft stays submittable: the next Return after the
        // commit saves it (single-flight released, not stuck).
        recorded.onEvent = nil
        await vm.submit()
        #expect(vm.snapshot.tasks.map(\.name) == ["A", "B"])
        #expect(vm.draft.isEmpty)
    }

    @Test("a staged set tapped while pending survives identical text")
    func pendingStagedSetSurvivesSuccess() async throws {
        let (vm, store, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        // Retap for the next draft at the same seam: same text, new set.
        recorded.onEvent = {
            if $0 == .success {
                vm.fillFromChip(RecentEntry(activityText: "A", categoryIDs: ["c9"], startedAt: Date()))
            }
        }
        await vm.submit()
        // The row carries the dispatched (empty) set, not the retapped one.
        #expect(vm.snapshot.tasks.first?.categoryIDs.isEmpty == true)
        #expect(vm.draft == "A")
        #expect(vm.snapshot.tasks.map(\.name) == ["A"])
        let rows = try await plannerOutboxRows(store)
        #expect(rows.count == 1)
    }

    @Test("concurrent sheet saves create once with notes on the single intent")
    func concurrentSheetSavesCreateOnce() async throws {
        let (vm, store, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.beginCreate()
        vm.sheetName = "B"
        vm.sheetCategoryIDs = ["c1"]
        vm.sheetNotes = "chapter 9"
        async let first: Bool = vm.saveSheet()
        async let second: Bool = vm.saveSheet()
        let results = await [first, second]
        // Exactly one save wins; the loser writes nothing and queues no row.
        #expect(results.filter { $0 }.count == 1)
        #expect(vm.snapshot.tasks.map(\.name) == ["B"])
        #expect(vm.snapshot.tasks.first?.notes == "chapter 9")
        #expect(recorded.events.isEmpty, "the sheet path owns no haptic")
        let rows = try await plannerOutboxRows(store)
        #expect(rows.count == 1)
        let payload = try decode(rows[0])
        #expect(payload.intent == PlannerIntent.create.rawValue)
        #expect(payload.notes == "chapter 9")
        #expect(payload.categoryIDs == ["c1"])
    }

    // MARK: - Helpers

    private func plannerOutboxRows(_ store: LocalStore) async throws -> [OutboxRow] {
        try await store.outboxRows().filter { $0.resource == LocalStore.plannerResource }
    }

    private func intent(of row: OutboxRow) throws -> String {
        try decode(row).intent
    }

    private func decode(_ row: OutboxRow) throws -> PlannerOperationPayload {
        let data = try #require(row.payload?.data(using: .utf8))
        return try JSONDecoder().decode(PlannerOperationPayload.self, from: data)
    }

    /// A haptic recorder standing in for the generators (day-planner 17.3
    /// precedent), with a hook for typing mid-round-trip through the seam.
    private final class HapticRecorder {
        var events: [PlannerHaptic] = []
        var onEvent: ((PlannerHaptic) -> Void)?
        func record(_ event: PlannerHaptic) {
            events.append(event)
            onEvent?(event)
        }
    }

    private func makeContext() async -> (vm: PlannerViewModel, store: LocalStore, recorded: HapticRecorder) {
        // swiftlint:disable:next force_try
        let store = try! LocalStore(url: temporaryStoreURL())
        let recorded = HapticRecorder()
        let vm = PlannerViewModel(
            store: store,
            undoBuffer: UndoBufferStore(store: store),
            timer: TimerService(store: store)
        ) { recorded.record($0) }
        return (vm, store, recorded)
    }

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "planner-s30"))
    }
}
