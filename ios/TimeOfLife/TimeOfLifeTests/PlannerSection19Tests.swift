import Testing
import Foundation
@testable import TimeOfLife

/// Day-planner §19: the blocked-Start inline error, the explicit
/// running-delete error, the aligned red destructive `Delete`, and the
/// read-only running name. (§21 deletes the 19.5 detached dismiss; the
/// sole dismiss path is Return on an empty draft, pinned by the §18
/// `emptyReturnDispatchResignsExplicitly` test and the 7.1
/// focus-lifetime suite.)
/// Pins VM helpers; haptics via the seam.
@MainActor
@Suite("Planner section 19 (explicit errors, aligned Delete, read-only name)", .serialized)
struct PlannerSection19Tests {
    // MARK: - 19.1 blocked-Start error

    @Test("a blocked Start records the inline error with the reject haptic and starts nothing")
    func blockedStartSetsErrorAndRejects() async throws {
        let (vm, store, _, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        try await store.saveTimerDraft(activityText: "Read docs", categoryIDs: [], startedAt: Date())
        vm.invalidate()
        await vm.loadIfNeeded()
        #expect(vm.blockedStartTaskID == nil)
        vm.rejectDisabledStart(for: task)
        #expect(vm.blockedStartTaskID == task.id)
        #expect(recorded.events == [.success, .reject])
        // The en copy is pinned through the explicit bundle
        // (locale-proof, the `notesPlaceholders` precedent).
        #expect(try enString(for: "planner.blockedStart") == "Stop the timer first.")
        // Starts nothing: the stored draft is untouched and `startTask`
        // still refuses the replacement at the store boundary.
        #expect(try await store.timerDraft()?.activityText == "Read docs")
        #expect(await vm.startTask(task) == false)
    }

    @Test("the blocked error clears when the run goes idle")
    func blockedErrorClearsWhenIdle() async throws {
        let (vm, store, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        try await store.saveTimerDraft(activityText: "Read docs", categoryIDs: [], startedAt: Date())
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.rejectDisabledStart(for: task)
        #expect(vm.blockedStartTaskID == task.id)
        try await store.clearTimerDraft()
        vm.invalidate()
        await vm.loadIfNeeded()
        #expect(vm.blockedStartTaskID == nil)
    }

    @Test("the blocked error clears on a successful Start")
    func blockedErrorClearsOnSuccessfulStart() async throws {
        let (vm, store, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        try await store.saveTimerDraft(activityText: "Read docs", categoryIDs: [], startedAt: Date())
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.rejectDisabledStart(for: task)
        #expect(vm.blockedStartTaskID == task.id)
        try await store.clearTimerDraft()
        vm.invalidate()
        await vm.loadIfNeeded()
        #expect(await vm.startTask(try #require(vm.snapshot.tasks.first)))
        #expect(vm.blockedStartTaskID == nil)
    }

    // MARK: - 19.2 running-delete error

    @Test("a running-delete tap shows the explicit error with the reject haptic and deletes nothing")
    func runningDeleteShowsExplicitError() async throws {
        let (vm, _, undoBuffer, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        #expect(await vm.startTask(task))
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.beginEdit(try #require(vm.snapshot.tasks.first))
        #expect(vm.isEditingRunningTask)
        #expect(await vm.attemptDeleteEditingTask() == false)
        #expect(recorded.events == [.success, .reject])
        // The en copy is pinned through the explicit bundle.
        #expect(try enString(for: "planner.deleteRunning") == "You can't delete the running task")
        #expect(vm.deleteBlockedMessage == "You can't delete the running task")
        // Deletes nothing: the row stays, the sheet stays open, and no
        // undo row is buffered.
        #expect(vm.snapshot.tasks.map(\.id) == [task.id])
        #expect(vm.editingTask?.id == task.id)
        #expect(try await undoBuffer.mostRecent() == nil)
    }

    @Test("the blocked-delete error clears on a fresh scope and on save")
    func deleteBlockedErrorClearsOnScopeAndSave() async throws {
        let (vm, _, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        #expect(await vm.startTask(task))
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.beginEdit(try #require(vm.snapshot.tasks.first))
        #expect(await vm.attemptDeleteEditingTask() == false)
        #expect(vm.deleteBlockedMessage != nil)
        // A fresh sheet scope clears it.
        vm.beginEdit(try #require(vm.snapshot.tasks.first))
        #expect(vm.deleteBlockedMessage == nil)
        #expect(await vm.attemptDeleteEditingTask() == false)
        #expect(vm.deleteBlockedMessage != nil)
        // A successful save clears it too.
        vm.sheetNotes = "chapter 3"
        #expect(await vm.saveSheet())
        #expect(vm.deleteBlockedMessage == nil)
    }

    // MARK: - Auto-dismiss (issue #269 item 2)

    @Test("a repeated reject re-arms the blocked-Start timer and it auto-clears")
    func blockedStartRearmsAndAutoClears() async throws {
        let (vm, _, _, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        vm.draft = "B"
        await vm.submit()
        let tasks = vm.snapshot.tasks
        let first = try #require(tasks.first)
        let second = try #require(tasks.last)
        vm.blockedErrorLifetime = .milliseconds(500)
        vm.rejectDisabledStart(for: first)
        try await Task.sleep(for: .milliseconds(260))
        // A new reject takes over before the first timer fires.
        vm.rejectDisabledStart(for: second)
        #expect(vm.blockedStartTaskID == second.id)
        // Past the first timer's original deadline: the cancelled firing
        // must not cut the second error short.
        try await Task.sleep(for: .milliseconds(260))
        #expect(vm.blockedStartTaskID == second.id)
        // Past the second timer's deadline: faded out.
        try await Task.sleep(for: .milliseconds(400))
        #expect(vm.blockedStartTaskID == nil)
        // Haptics preserved through the re-arm.
        #expect(recorded.events == [.success, .success, .reject, .reject])
    }

    @Test("a running-delete error auto-clears and scope changes cancel it")
    func deleteBlockedAutoClearsAndScopeCancels() async throws {
        let (vm, _, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        #expect(await vm.startTask(task))
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.blockedErrorLifetime = .milliseconds(50)
        vm.beginEdit(try #require(vm.snapshot.tasks.first))
        #expect(await vm.attemptDeleteEditingTask() == false)
        #expect(vm.deleteBlockedMessage != nil)
        // Timed fade while the sheet stays open.
        try await Task.sleep(for: .milliseconds(300))
        #expect(vm.deleteBlockedMessage == nil)
        #expect(vm.editingTask != nil)
        // A fresh scope clears instantly and cancels the pending timer.
        #expect(await vm.attemptDeleteEditingTask() == false)
        #expect(vm.deleteBlockedMessage != nil)
        vm.beginEdit(try #require(vm.snapshot.tasks.first))
        #expect(vm.deleteBlockedMessage == nil)
        // Editor cancel clears too, with no stale firing afterwards.
        #expect(await vm.attemptDeleteEditingTask() == false)
        #expect(vm.deleteBlockedMessage != nil)
        vm.cancelEdit()
        #expect(vm.deleteBlockedMessage == nil)
        // Past the cancelled timer's deadline: a cancel that cleared the
        // message without cancelling the pending dismiss would still pass
        // the immediate read above, so re-assert after the sleep.
        try await Task.sleep(for: .milliseconds(300))
        #expect(vm.deleteBlockedMessage == nil, "stale delete-blocked timer fired after cancel")
    }

    // MARK: - 19.3 Delete parity

    @Test("the shared Delete copy reads plain Delete")
    func sharedDeleteCopyReadsPlainDelete() throws {
        // HIG destructive wording, shared by the entry form and the sheet.
        #expect(try enString(for: "entry.deleteConfirm") == "Delete")
    }

    // MARK: - 19.4 read-only name

    @Test("a running-task sheet save converges categories and notes with the locked name")
    func runningTaskSheetConvergesLiveFields() async throws {
        let (vm, store, _, _) = await makeContext(categories: [("c1", "Work"), ("c2", "Gym")])
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        #expect(await vm.startTask(task))
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.beginEdit(try #require(vm.snapshot.tasks.first))
        #expect(vm.isEditingRunningTask)
        // The name draft is prefilled and untouched (the sheet locks the
        // Name card for the running task); Categories and Notes stay editable.
        #expect(vm.sheetName == "A")
        vm.sheetCategoryIDs = ["c1"]
        vm.sheetNotes = "chapter 3"
        #expect(await vm.saveSheet())
        #expect(vm.snapshot.tasks.first?.name == "A")
        #expect(vm.snapshot.tasks.first?.categoryIDs == ["c1"])
        #expect(vm.snapshot.tasks.first?.notes == "chapter 3")
        let draft = try #require(try await store.timerDraft())
        #expect(draft.activityText == "A")
        #expect(draft.categoryIDs == ["c1"])
        #expect(draft.notes == "chapter 3")
        // The unchanged name sends no rename intent.
        let intents = try await store.outboxRows().compactMap { row -> String? in
            guard let payload = row.payload?.data(using: .utf8) else { return nil }
            return try? JSONDecoder().decode(PlannerOperationPayload.self, from: payload).intent
        }.filter { $0 != PlannerIntent.create.rawValue }
        #expect(!intents.contains(PlannerIntent.rename.rawValue))
    }

    // MARK: - Helpers

    /// A haptic recorder standing in for the generators (day-planner 17.3
    /// precedent): the injected `playHaptic` seam appends here instead of
    /// firing.
    private final class HapticRecorder {
        var events: [PlannerHaptic] = []
    }

    private func makeContext(categories: [(id: String, name: String)] = []) async -> (
        vm: PlannerViewModel, store: LocalStore, undoBuffer: UndoBufferStore, recorded: HapticRecorder
    ) {
        // swiftlint:disable:next force_try
        let store = try! LocalStore(url: temporaryStoreURL())
        for category in categories {
            _ = try? await store.createCategory(Category(id: category.id, name: category.name, icon: CatalogIcon.tag.rawValue))
        }
        let undoBuffer = UndoBufferStore(store: store)
        let recorded = HapticRecorder()
        let vm = PlannerViewModel(
            store: store,
            undoBuffer: undoBuffer,
            timer: TimerService(store: store)
        ) { recorded.events.append($0) }
        return (vm, store, undoBuffer, recorded)
    }

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "planner-s19"))
    }

    /// Resolves a key through the explicit `en` bundle (the
    /// `notesPlaceholders` precedent): exact-copy assertions that hold in
    /// any test-runner locale.
    private func enString(for key: String) throws -> String {
        let path = try #require(
            Bundle.main.path(forResource: "en", ofType: "lproj"),
            "en.lproj missing in main bundle"
        )
        let bundle = try #require(Bundle(path: path))
        return NSLocalizedString(key, bundle: bundle, comment: "")
    }
}
