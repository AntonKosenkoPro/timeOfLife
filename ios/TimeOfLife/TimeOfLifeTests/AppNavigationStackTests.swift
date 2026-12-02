import Testing
import Foundation
@testable import TimeOfLife

/// Tap-request counters (fix-terminated-stop-saved-face Spike D + AI-review
/// round 1): the shell observes both counters with `filter { $0 > 0 }`, which
/// replays the CURRENT value on every shell (re)subscription while this stack
/// outlives the shell at app scope — so sign-out must clear them, or the next
/// shell mount re-fires the last tap and can stop a run the user never
/// stopped. A fresh process starts at zero, so cold opens are unaffected.
///
/// Consume-on-deliver (cold-start yank fix): within a session the shell
/// consumes each request synchronously after handling it, so a later
/// re-subscription (shell remount racing the `/me` verify emission,
/// first-sync/preload churn, duplicate link delivery) replays 0 and stays
/// silent instead of yanking the user back to Track. Each new bump still
/// delivers exactly once.
///
/// Untested seam (mirroring the `SignInLifecycleTests` note on `beginSignIn`'s
/// guards): these tests pin the counter API only — the actual wiring
/// (`container.navigation.resetTapRequests()` inside `RootView.beginSignOut`,
/// `consume*Request()` inside the shell's receive closures) is view-layer
/// teardown/delivery this repo leaves un-unit-tested. Deleting the
/// `RootView` call leaves this suite green; the sign-out path is covered by
/// device/manual smoke instead.
@MainActor
@Suite("AppNavigationStackTapRequests")
struct AppNavigationStackTapRequestsTests {

    @Test("counters start at zero and bump monotonically")
    func countersBumpMonotonically() {
        let navigation = AppNavigationStack()
        #expect(navigation.trackRequestID == 0)
        #expect(navigation.islandStopRequestID == 0)

        navigation.requestTrack()
        navigation.requestTrack()
        navigation.requestIslandStop()

        #expect(navigation.trackRequestID == 2)
        #expect(navigation.islandStopRequestID == 1)
    }

    @Test("resetTapRequests clears both counters")
    func resetClearsBothCounters() {
        let navigation = AppNavigationStack()
        navigation.requestTrack()
        navigation.requestIslandStop()

        navigation.resetTapRequests()

        #expect(navigation.trackRequestID == 0)
        #expect(navigation.islandStopRequestID == 0)
    }

    // MARK: - Consume-on-deliver (cold-start yank fix)

    @Test("consumeTrackRequest clears only the track counter")
    func consumeTrackClearsOnlyTrack() {
        let navigation = AppNavigationStack()
        navigation.requestTrack()
        navigation.requestIslandStop()

        navigation.consumeTrackRequest()

        #expect(navigation.trackRequestID == 0)
        #expect(navigation.islandStopRequestID == 1)
    }

    @Test("consumeIslandStopRequest clears only the island-stop counter")
    func consumeIslandStopClearsOnlyIslandStop() {
        let navigation = AppNavigationStack()
        navigation.requestTrack()
        navigation.requestIslandStop()

        navigation.consumeIslandStopRequest()

        #expect(navigation.trackRequestID == 1)
        #expect(navigation.islandStopRequestID == 0)
    }

    @Test("consuming is idempotent on the resting zero")
    func consumeIsIdempotentAtRest() {
        let navigation = AppNavigationStack()

        navigation.consumeTrackRequest()
        navigation.consumeIslandStopRequest()

        #expect(navigation.trackRequestID == 0)
        #expect(navigation.islandStopRequestID == 0)
    }

    @Test("re-subscription replay after consume stays silent, next bump delivers")
    func replayAfterConsumeIsSilentUntilNextBump() {
        let navigation = AppNavigationStack()
        // Genuine tap: bump delivers (> 0 passes the shell's filter).
        navigation.requestTrack()
        #expect(navigation.trackRequestID > 0)

        // Shell handles it and consumes synchronously: a later
        // re-subscription replays the resting 0, which the filter drops.
        navigation.consumeTrackRequest()
        #expect(navigation.trackRequestID == 0)

        // The next genuine tap bumps above 0 and delivers exactly once.
        navigation.requestTrack()
        #expect(navigation.trackRequestID == 1)
    }

    @Test("rapid taps coalesce into one pending delivery, consumed once")
    func rapidTapsCoalesceAndConsumeOnce() {
        let navigation = AppNavigationStack()
        navigation.requestTrack()
        navigation.requestTrack()
        #expect(navigation.trackRequestID == 2)

        // The shell's single replay of the current value handles the
        // coalesced delivery; one consume clears both bumps.
        navigation.consumeTrackRequest()
        #expect(navigation.trackRequestID == 0)
    }

    @Test("island-stop consume/re-deliver contract mirrors track")
    func islandStopReplayAfterConsumeIsSilentUntilNextBump() {
        let navigation = AppNavigationStack()
        navigation.requestIslandStop()
        #expect(navigation.islandStopRequestID > 0)

        navigation.consumeIslandStopRequest()
        #expect(navigation.islandStopRequestID == 0)

        navigation.requestIslandStop()
        #expect(navigation.islandStopRequestID == 1)
    }
}
