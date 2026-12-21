import SwiftUI
import UIKit

/// Swipe direction relative to tab order (add-tab-swipe-navigation):
/// forward is a left swipe (next tab), backward a right swipe (previous).
enum TabSwipeDirection: Equatable {
    case forward
    case backward
}

/// Pure drag-intent decision for tab swipes, separated from touch delivery
/// (PlannerComposerField precedent): the recognizer feeds translations in,
/// the tracker decides. A candidate direction is established at the first
/// meaningful motion (12pt) only when horizontal travel dominates at least
/// 2:1; a vertical or ambiguous first motion rejects the whole drag. A
/// release switches only with at least 60pt of net travel in the candidate
/// direction at the same dominance, so short flicks and drags that return
/// toward the origin stay put. Thresholds are pinned by unit tests and may
/// be tuned after device verification.
struct TabSwipeTracker: Equatable {
    static let edgeExclusion: CGFloat = 24
    static let initialDistance: CGFloat = 12
    static let completionDistance: CGFloat = 60
    static let dominanceRatio: CGFloat = 2

    private(set) var direction: TabSwipeDirection?
    private(set) var isRejected = false

    /// Starts this close to either window edge belong to system gestures
    /// (notably interactive pop), never to tab swipes.
    static func isEligibleStart(windowX: CGFloat, windowWidth: CGFloat) -> Bool {
        windowX >= edgeExclusion && windowX <= windowWidth - edgeExclusion
    }

    mutating func update(translation: CGSize) {
        guard direction == nil, !isRejected else { return }
        let dx = translation.width
        let dy = translation.height
        guard max(abs(dx), abs(dy)) >= Self.initialDistance else { return }
        if abs(dx) >= Self.initialDistance, abs(dx) >= Self.dominanceRatio * abs(dy) {
            direction = dx < 0 ? .forward : .backward
        } else {
            isRejected = true
        }
    }

    /// The destination a release at `translation` commits, or nil. Pure:
    /// reads the established direction, never mutates, so a cancelled or
    /// rejected drag and a boundary outward swipe all stay put.
    func destination(
        from tab: AppShellViewModel.Tab,
        translation: CGSize
    ) -> AppShellViewModel.Tab? {
        guard let direction, !isRejected else { return nil }
        let dx = translation.width
        let dy = translation.height
        switch direction {
        case .forward:
            guard dx <= -Self.completionDistance else { return nil }
        case .backward:
            guard dx >= Self.completionDistance else { return nil }
        }
        guard abs(dx) >= Self.dominanceRatio * abs(dy) else { return nil }
        return tab.neighbor(toward: direction)
    }

    /// Sticks for the rest of this drag: loss of eligibility mid-drag, a
    /// claimed Live Activity request, or a selection change. Cleared by
    /// `reset()` at the terminal state.
    mutating func invalidate() {
        direction = nil
        isRejected = true
    }

    mutating func reset() {
        direction = nil
        isRejected = false
    }
}

/// Live wiring for one tab root's swipe shortcut. Closures read the shell
/// view model at call time, so eligibility is rechecked at touch-down and
/// again at release; the commit routes through
/// `AppShellViewModel.selectAdjacentTab`, which rechecks once more.
struct TabSwipeConfiguration {
    let sourceTab: AppShellViewModel.Tab
    /// Whether this root may currently accept a swipe (source selected, its
    /// own stack at root, no sheet/alert/search hiding the tab bar).
    let isEligible: @MainActor () -> Bool
    /// Monotonic Live Activity link mark (track + stop request counters):
    /// a request claimed mid-drag invalidates the candidate even when it
    /// reselects the already-selected tab.
    let linkRequestMark: @MainActor () -> Int
    let onSelect: @MainActor (TabSwipeDirection) -> Void
}

extension View {
    /// Attaches the adjacent-tab swipe shortcut when configured (nil hosts
    /// and previews keep the plain root). See TabSwipeNavigationModifier.
    @ViewBuilder
    func tabSwipeNavigation(_ configuration: TabSwipeConfiguration?) -> some View {
        if let configuration {
            modifier(TabSwipeNavigationModifier(configuration: configuration))
        } else {
            self
        }
    }
}

/// Root-scoped horizontal pan that selects an adjacent tab on release.
/// Attached per root (never to the whole TabView), so pushed destinations,
/// sheets and the planner pane structurally cannot trigger it. The pan
/// observes alongside native scrolling (`cancelsTouchesInView` off,
/// simultaneous recognition) and only filters touches: starts on controls,
/// in horizontally scrolling content, or inside the window edge exclusion
/// never become candidates. VoiceOver and Switch Control suspend it
/// entirely — the native tab bar remains their path.
struct TabSwipeNavigationModifier: ViewModifier {
    let configuration: TabSwipeConfiguration

    func body(content: Content) -> some View {
        content.gesture(TabSwipeGesture(configuration: configuration))
    }
}

/// The UIKit-backed pan (iOS 18 `UIGestureRecognizerRepresentable`): the
/// coordinator owns the tracker and the delegate filters, mirroring
/// `PlannerComposerField`'s dismiss pan. `handleUIGestureRecognizerAction`
/// receives began/changed/ended/cancelled; selection is committed only on
/// a normal `.ended` release, never provisionally mid-drag.
struct TabSwipeGesture: UIGestureRecognizerRepresentable {
    typealias UIGestureRecognizerType = UIPanGestureRecognizer
    typealias Coordinator = TabSwipeCoordinator

