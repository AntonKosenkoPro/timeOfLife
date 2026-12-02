import Testing
import Foundation
@testable import TimeOfLife

/// Issue #269.2: the blocked-Start inline error and the running-delete
/// error auto-clear ~5s after the tap with animation. Pins the VM timer
/// grammar (latest tap re-arms, early clears cancel); the animation itself
/// is the `withAnimation` clear + `.opacity` transition, not unit-testable.
@MainActor
@Suite("Planner blocked-error auto-dismiss (issue #269.2)", .serialized)
struct PlannerBlockedErrorAutoDismissTests {
    @Test("a blocked Start auto-clears after the delay")
    func blockedStartAutoClears() async throws {
        let (vm, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        vm.autoDismissDelayNanoseconds = 50_000_000
        vm.rejectDisabledStart(for: task)
        #expect(vm.blockedStartTaskID == task.id)
        try? await Task.sleep(nanoseconds: 300_000_000)
        #expect(vm.blockedStartTaskID == nil)
    }

    @Test("a new reject re-arms the blocked-Start timer (latest wins)")
    func blockedStartRearmsOnNewReject() async throws {
        let (vm, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        vm.draft = "B"
        await vm.submit()
        let tasks = vm.snapshot.tasks
        let first = try #require(tasks.first)
        let second = try #require(tasks.last)
        vm.autoDismissDelayNanoseconds = 150_000_000
        vm.rejectDisabledStart(for: first)
        try? await Task.sleep(nanoseconds: 100_000_000)
        // The first timer has not fired yet; a new reject takes over.
        vm.rejectDisabledStart(for: second)
        #expect(vm.blockedStartTaskID == second.id)
        // Past the first timer's original deadline: the cancelled firing
        // must not cut the second error short.
        try? await Task.sleep(nanoseconds: 100_000_000)
        #expect(vm.blockedStartTaskID == second.id)
        // Past the second timer's deadline: cleared.
        try? await Task.sleep(nanoseconds: 200_000_000)
        #expect(vm.blockedStartTaskID == nil)
    }

    @Test("a successful Start cancels the pending auto-dismiss")
    func successfulStartCancelsAutoDismiss() async throws {
        let (vm, store, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        try await store.saveTimerDraft(activityText: "Read docs", categoryIDs: [], startedAt: Date())
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.autoDismissDelayNanoseconds = 50_000_000
        vm.rejectDisabledStart(for: task)
        #expect(vm.blockedStartTaskID == task.id)
        try await store.clearTimerDraft()
        vm.invalidate()
        await vm.loadIfNeeded()
        // The idle reload already cleared the error and cancelled the
        // timer; a Start now succeeds and nothing re-fires afterwards.
        #expect(await vm.startTask(try #require(vm.snapshot.tasks.first)))
        try? await Task.sleep(nanoseconds: 300_000_000)
        #expect(vm.blockedStartTaskID == nil)
    }

    @Test("a running-delete error auto-clears after the delay")
    func deleteBlockedAutoClears() async throws {
        let (vm, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        #expect(await vm.startTask(task))
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.autoDismissDelayNanoseconds = 50_000_000
        vm.beginEdit(try #require(vm.snapshot.tasks.first))
        #expect(await vm.attemptDeleteEditingTask() == false)
        #expect(vm.deleteBlockedMessage != nil)
        try? await Task.sleep(nanoseconds: 300_000_000)
        #expect(vm.deleteBlockedMessage == nil)
    }

    @Test("a successful save cancels the pending delete auto-dismiss")
    func saveCancelsDeleteAutoDismiss() async throws {
        let (vm, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        #expect(await vm.startTask(task))
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.autoDismissDelayNanoseconds = 50_000_000
        vm.beginEdit(try #require(vm.snapshot.tasks.first))
        #expect(await vm.attemptDeleteEditingTask() == false)
        #expect(vm.deleteBlockedMessage != nil)
        vm.sheetNotes = "chapter 3"
        #expect(await vm.saveSheet())
        #expect(vm.deleteBlockedMessage == nil)
        // Past the original deadline: no stale firing re-shows anything.
        try? await Task.sleep(nanoseconds: 300_000_000)
        #expect(vm.deleteBlockedMessage == nil)
    }

    // MARK: - Helpers

    private func makeContext() async -> (vm: PlannerViewModel, store: LocalStore, undoBuffer: UndoBufferStore) {
        // swiftlint:disable:next force_try
        let store = try! LocalStore(url: temporaryStoreURL())
        let undoBuffer = UndoBufferStore(store: store)
        let vm = PlannerViewModel(
            store: store,
            undoBuffer: undoBuffer,
            timer: TimerService(store: store)
        ) { _ in }
        return (vm, store, undoBuffer)
    }

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "planner-autodismiss"))
    }
}
