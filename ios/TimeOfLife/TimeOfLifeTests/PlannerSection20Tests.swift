import Testing
import Foundation
@testable import TimeOfLife

/// Day-planner §20: the blocked-Start error never appeared on device
/// (owner report 2026-11-27 — reject haptic plays, no message).
/// Root cause: the inline error lived INSIDE the chips/notes gate in
/// `PlannerTaskRow`, so a bare task (no categories, no notes) could never
/// render it even though `rejectDisabledStart` set the state and played the
/// haptic. The instant-clearing and stale-`timerActive` suspects are pinned
/// below as excluded: a reload while the run is active keeps the error, and
/// the stale path is silent (no haptic) — a different symptom.
@MainActor
@Suite("Planner section 20 (blocked-Start error shows for bare tasks)", .serialized)
struct PlannerSection20Tests {
    // MARK: - 20.1 bare-task repro (owner shape)

    @Test("a rejected tap on a bare task keeps the error visible across reloads until idle")
    func bareTaskRejectKeepsErrorVisible() async throws {
        let (vm, store, _, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        // The owner's shape: no categories, no notes.
        #expect(task.categoryIDs.isEmpty)
        #expect(task.notes.isEmpty)
        try await store.saveTimerDraft(activityText: "Read docs", categoryIDs: [], startedAt: Date())
        vm.invalidate()
        await vm.loadIfNeeded()
        // The reject path runs (not the silent stale-`timerActive`
        // `startTask` path): the view branch is `startShouldReject`, and the
        // reject haptic the owner felt only fires here.
        #expect(vm.startShouldReject(task))
        vm.rejectDisabledStart(for: task)
        #expect(vm.blockedStartTaskID == task.id)
        #expect(recorded.events == [.success, .reject])
        // Immediate reloads while the run is active must not clear it
        // (the instant-clearing suspect is excluded).
        vm.invalidate()
        await vm.loadIfNeeded()
        #expect(vm.blockedStartTaskID == task.id)
        // Cleared when the run goes idle.
        try await store.clearTimerDraft()
        vm.invalidate()
        await vm.loadIfNeeded()
        #expect(vm.blockedStartTaskID == nil)
    }

    @Test("the stale-timerActive path stays silent with no haptic (a different symptom)")
    func staleTimerActivePathIsSilent() async throws {
        let (vm, store, _, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        // A run started elsewhere after the last planner load: the VM still
        // reads idle, so the view would take `startTask` — which refuses the
        // replacement at the store boundary with no haptic and no error.
        // (No invalidate: the VM never reloaded, still stale-idle.)
        try await store.saveTimerDraft(activityText: "Read docs", categoryIDs: [], startedAt: Date())
        #expect(!vm.startShouldReject(task))
        #expect(await vm.startTask(task) == false)
        #expect(recorded.events == [.success])
        #expect(vm.blockedStartTaskID == nil)
    }

    @Test("an ordinary Start on a bare task still starts when idle")
    func ordinaryBareStartUnregressed() async throws {
        let (vm, _, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        #expect(await vm.startTask(task))
        #expect(vm.blockedStartTaskID == nil)
    }

    // MARK: - 20.1 render gate (the actual defect)
    //
    // The render gate itself (the error mounting outside the chips/notes
    // gate for a bare task) is proven in the Hold lane, not here: SwiftUI
    // Text identifiers live in the AX tree, invisible to a unit-host
    // hierarchy walk. `PlannerBlockedStartHoldTests` taps Start on a bare
    // seed under an active run and asserts `PlannerBlockedStartError` in
    // the AX tree.

    // MARK: - Helpers

    /// A haptic recorder standing in for the generators (day-planner 17.3
    /// precedent): the injected `playHaptic` seam appends here instead of
    /// firing.
    private final class HapticRecorder {
        var events: [PlannerHaptic] = []
    }

    private func makeContext() async -> (
        vm: PlannerViewModel, store: LocalStore, undoBuffer: UndoBufferStore, recorded: HapticRecorder
    ) {
        // swiftlint:disable:next force_try
        let store = try! LocalStore(url: temporaryStoreURL())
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
            .appendingPathComponent(LocalStore.databaseFileName(userID: "planner-s20"))
    }
}
