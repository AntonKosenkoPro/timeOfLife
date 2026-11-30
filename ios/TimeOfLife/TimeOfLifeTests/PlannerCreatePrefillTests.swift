import Testing
import Foundation
@testable import TimeOfLife

/// Compose-control sheet seeding (owner steering on §27/§28): tapping the
/// New task pencil SHALL prefill the create sheet from the inline composer —
/// Name from the current draft (manually typed or filled from a suggestion),
/// Categories from the staged ordered suggestion set (empty for plain typed
/// input), Notes always blank. An empty draft still opens a blank form.
/// Opening the sheet never submits; cancelling preserves the inline draft
/// (and any staged set); a successful create clears the draft so no stale
/// text survives. The sheets SHALL present from the empty list too (the
/// first-task entry point) — not only when rows exist.
///
/// Failing-first: prefill + clear + empty-mount assertions go red on the
/// blank-on-open tree and green after the fix.
@MainActor
@Suite("Planner create prefill (compose pencil seeds the sheet)", .serialized)
struct PlannerCreatePrefillTests {
    @Test("a plain typed draft seeds the name with empty categories and notes")
    func plainTypedDraftSeedsNameOnly() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        let outboxBefore = try await store.outboxRowCount()
        vm.draft = "Read"
        vm.beginCreate()
        #expect(vm.isCreatingTask)
        #expect(vm.editingTask == nil)
        #expect(vm.sheetName == "Read")
        #expect(vm.sheetCategoryIDs.isEmpty)
        #expect(vm.sheetNotes.isEmpty)
        #expect(vm.isSheetSaveEnabled, "a valid typed draft opens a savable sheet")
        // Opening the sheet never submits: no task, no outbox row.
        #expect(vm.snapshot.tasks.isEmpty)
        #expect(try await store.outboxRowCount() == outboxBefore)
        #expect(try await store.plannerTasks().isEmpty)
        // The inline draft is untouched by the open.
        #expect(vm.draft == "Read")
    }

    @Test("a suggestion-filled draft seeds the staged ordered set with blank notes")
    func stagedChipSeedsOrderedSet() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        let outboxBefore = try await store.outboxRowCount()
        vm.fillFromChip(RecentEntry(activityText: "Gym", categoryIDs: ["c2", "c1"], startedAt: Date()))
        vm.beginCreate()
        #expect(vm.sheetName == "Gym")
        #expect(vm.sheetCategoryIDs == ["c2", "c1"], "order preserved from the staged set")
        #expect(vm.sheetNotes.isEmpty, "notes always seed blank")
        #expect(vm.isSheetSaveEnabled)
        #expect(vm.snapshot.tasks.isEmpty, "opening the sheet creates nothing")
        #expect(try await store.outboxRowCount() == outboxBefore)
        #expect(vm.draft == "Gym", "the inline draft survives the open")
    }

    @Test("an empty draft still opens a blank form")
    func emptyDraftOpensBlank() async throws {
        let (vm, _) = await makeContext()
        await vm.loadIfNeeded()
        #expect(vm.draft.isEmpty)
        vm.beginCreate()
        #expect(vm.isCreatingTask)
        #expect(vm.sheetName.isEmpty)
        #expect(vm.sheetCategoryIDs.isEmpty)
        #expect(vm.sheetNotes.isEmpty)
        #expect(vm.isSheetSaveEnabled == false, "blank name disables save")
    }

    @Test("cancelling the seeded sheet keeps the draft and the staged set")
    func cancelPreservesDraftAndStagedSet() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        vm.fillFromChip(RecentEntry(activityText: "Gym", categoryIDs: ["c2", "c1"], startedAt: Date()))
        let outboxBefore = try await store.outboxRowCount()
        vm.beginCreate()
        // Abandoned sheet typing writes nothing.
        vm.sheetName = "Zed"
        vm.sheetCategoryIDs = ["c9"]
        vm.sheetNotes = "abandoned"
        vm.cancelEdit()
        #expect(vm.isCreatingTask == false)
        #expect(vm.editingTask == nil)
        #expect(vm.draft == "Gym", "cancel leaves the inline draft intact")
        #expect(try await store.outboxRowCount() == outboxBefore)
        #expect(vm.snapshot.tasks.isEmpty)
        // The staged set survives the cancel: reopening seeds it again.
        vm.beginCreate()
        #expect(vm.sheetName == "Gym")
        #expect(vm.sheetCategoryIDs == ["c2", "c1"])
        #expect(vm.sheetNotes.isEmpty)
    }

    @Test("reopening with a new draft shows no stale sheet data")
    func reopenShowsFreshPrefill() async throws {
        let (vm, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "Alpha"
        vm.beginCreate()
        vm.sheetName = "Zed"
        vm.cancelEdit()
        vm.draft = "Beta"
        vm.beginCreate()
        #expect(vm.sheetName == "Beta", "no stale Zed from the abandoned sheet")
        #expect(vm.sheetCategoryIDs.isEmpty, "plain typed input stages nothing")
        #expect(vm.sheetNotes.isEmpty)
    }

    @Test("saving the seeded sheet creates the tagged task and clears the draft")
    func saveSeededSheetCreatesAndClearsDraft() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        vm.fillFromChip(RecentEntry(activityText: "Gym", categoryIDs: ["c2", "c1"], startedAt: Date()))
        vm.beginCreate()
        #expect(await vm.saveSheet(), "the seeded sheet saves")
        #expect(vm.isCreatingTask == false, "a successful save closes the sheet")
        let created = try #require(vm.snapshot.tasks.first)
        #expect(created.name == "Gym")
        #expect(created.categoryIDs == ["c2", "c1"])
        #expect(created.notes.isEmpty)
        #expect(vm.draft.isEmpty, "no stale draft survives a successful create")
        #expect(try await store.plannerTasks().map(\.name) == ["Gym"])
    }

    @Test("the create sheet presents from the empty list, not only with rows")
    func sheetPresentsFromEmptyList() throws {
        let source = try viewSource()
        #expect(source.contains(".sheet(item: $vm.editingTask)"), "edit sheet stays mounted")
        #expect(source.contains(".sheet(isPresented: $vm.isCreatingTask)"), "create sheet stays mounted")
        #expect(!taskListBody(source).contains(".sheet("), "no sheet may live on the list-only branch — the first task could never open it")
    }

    // MARK: - Helpers

    private func makeContext() async -> (vm: PlannerViewModel, store: LocalStore) {
        // swiftlint:disable:next force_try
        let store = try! LocalStore(url: temporaryStoreURL())
        let vm = PlannerViewModel(
            store: store,
            undoBuffer: UndoBufferStore(store: store),
            timer: TimerService(store: store)
        )
        return (vm, store)
    }

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "planner-prefill"))
    }

    /// Reads `PlannerView.swift` for the structural mount pin (the §25
    /// `featureSource` precedent): resolved from this file's own path, so a
    /// move of the view fails loudly instead of passing vacuously.
    private func viewSource() throws -> String {
        let testsDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let url = testsDir
            .deletingLastPathComponent()
            .appendingPathComponent("TimeOfLife/Features/Planner/Views/PlannerView.swift")
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// The `taskList` computed property body: the list-only branch gated on
    /// a non-empty snapshot (the `emptyHint` else-path mounts no list).
    private func taskListBody(_ source: String) -> String {
        guard let start = source.range(of: "private var taskList: some View") else { return "" }
        return String(source[start.lowerBound...])
    }
}