    let configuration: TabSwipeConfiguration

    func makeCoordinator(
        converter: UIGestureRecognizerRepresentableCoordinateSpaceConverter
    ) -> TabSwipeCoordinator {
        TabSwipeCoordinator(configuration: configuration)
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.maximumNumberOfTouches = 1
        pan.minimumNumberOfTouches = 1
        pan.cancelsTouchesInView = false
        pan.delegate = context.coordinator
        return pan
    }

    func updateUIGestureRecognizer(_ gestureRecognizer: UIPanGestureRecognizer, context: Context) {
        context.coordinator.configuration = configuration
        // Eligibility is enforced live in shouldReceive/handle, never by
        // toggling isEnabled: a recognizer disabled while ineligible was
        // observed to stay latched off after eligibility returned (search
        // focus cycle on device-sim), switching only after a tab round
        // trip recreated it. Between sequences, drop any stale candidate.
        if gestureRecognizer.state == .possible {
            context.coordinator.resetCandidate()
        }
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        context.coordinator.handle(recognizer)
    }

    final class TabSwipeCoordinator: NSObject, UIGestureRecognizerDelegate {
        var configuration: TabSwipeConfiguration
        private var tracker = TabSwipeTracker()
        private var linkMarkAtStart: Int?

        init(configuration: TabSwipeConfiguration) {
            self.configuration = configuration
        }

        /// Live gates beyond the shell's own state: assistive navigation
        /// owns single-finger swipes, and any text input holding focus
        /// (search field, composer) keeps its caret gestures — including
        /// with a hardware keyboard and no software keyboard to observe.
        func isEligibleNow() -> Bool {
            guard !UIAccessibility.isVoiceOverRunning,
                  !UIAccessibility.isSwitchControlRunning
            else { return false }
            guard !Self.hasFocusedTextInput() else { return false }
            return configuration.isEligible()
        }

        func invalidateCandidate() {
            tracker.invalidate()
        }

        func resetCandidate() {
            tracker.reset()
            linkMarkAtStart = nil
        }

        func handle(_ pan: UIPanGestureRecognizer) {
            let point = pan.translation(in: pan.view)
            let translation = CGSize(width: point.x, height: point.y)
            switch pan.state {
            case .began:
                tracker.reset()
                linkMarkAtStart = configuration.linkRequestMark()
                guard isEligibleNow() else {
                    tracker.invalidate()
                    return
                }
                tracker.update(translation: translation)
            case .changed:
                guard isEligibleNow(), linkMarkUnchanged() else {
                    tracker.invalidate()
                    return
                }
                tracker.update(translation: translation)
            case .ended:
                defer { tracker.reset() }
                guard isEligibleNow(), linkMarkUnchanged(),
                      let direction = tracker.direction,
                      tracker.destination(
                        from: configuration.sourceTab,
                        translation: translation
                      ) != nil
                else { return }
                configuration.onSelect(direction)
            case .cancelled, .failed:
                tracker.reset()
            default:
                break
            }
        }

        private func linkMarkUnchanged() -> Bool {
            guard let linkMarkAtStart else { return true }
            return configuration.linkRequestMark() == linkMarkAtStart
        }

        /// Whether any window hosts a first-responder text input. Public
        /// responder state of the app's own windows — the same ground truth
        /// `PlannerComposerField` reads via its delegate.
        private static func hasFocusedTextInput() -> Bool {
            let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            return scenes.flatMap(\.windows).contains { containsTextFirstResponder($0) }
        }

        private static func containsTextFirstResponder(_ view: UIView) -> Bool {
            if view.isFirstResponder, view is UITextInput { return true }
            return view.subviews.contains { containsTextFirstResponder($0) }
        }

        // MARK: - UIGestureRecognizerDelegate

        /// Touch-down filter: window edges stay with system gestures;
        /// controls (buttons, pickers, text fields) and horizontally
        /// scrollable content keep their drags. History rows pass — they
        /// have tap and long-press actions but no horizontal action.
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldReceive touch: UITouch
        ) -> Bool {
            guard isEligibleNow(), let hostView = gestureRecognizer.view else { return false }
            // Edge exclusion measured in the gesture view's own coordinates,
            // so the touch location and the width share one space on every
            // display (including foldable panels with differing metrics).
            let viewX = touch.location(in: hostView).x
            guard TabSwipeTracker.isEligibleStart(
                windowX: viewX,
                windowWidth: hostView.bounds.width
            ) else { return false }
            var view: UIView? = touch.view
            while let current = view {
                if current is UIControl { return false }
                if let scrollView = current as? UIScrollView,
                   scrollView.contentSize.width > scrollView.bounds.width + 0.5 {
                    return false
                }
                view = current.superview
            }
            return true
        }

        /// Coexists with vertical scrolling and taps, but yields to a
        /// long-press (History's row context menu): the pan waits for the
        /// press to fail on movement instead of firing over the menu.
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            !(otherGestureRecognizer is UILongPressGestureRecognizer)
        }
    }
}
