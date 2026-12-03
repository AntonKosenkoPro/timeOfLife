import SwiftUI

/// Navigation path ownership.
///
/// `AppNavigationStack` is the `ObservableObject` that owns the path so
/// `EmailEntryView` can push routes into it.
@MainActor
final class AppNavigationStack: ObservableObject {
    @Published var path: [AppRoute] = []
    /// Monotonic counter bumped on every `lifio://track` deep link (Live
    /// Activity tap). `AppShellView` observes it and selects the Track tab.
    /// A counter (not a Bool) so rapid taps never coalesce.
    @Published private(set) var trackRequestID = 0
    /// Monotonic counter bumped on every Island-Stop link
    /// (`lifio://track?stop=1` — fix-terminated-stop-saved-face Spike D).
    /// `AppShellView` observes it, selects Track, reloads, and stops the
    /// timer through the exact in-app path. Counter (not Bool) so rapid
    /// taps never coalesce; a tap with no running draft is a graceful
    /// no-op at the stop call.
    @Published private(set) var islandStopRequestID = 0
    // Acknowledge the delivered ID separately: @Published emits before
    // storing it, so resetting the counter from a subscriber can be lost.
    private var consumedTrackRequestID = 0
    private var consumedIslandStopRequestID = 0

    init(path: [AppRoute] = []) {
        self.path = path
    }

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func requestTrack() {
        trackRequestID += 1
    }

    func requestIslandStop() {
        islandStopRequestID += 1
    }

    func claimTrackRequest(_ id: Int) -> Bool {
        guard id > consumedTrackRequestID else { return false }
        consumedTrackRequestID = id
        return true
    }

    func claimIslandStopRequest(_ id: Int) -> Bool {
        guard id > consumedIslandStopRequestID else { return false }
        consumedIslandStopRequestID = id
        return true
    }

    /// Discards pending links on sign-out so the next account cannot handle them.
    /// Monotonic: counters are never zeroed — the consumed markers advance to
    /// the current values instead. Zeroing would reuse IDs, so a stale
    /// pre-reset delivery claimed post-reset would poison the marker and the
    /// next genuine link (reusing the same ID) would be silently dropped.
    func resetTapRequests() {
        consumedTrackRequestID = trackRequestID
        consumedIslandStopRequestID = islandStopRequestID
    }
}

/// SwiftUI container view that renders content inside a `NavigationStack`
/// bound to `AppNavigationStack.path`.
struct AppStack<Root: View, Destination: View>: View {
    @ObservedObject var stack: AppNavigationStack
    let destination: (AppRoute) -> Destination
    @ViewBuilder var root: () -> Root

    init(
        stack: AppNavigationStack,
        @ViewBuilder destination: @escaping (AppRoute) -> Destination,
        @ViewBuilder root: @escaping () -> Root
    ) {
        self.stack = stack
        self.destination = destination
        self.root = root
    }

    var body: some View {
        NavigationStack(path: $stack.path) {
            root()
                .navigationDestination(for: AppRoute.self) { route in
                    destination(route)
                }
        }
    }
}
