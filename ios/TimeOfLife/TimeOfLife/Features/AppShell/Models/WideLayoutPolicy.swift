import Foundation

/// Fit gate for the wide-screen layouts (add-wide-screen-layouts): pure,
/// unit-tested geometry policy. Wide panes are chosen by usable window width
/// and Dynamic Type size — never by device model, idiom, or physical
/// orientation (HIG size-classes guidance).
///
/// Thresholds come from the actual controls: each Track pane needs roughly a
/// 320pt usable column (timer readout + 44pt targets; planner rows +
/// composer), plus inter-pane spacing and screen padding. 700pt fits two
/// readable panes at default text sizes (full iPad landscape/portrait and
/// the opened Duo inner display); accessibility sizes need the widest
/// windows (900pt) or the layout falls back to the existing single column.
enum WideLayoutPolicy {
    /// Minimum usable width for the two-pane Track at default text sizes.
    static let wideTrackMinWidth: CGFloat = 700
    /// Minimum usable width for the two-pane Track at accessibility sizes.
    static let wideTrackMinWidthAccessibility: CGFloat = 900
    /// Minimum usable width for dual Insights (same gate as Track).
    static let dualInsightsMinWidth: CGFloat = wideTrackMinWidth
    /// Minimum usable width for dual Insights at accessibility sizes.
    static let dualInsightsMinWidthAccessibility: CGFloat = wideTrackMinWidthAccessibility
    /// Readable single-column cap for History/Profile on wide windows.
    static let readableColumnMaxWidth: CGFloat = 600

    /// Whether Track shows Today beside the timer. Keyboard presentation
    /// does not change the answer: both panes scroll, so the existing
    /// keyboard contracts hold; only width and text size gate the fit.
    static func shouldShowWideTrack(width: CGFloat, isAccessibilitySize: Bool) -> Bool {
        width >= (isAccessibilitySize ? wideTrackMinWidthAccessibility : wideTrackMinWidth)
    }

    /// Whether Insights shows both lenses together under one period/total.
    static func shouldShowDualInsights(width: CGFloat, isAccessibilitySize: Bool) -> Bool {
        width >= (isAccessibilitySize ? dualInsightsMinWidthAccessibility : dualInsightsMinWidth)
    }
}
