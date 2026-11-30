import Testing
import Foundation
import SwiftUI
@testable import TimeOfLife

/// Day-planner §27: composer-cluster polish — one shared breathing token
/// for the three vertical gaps, and latest-wins scroll targets so a stale
/// request can never undo a newer insertion reveal. Rendered geometry
/// (even gaps, neutral disc, Mail clear, sub-second reveal, no-match +
/// clear focus) is verified by the `PlannerClusterPolishTests` Hold
/// probes on a real keyboard path — SwiftUI layout is not unit-testable.
@MainActor
@Suite("Planner section 27 (composer cluster polish)")
struct PlannerSection27Tests {
    @Test("one breathing token sets every vertical gap in the cluster")
    func sharedVerticalGap() {
        #expect(PlannerComposerMetrics.verticalGap == Theme.spacingSmall)
    }

    @Test("the entry cluster keeps its iMessage metrics")
    func clusterMetrics() {
        #expect(PlannerComposerMetrics.outerInset == Theme.spacingMedium)
        #expect(PlannerComposerMetrics.interItemSpacing == Theme.spacingSmall)
    }

    @Test("an invalid submit sets no scroll target")
    func invalidSubmitSetsNoScrollTarget() async throws {
        let (vm, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "   "
        await vm.submit()
        #expect(vm.scrollToTaskID == nil, "nothing valid was inserted — no reveal to run")
    }

    @Test("consecutive submits advance the scroll target to the newest row")
    func consecutiveSubmitsAdvanceScrollTarget() async throws {
        let (vm, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "First"
        await vm.submit()
        let first = try #require(vm.scrollToTaskID)
        vm.draft = "Second"
        await vm.submit()
        let second = try #require(vm.scrollToTaskID)
        #expect(second != first, "each submit mints a fresh id — the view only ever scrolls forward")
        #expect(second == vm.snapshot.tasks.last?.id)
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
            .appendingPathComponent(LocalStore.databaseFileName(userID: "planner-s27"))
    }
}
