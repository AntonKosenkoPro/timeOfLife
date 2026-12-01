import Testing
import Foundation
@testable import TimeOfLife

@MainActor
@Suite("Planner view model (day-planner 3.1/3.2)")
struct PlannerViewModelTests {
    // MARK: - Composer

    @Test("submit appends one task, clears the draft, and keeps order")
    func submitAppends() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "Read"
        await vm.submit()
        #expect(vm.draft.isEmpty)
        #expect(vm.snapshot.tasks.map(\.name) == ["Read"])
        #expect(vm.snapshot.total == 1)
        #expect(vm.snapshot.done == 0)
        #expect(try await store.plannerTasks().count == 1)
    }

    @Test("invalid submissions append nothing and keep the draft")
    func invalidSubmitKeepsDraft() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "   "
        await vm.submit()
        #expect(vm.draft == "   ")
        #expect(try await store.plannerTasks().isEmpty)
        vm.draft = String(repeating: "x", count: 61)
        await vm.submit()
        #expect(try await store.plannerTasks().isEmpty)
    }

    @Test("consecutive Returns append in submission order")
    func consecutiveSubmits() async throws {
        let (vm, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "First"
        await vm.submit()
        vm.draft = "Second"
        await vm.submit()
        #expect(vm.draft.isEmpty)
        #expect(vm.snapshot.tasks.map(\.name) == ["First", "Second"])
        // The last row holds the largest key (the projection sorts by
        // `(positionKey, id)`), so appending stays at the end after reloads.
        let keys = vm.snapshot.tasks.map(\.positionKey)
        #expect(keys == keys.sorted())
    }

    // MARK: - Chips (9.1: a single line between composer and keyboard — tap fills)

    @Test("chips filter newest-first and fill without submitting")
    func chipsFill() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        // Committed entries feed the chip pool (local Recents).
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Reading",
            startedAt: Date(timeIntervalSinceReferenceDate: 1_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 1_600), durationSeconds: 600
        ))
        _ = try await store.createEntry(TimeEntry(
            id: "e2", activityText: "Read docs",
            startedAt: Date(timeIntervalSinceReferenceDate: 2_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 2_600), durationSeconds: 600
        ))
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.draft = "read"
        let chips = vm.chips
        #expect(chips.map(\.activityText) == ["Read docs", "Reading"])
        vm.fillFromChip(chips[0])
        #expect(vm.draft == "Read docs")
        #expect(vm.snapshot.total == 0)
        #expect(try await store.plannerTasks().isEmpty)
    }

    @Test("empty draft shows the full capped strip")
    func emptyDraftShowsFullStrip() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        for index in 0..<7 {
            _ = try await store.createEntry(TimeEntry(
                id: "e\(index)", activityText: "Entry \(index)",
                startedAt: Date(timeIntervalSinceReferenceDate: Double(1_000 + index * 100)),
                endedAt: Date(timeIntervalSinceReferenceDate: Double(1_600 + index * 100)), durationSeconds: 600
            ))
        }
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.draft = ""
        // Newest-first, capped at the display cap even with no filter.
        #expect(vm.chips.map(\.activityText) == (2...6).reversed().map { "Entry \($0)" })
        #expect(vm.chips.count == PlannerViewModel.chipDisplayCap)
        vm.draft = "   "
        #expect(vm.chips.map(\.activityText) == (2...6).reversed().map { "Entry \($0)" })
    }

    @Test("no-match draft shows the placeholder instead of an empty strip")
    func noMatchDraftShowsPlaceholder() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Reading",
            startedAt: Date(timeIntervalSinceReferenceDate: 1_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 1_600), durationSeconds: 600
        ))
        vm.invalidate()
        await vm.loadIfNeeded()
        // Empty draft: the full strip, never the placeholder.
        vm.draft = ""
        #expect(vm.chips.map(\.activityText) == ["Reading"])
        #expect(vm.showsChipsNoMatch == false)
        // Blank draft normalizes to empty: still the full strip.
        vm.draft = "   "
        #expect(vm.chips.map(\.activityText) == ["Reading"])
        #expect(vm.showsChipsNoMatch == false)
        // A matching prefix filters the strip without the placeholder.
        vm.draft = "read"
        #expect(vm.chips.map(\.activityText) == ["Reading"])
        #expect(vm.showsChipsNoMatch == false)
        // A draft matching nothing empties the strip and raises the flag.
        vm.draft = "zzz"
        #expect(vm.chips.isEmpty)
        #expect(vm.showsChipsNoMatch)
    }

    // MARK: - Checklist

    @Test("toggle completes in place and reopens at the same position")
    func toggleComplete() async throws {
        let (vm, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        vm.draft = "B"
        await vm.submit()
        // Append order: "B" sits at the end.
        #expect(vm.snapshot.tasks.map(\.name) == ["A", "B"])
        let first = try #require(vm.snapshot.tasks.first)
        await vm.toggleComplete(first)
        #expect(vm.snapshot.tasks.map(\.name) == ["A", "B"])
        #expect(vm.snapshot.done == 1)
        await vm.toggleComplete(try #require(vm.snapshot.tasks.first))
        #expect(vm.snapshot.done == 0)
        #expect(vm.snapshot.tasks.map(\.name) == ["A", "B"])
    }

    @Test("sheet edit renames and retags in place with no entry change")
    func sheetEditRenamesAndRetags() async throws {
        let (vm, store) = await makeContext(categories: [("c1", "Work"), ("c2", "Gym")])
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        vm.beginEdit(task)
        vm.sheetName = "Zed"
        vm.sheetCategoryIDs = ["c1", "c2"]
        #expect(vm.isSheetSaveEnabled)
        let closed = await vm.saveSheet()
        #expect(closed)
        #expect(vm.editingTask == nil)
        #expect(vm.snapshot.tasks.map(\.name) == ["Zed"])
        #expect(vm.snapshot.tasks.first?.categoryIDs == ["c1", "c2"])
        // Position kept; no timer or entry touched.
        #expect(try await store.plannerTask(id: task.id)?.positionKey == task.positionKey)
        #expect(try await store.timerDraft() == nil)
        #expect(try await store.recents(limit: 10).isEmpty)
        // One field intent per changed field (alongside the create row).
        let intents = try await store.outboxRows().compactMap { row -> String? in
            guard let payload = row.payload?.data(using: .utf8) else { return nil }
            return try? JSONDecoder().decode(PlannerOperationPayload.self, from: payload).intent
        }.filter { $0 != PlannerIntent.create.rawValue }
        #expect(intents.sorted() == ["rename", "retag"])
    }

    @Test("sheet tag-only edit sends no rename")
    func sheetTagOnlyEditSendsNoRename() async throws {
        let (vm, store) = await makeContext(categories: [("c1", "Work")])
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        let before = try await store.outboxRowCount()
        vm.beginEdit(task)
        vm.sheetName = task.name
        vm.sheetCategoryIDs = ["c1"]
        #expect(await vm.saveSheet())
        #expect(vm.snapshot.tasks.first?.categoryIDs == ["c1"])
        #expect(vm.snapshot.tasks.first?.name == "A")
        let rows = try await store.outboxRows()
        #expect(rows.count == before + 1)
        let payload = try #require(rows.last?.payload?.data(using: .utf8))
        let op = try JSONDecoder().decode(PlannerOperationPayload.self, from: payload)
        #expect(op.intent == PlannerIntent.retag.rawValue)
        #expect(op.categoryIDs == ["c1"])
        #expect(op.name == nil)
    }

    @Test("sheet keeps invalid drafts open with no write")
    func sheetSaveKeepsInvalidDraftOpen() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        let before = try await store.outboxRowCount()
        vm.beginEdit(task)
        vm.sheetName = "   "
        #expect(vm.isSheetSaveEnabled == false)
        #expect(await vm.saveSheet() == false)
        #expect(vm.editingTask != nil)
        #expect(vm.snapshot.tasks.map(\.name) == ["A"])
        #expect(try await store.outboxRowCount() == before)
    }

    @Test("identical names stay independent through edits")
    func duplicateNamesIndependent() async throws {
        let (vm, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "Read"
        await vm.submit()
        vm.draft = "Read"
        await vm.submit()
        #expect(vm.snapshot.tasks.count == 2)
        await vm.toggleComplete(vm.snapshot.tasks[1])
        #expect(vm.snapshot.tasks[0].completedOn == nil)
        #expect(vm.snapshot.tasks[1].completedOn != nil)
    }

    @Test("move reallocates between visible neighbors without rewriting others")
    func moveReorders() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        for name in ["A", "B", "C"] {
            vm.draft = name
            await vm.submit()
        }
        // Append order: oldest first.
        #expect(vm.snapshot.tasks.map(\.name) == ["A", "B", "C"])
        let keysBefore = Dictionary(uniqueKeysWithValues: vm.snapshot.tasks.map { ($0.name, $0.positionKey) })
        // Move A (index 0) to the end (index 3).
        await vm.move(from: IndexSet(integer: 0), to: 3)
        #expect(vm.snapshot.tasks.map(\.name) == ["B", "C", "A"])
        // B and C kept their keys; only A moved.
        for task in vm.snapshot.tasks where task.name != "A" {
            #expect(task.positionKey == keysBefore[task.name])
        }
        let moved = try #require(vm.snapshot.tasks.last)
        #expect(moved.positionKey > (try await store.plannerTask(id: vm.snapshot.tasks[1].id)?.positionKey ?? ""))
    }

    @Test("delete buffers and undo restores at the same position")
    func deleteUndo() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        vm.draft = "B"
        await vm.submit()
        // Append order: "B" sits at the end.
        #expect(vm.snapshot.tasks.map(\.name) == ["A", "B"])
        let outboxBefore = try await store.outboxRowCount()
        let first = try #require(vm.snapshot.tasks.first)
        await vm.delete(id: first.id)
        #expect(vm.snapshot.tasks.map(\.name) == ["B"])
        // Buffered: no outbox row yet.
        #expect(try await store.outboxRowCount() == outboxBefore)
        await vm.performUndo()
        #expect(vm.snapshot.tasks.map(\.name) == ["A", "B"])
        #expect(try await store.outboxRowCount() == outboxBefore)
    }

    @Test("bulk delete surfaces a persistence failure and still reconciles")
    func bulkDeleteFailureReconciles() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        vm.draft = "B"
        await vm.submit()
        #expect(vm.snapshot.tasks.count == 2)
        // Break the undo buffer so the delete transaction cannot persist.
        try await store.queue.write { db in
            try db.execute(sql: "DROP TABLE undo_buffer")
        }
        await vm.delete(ids: vm.snapshot.tasks.map(\.id))
        #expect(vm.errorMessage == L10n.errorLocalPersistence.text)
        // Nothing was removed and the snapshot reconciled (no ghost rows).
        #expect(try await store.plannerTasks().count == 2)
        #expect(vm.snapshot.tasks.count == 2)
    }

    // MARK: - One-tap Start

    @Test("start uses the task categories when present, else Recents fallback")
    func startUsesTaskCategoriesOverRecents() async throws {
        let (vm, store) = await makeContext(categories: [("c1", "Work"), ("c2", "Gym")])
        await vm.loadIfNeeded()
        // The same text exists in Recents with a different set: the task's
        // own set must win, not the inherited one.
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Read",
            startedAt: Date(timeIntervalSinceReferenceDate: 1_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 1_600), durationSeconds: 600,
            categoryIDs: ["c1"]
        ))
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.draft = "Read"
        await vm.submit()
        // Tag the task through the sheet (its own set differs from Recents).
        var task = try #require(vm.snapshot.tasks.first)
        vm.beginEdit(task)
        vm.sheetCategoryIDs = ["c2"]
        #expect(await vm.saveSheet())
        task = try #require(vm.snapshot.tasks.first)
        #expect(await vm.startTask(task))
        let draft = try #require(try await store.timerDraft())
        #expect(draft.activityText == "Read")
        #expect(draft.categoryIDs == ["c2"])
        #expect(draft.plannerTaskID == task.id)
    }

    @Test("start copies the name and inherits exact-text categories")
    func startInherits() async throws {
        let (vm, store) = await makeContext(categories: [("c1", "Work")])
        await vm.loadIfNeeded()
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Read",
            startedAt: Date(timeIntervalSinceReferenceDate: 1_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 1_600), durationSeconds: 600,
            categoryIDs: ["c1"]
        ))
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.draft = "Read"
        await vm.submit()
        let started = await vm.startTask(try #require(vm.snapshot.tasks.first))
        #expect(started)
        let draft = try #require(try await store.timerDraft())
        #expect(draft.activityText == "Read")
        #expect(draft.categoryIDs == ["c1"])
        #expect(draft.plannerTaskID == vm.snapshot.tasks.first?.id)
    }

    @Test("a second Start never replaces an active run")
    func secondStartRefused() async throws {
        let (vm, store) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        vm.draft = "B"
        await vm.submit()
        // Append order: the newest ("B") sits last and starts last.
        #expect(await vm.startTask(vm.snapshot.tasks[1]))
        // The other task's Start starts nothing and keeps the checklist usable.
        #expect(await vm.startTask(vm.snapshot.tasks[0]) == false)
        let draft = try #require(try await store.timerDraft())
        #expect(draft.activityText == "B")
        #expect(vm.snapshot.tasks.count == 2)
    }

    @Test("starting a completed task does nothing")
    func startCompletedNoop() async throws {
        let (vm, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        await vm.toggleComplete(try #require(vm.snapshot.tasks.first))
        #expect(await vm.startTask(try #require(vm.snapshot.tasks.first)) == false)
    }

    // MARK: - Helpers

    private func makeContext(
        categories: [(id: String, name: String)] = []
    ) async -> (vm: PlannerViewModel, store: LocalStore) {
        // swiftlint:disable:next force_try
        let store = try! LocalStore(url: temporaryStoreURL())
        for (id, name) in categories {
            _ = try? await store.createCategory(Category(id: id, name: name, icon: CatalogIcon.tag.rawValue))
        }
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
            .appendingPathComponent(LocalStore.databaseFileName(userID: "planner-vm"))
    }
}
