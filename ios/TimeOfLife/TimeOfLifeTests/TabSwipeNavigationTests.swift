import Testing
import Foundation
import Combine
@testable import TimeOfLife

@MainActor
@Suite("TabSwipeNavigation")
struct TabSwipeNavigationTests {

    typealias Tab = AppShellViewModel.Tab

    // MARK: - Adjacent selection (all four transitions, both boundaries)

    @Test("left swipe advances track → history → insights")
    func leftSwipeAdvances() {
        #expect(Tab.track.neighbor(toward: .forward) == .history)
        #expect(Tab.history.neighbor(toward: .forward) == .insights)
    }

    @Test("right swipe retreats insights → history → track")
    func rightSwipeRetreats() {
        #expect(Tab.insights.neighbor(toward: .backward) == .history)
        #expect(Tab.history.neighbor(toward: .backward) == .track)
    }

    @Test("outward swipes at the ends have no neighbor")
    func boundariesHaveNoNeighbor() {
        #expect(Tab.track.neighbor(toward: .backward) == nil)
        #expect(Tab.insights.neighbor(toward: .forward) == nil)
    }

    // MARK: - Tracker thresholds (pinned at and just below the limits)

    @Test("a long left swipe from Track ends on History, not Insights")
    func longSwipeMovesOnce() {
        var tracker = TabSwipeTracker()
        tracker.update(translation: CGSize(width: -12, height: 0))
        #expect(tracker.destination(from: .track, translation: CGSize(width: -200, height: 0)) == .history)
    }

    @Test("completion requires 60pt: 59pt stays, 60pt switches")
    func completionDistancePinned() {
        var short = TabSwipeTracker()
        short.update(translation: CGSize(width: -30, height: 0))
        #expect(short.destination(from: .track, translation: CGSize(width: -59, height: 0)) == nil)

        var exact = TabSwipeTracker()
        exact.update(translation: CGSize(width: -12, height: 0))
        #expect(exact.destination(from: .track, translation: CGSize(width: -60, height: 0)) == .history)
    }

    @Test("release dominance: |dx| >= 2|dy| passes at equality, fails beyond")
    func releaseDominancePinned() {
        var pass = TabSwipeTracker()
        pass.update(translation: CGSize(width: -12, height: 0))
        #expect(pass.destination(from: .history, translation: CGSize(width: -60, height: 30)) == .insights)

        var fail = TabSwipeTracker()
        fail.update(translation: CGSize(width: -12, height: 0))
        #expect(fail.destination(from: .history, translation: CGSize(width: -60, height: 31)) == nil)
    }

    @Test("a diagonal first motion rejects the whole drag")
    func diagonalFirstRejected() {
        var tracker = TabSwipeTracker()
        tracker.update(translation: CGSize(width: -12, height: 12))
        #expect(tracker.destination(from: .track, translation: CGSize(width: -80, height: 0)) == nil)
    }

    @Test("a vertical first motion rejects the whole drag")
    func verticalFirstRejected() {
        var tracker = TabSwipeTracker()
        tracker.update(translation: CGSize(width: 0, height: -20))
        #expect(tracker.destination(from: .track, translation: CGSize(width: -80, height: -60)) == nil)
    }

    @Test("reversing back across the origin rejects a forward candidate")
    func reversedDragRejected() {
        var tracker = TabSwipeTracker()
        tracker.update(translation: CGSize(width: -12, height: 0))
        #expect(tracker.destination(from: .track, translation: CGSize(width: 70, height: 0)) == nil)
    }

    @Test("a cancelled drag never switches")
    func cancelledDragNeverSwitches() {
        var tracker = TabSwipeTracker()
        tracker.update(translation: CGSize(width: -12, height: 0))
        tracker.reset()
        #expect(tracker.destination(from: .track, translation: CGSize(width: -80, height: 0)) == nil)
    }

    @Test("a short flick that returns near the origin stays put")
    func flickReturningStaysPut() {
        var tracker = TabSwipeTracker()
        tracker.update(translation: CGSize(width: -40, height: 2))
        #expect(tracker.destination(from: .insights, translation: CGSize(width: 10, height: 0)) == nil)
    }

    // MARK: - Edge exclusion

    @Test("starts inside the outer 24pt window margins are ineligible")
    func edgeExclusionPinned() {
        #expect(TabSwipeTracker.isEligibleStart(windowX: 23, windowWidth: 400) == false)
        #expect(TabSwipeTracker.isEligibleStart(windowX: 24, windowWidth: 400) == true)
        #expect(TabSwipeTracker.isEligibleStart(windowX: 376, windowWidth: 400) == true)
        #expect(TabSwipeTracker.isEligibleStart(windowX: 377, windowWidth: 400) == false)
    }

    // MARK: - Routing through the shell view model

    @Test("an accepted swipe publishes selectedTab exactly once and preserves paths")
    func acceptedSwipePublishesOnce() {
        let vm = AppShellViewModel()
        let entry = TimeEntry(id: "swipe-e1", activityText: "Gym", startedAt: Date())
        vm.historyPath.append(.entry(entry))
        var values: [Tab] = []
        let cancellable = vm.$selectedTab.sink { values.append($0) }
        defer { cancellable.cancel() }
        #expect(values == [.track])

        #expect(vm.selectAdjacentTab(from: .track, toward: .forward) == true)
        #expect(vm.selectedTab == .history)
        #expect(values == [.track, .history])
        // The pushed History page state survives the switch.
        #expect(vm.historyPath == [.entry(entry)])
        #expect(vm.trackPath.isEmpty)
    }

    @Test("a rejected swipe publishes nothing")
    func rejectedSwipePublishesNothing() {
        let vm = AppShellViewModel()
        var values: [Tab] = []
        let cancellable = vm.$selectedTab.sink { values.append($0) }
        defer { cancellable.cancel() }

        // Boundary: no neighbor, no assignment (a same-value publish would
        // retrigger the shell's Track reload subscriber).
        #expect(vm.selectAdjacentTab(from: .track, toward: .backward) == false)
        #expect(values == [.track])
    }

    @Test("a stale swipe from an unselected tab cannot switch")
    func staleSourceCannotSwitch() {
        let vm = AppShellViewModel()
        vm.selectedTab = .insights
        #expect(vm.selectAdjacentTab(from: .track, toward: .forward) == false)
        #expect(vm.selectedTab == .insights)
    }

    @Test("a swipe while the source tab is pushed cannot switch")
    func pushedSourceCannotSwitch() {
        let vm = AppShellViewModel()
        vm.selectedTab = .history
        vm.historyPath.append(.entry(TimeEntry(id: "swipe-e2", activityText: "Run", startedAt: Date())))
        #expect(vm.selectAdjacentTab(from: .history, toward: .backward) == false)
        #expect(vm.selectedTab == .history)
    }

    @Test("a swipe while Profile is presented cannot switch")
    func presentedProfileCannotSwitch() {
        let vm = AppShellViewModel()
        vm.openProfile()
        #expect(vm.selectAdjacentTab(from: .track, toward: .forward) == false)
        #expect(vm.selectedTab == .track)
    }
}
