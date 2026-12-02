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
        navigation.resetTapRequests()
        #expect(navigation.trackRequestID == 0)
        #expect(navigation.islandStopRequestID == 0)
        #expect(!navigation.claimTrackRequest(navigation.trackRequestID))
        // The pre-reset Track request was fresh and unclaimed: a new
        // Track subscriber after the reset must not observe it (the
        // counter read above is 0 either way, so only a subscriber
        // proves the discard).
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
}
