import Combine
import Testing
@testable import TimeOfLife

@MainActor
@Suite("App navigation tap requests")
struct AppNavigationStackTapRequestsTests {
    @Test("An initial Track link selects once and a warm link still works")
    func trackLinkDoesNotReplay() {
        let navigation = AppNavigationStack()
        let shell = AppShellViewModel()
        @MainActor
        func subscribe() -> AnyCancellable {
            navigation.$trackRequestID.sink { id in
                if navigation.claimTrackRequest(id) { shell.selectedTab = .track }
            }
        }

        shell.selectedTab = .insights
        let ordinaryLaunch = subscribe()
        #expect(shell.selectedTab == .insights)
        ordinaryLaunch.cancel()

        navigation.requestTrack()
        let coldLink = subscribe()
        #expect(shell.selectedTab == .track)
        coldLink.cancel()

        shell.selectedTab = .history
        let remount = subscribe()
        #expect(shell.selectedTab == .history)
        navigation.requestTrack()
        #expect(shell.selectedTab == .track)
        withExtendedLifetime(remount) {}
    }

    @Test("Stop links handle once and sign-out discards pending requests")
    func stopLinkDoesNotReplay() {
        let navigation = AppNavigationStack()
        var stops = 0
        @MainActor
        func subscribe() -> AnyCancellable {
            navigation.$islandStopRequestID.sink { id in
                if navigation.claimIslandStopRequest(id) { stops += 1 }
            }
        }

        navigation.requestIslandStop()
        let coldLink = subscribe()
        #expect(stops == 1)
        coldLink.cancel()

        let remount = subscribe()
        #expect(stops == 1)
        navigation.requestIslandStop()
        #expect(stops == 2)
        remount.cancel()

        navigation.requestTrack()
        navigation.requestIslandStop()
        let preResetTrack = navigation.trackRequestID
        let preResetStop = navigation.islandStopRequestID
        navigation.resetTapRequests()
        // Reset discards without reusing IDs: counters stay monotonic and
        // the pending requests are marked consumed. A stale pre-reset
        // delivery claimed after the reset must not poison the next link.
        #expect(navigation.trackRequestID == preResetTrack)
        #expect(navigation.islandStopRequestID == preResetStop)
        #expect(!navigation.claimTrackRequest(preResetTrack))
        #expect(!navigation.claimIslandStopRequest(preResetStop))
        // The pre-reset Track request was fresh and unclaimed: a new
        // Track subscriber after the reset must not observe it (only a
        // subscriber proves the discard — the counters above are
        // unchanged by design).
        var trackDeliveries = 0
        let nextTrackSession = navigation.$trackRequestID.sink { id in
            if navigation.claimTrackRequest(id) { trackDeliveries += 1 }
        }
        #expect(trackDeliveries == 0)
        let nextSession = subscribe()
        #expect(stops == 2)
        navigation.requestIslandStop()
        #expect(stops == 3)
        withExtendedLifetime(nextSession) {}
        withExtendedLifetime(nextTrackSession) {}
    }

    @Test("A stale pre-reset delivery claimed post-reset does not block the next link")
    func resetIsMonotonicAcrossStaleDelivery() {
        // Regression for the zeroing replay hole: with counters reset to 0,
        // a stale pre-reset delivery claimed after the reset set the marker
        // to 1, and the next genuine link reused ID 1 — silently dropped.
        let navigation = AppNavigationStack()
        var deliveries = 0
        let live = navigation.$trackRequestID.sink { id in
            if navigation.claimTrackRequest(id) { deliveries += 1 }
        }
        navigation.requestTrack()
        #expect(deliveries == 1)
        navigation.resetTapRequests()
        // Stale redelivery of the pre-reset request, arriving late (a queued
        // onReceive from the dying shell): already consumed, never re-claimed.
        #expect(!navigation.claimTrackRequest(1))
        #expect(deliveries == 1)
        navigation.requestTrack()
        #expect(deliveries == 2)
        withExtendedLifetime(live) {}
    }
}
