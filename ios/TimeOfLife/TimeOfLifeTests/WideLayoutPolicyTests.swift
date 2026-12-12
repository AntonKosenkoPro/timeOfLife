import Testing
@testable import TimeOfLife

/// Red check for add-wide-screen-layouts 1.2: the wide Track workflow does
/// not exist on the current tree — Timer and Today cannot be used side by
/// side. The fit policy below is the deterministic gate for the two-pane
/// layout; state transitions across collapse/expand are covered by manual QA
/// (2.3/4.1) since SwiftUI NavigationStack path effects are not
/// deterministically unit-testable on this host.
@Suite("Wide layout fit policy (add-wide-screen-layouts 1.2)")
struct WideLayoutPolicyTests {
    @Test("iPad landscape width shows two panes at default text size")
    func wideIPadLandscapeShowsTwoPanes() {
        #expect(WideLayoutPolicy.shouldShowWideTrack(width: 1024, isAccessibilitySize: false) == true)
    }

    @Test("compact phone width stays single-column")
    func compactPhoneStaysSingleColumn() {
        #expect(WideLayoutPolicy.shouldShowWideTrack(width: 390, isAccessibilitySize: false) == false)
    }

    @Test("accessibility sizes fall back except on the widest windows")
    func accessibilityFallsBackBelowWidest() {
        #expect(WideLayoutPolicy.shouldShowWideTrack(width: 834, isAccessibilitySize: true) == false)
        #expect(WideLayoutPolicy.shouldShowWideTrack(width: 1024, isAccessibilitySize: true) == true)
    }

    @Test("dual Insights follows the same fit gate")
    func dualInsightsFollowsFitGate() {
        #expect(WideLayoutPolicy.shouldShowDualInsights(width: 1024, isAccessibilitySize: false) == true)
        #expect(WideLayoutPolicy.shouldShowDualInsights(width: 390, isAccessibilitySize: false) == false)
    }

    @Test("fit gates use the documented thresholds")
    func fitGatesUseDocumentedThresholds() {
        #expect(WideLayoutPolicy.shouldShowWideTrack(width: 700, isAccessibilitySize: false) == true)
        #expect(WideLayoutPolicy.shouldShowWideTrack(width: 699, isAccessibilitySize: false) == false)
        #expect(WideLayoutPolicy.shouldShowDualInsights(width: 700, isAccessibilitySize: false) == true)
        #expect(WideLayoutPolicy.shouldShowDualInsights(width: 699, isAccessibilitySize: false) == false)
    }

    @Test("accessibility gates use the widest threshold")
    func accessibilityGatesUseWidestThreshold() {
        #expect(WideLayoutPolicy.shouldShowWideTrack(width: 900, isAccessibilitySize: true) == true)
        #expect(WideLayoutPolicy.shouldShowWideTrack(width: 899, isAccessibilitySize: true) == false)
        #expect(WideLayoutPolicy.shouldShowDualInsights(width: 900, isAccessibilitySize: true) == true)
        #expect(WideLayoutPolicy.shouldShowDualInsights(width: 899, isAccessibilitySize: true) == false)
    }
}
