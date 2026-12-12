import XCTest

/// Wide-screen layout probe (add-wide-screen-layouts, issue #293): drives
/// the real signed-in shell on iPad through Profile push/pop in portrait
/// and landscape, capturing screenshots for visual review plus two
/// deterministic layout assertions driven by the measured window width
/// (same 700pt fit as WideLayoutPolicy — full-width 13" portrait IS wide,
/// so compact is only expected in a <700pt window, never assumed from
/// portrait orientation), while landscape shows both
/// the timer and the Today pane header at once.
///
/// Runs in the TimeOfLife-HoldHarness scheme (opt-in, never CI): needs an
/// owned live sim. English-simulator labels (Hold scheme runs en).
final class WideLayoutProbeTests: XCTestCase {
    override func tearDown() {
        XCUIDevice.shared.orientation = .portrait
        super.tearDown()
    }

    func testProfileRoundTripAndWidePanes() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "signedIn")

        // The expected Track mode follows the same width fit as the app
        // (WideLayoutPolicy: 700pt at standard text size — the probe sim
        // runs standard size). A full-width 13" portrait window (1032pt)
        // IS wide, so portrait here means two panes, not single-column;
        // asserting compact unconditionally fails on correct behavior.
        // Compact is only expected in a <700pt window (narrow split tile).
        // Settle first: launch() only guarantees process launch — the first
        // window can still be absent, and a zero frame would misread a wide
        // iPad as compact (then wait 30s for a control that correctly never
        // appears). Poll for a non-zero window (bounded), then measure.
        let settleDeadline = Date().addingTimeInterval(HoldHarnessFlow.elementTimeout)
        var launchWidth: CGFloat = 0
        while Date() < settleDeadline {
            let w = app.windows.firstMatch.frame.width
            if w > 0 {
                launchWidth = w
                break
            }
            Thread.sleep(forTimeInterval: HoldHarnessFlow.shellPollStep)
        }
        let launchWide = launchWidth >= 700
        if launchWide {
            try assertWideTrack(in: app)
        } else {
            // Portrait single-column: toolbar progress visible, no pane header.
            try assertSingleColumn(in: app, named: "portrait-track")
        }
        try profileRoundTrip(in: app, tab: 0, named: "portrait-track")

        // History + Insights portrait round-trips.
        try switchTab(in: app, index: 1)
        try profileRoundTrip(in: app, tab: 1, named: "portrait-history")
        try switchTab(in: app, index: 2)
        try profileRoundTrip(in: app, tab: 2, named: "portrait-insights")

        // Landscape: gate on the measured width just like launch — a narrow
        // landscape split (or accessibility text on a narrower window)
        // correctly renders compact even in landscape, so asserting wide
        // from orientation alone fails against correct behavior. Settle on
        // two consecutive identical reads before branching.
        try switchTab(in: app, index: 0)
        XCUIDevice.shared.orientation = .landscapeLeft
        var landscapeWidth: CGFloat = 0
        var settledWidth: CGFloat = -1
        let landscapeDeadline = Date().addingTimeInterval(HoldHarnessFlow.elementTimeout)
        while Date() < landscapeDeadline {
            let w = app.windows.firstMatch.frame.width
            if w > 0, w == settledWidth {
                landscapeWidth = w
                break
            }
            settledWidth = w
            Thread.sleep(forTimeInterval: HoldHarnessFlow.shellPollStep)
        }
        if landscapeWidth >= 700 {
            try assertWideTrack(in: app)
        } else {
            try assertSingleColumn(in: app, named: "landscape-track")
        }
        shoot(app, named: "landscape-track")
        try profileRoundTrip(in: app, tab: 0, named: "landscape-track")
        try switchTab(in: app, index: 1)
        shoot(app, named: "landscape-history")
        try switchTab(in: app, index: 2)
        shoot(app, named: "landscape-insights")
    }

    // MARK: - Assertions

    /// Portrait: the toolbar progress control owns the count and the
    /// two-pane header is absent.
    private func assertSingleColumn(in app: XCUIApplication, named: String) throws {
        let progress = app.buttons["PlannerProgressControl"]
        guard progress.waitForExistence(timeout: HoldHarnessFlow.shellSettleTimeout) else {
            throw HoldHarnessError.blocker("PlannerProgressControl missing on portrait Track")
        }
        XCTAssertFalse(
            app.staticTexts["PlannerPaneProgress"].exists,
            "pane header must not exist in single-column portrait"
        )
        shoot(app, named: named)
    }

    /// Landscape on iPad: the timer and the Today pane show together — the
    /// Start/Stop control and the pane header exist at the same time.
    private func assertWideTrack(in app: XCUIApplication) throws {
        let deadline = Date().addingTimeInterval(HoldHarnessFlow.shellSettleTimeout)
        var ok = false
        while Date() < deadline {
            let timer = app.buttons["TimerStartButton"].exists || app.buttons["TimerStopButton"].exists
            let pane = app.staticTexts["PlannerPaneProgress"].exists
            if timer && pane {
                ok = true
                break
            }
            Thread.sleep(forTimeInterval: HoldHarnessFlow.shellPollStep)
        }
        XCTAssertTrue(ok, "landscape Track must show the timer and the Today pane together")
        XCTAssertFalse(
            app.buttons["PlannerProgressControl"].exists,
            "toolbar progress must hide while both panes are visible"
        )
    }

    // MARK: - Drivers

    /// Opens the Profile sheet and dismisses it via Close. Records the
    /// frames of persistent content elements before the push and asserts
    /// they settle back to the same frames after the dismiss — a layout jump
    /// (issue: Profile round-trip shifts content) fails here with both
    /// values instead of a screenshot comparison.
    private func profileRoundTrip(in app: XCUIApplication, tab: Int, named: String) throws {
        let before = stableFrames(in: app)
        let profile = app.buttons["ProfileButton"]
        guard profile.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("ProfileButton missing on tab \(tab)")
        }
        profile.tap()
        let account = app.buttons["ProfileAccountRow"]
        guard account.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("Profile sheet did not present on tab \(tab)")
        }
        shoot(app, named: "\(named)-profile")
        let close = app.buttons["ProfileCloseButton"]
        guard close.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("ProfileCloseButton missing on tab \(tab)")
        }
        close.tap()
        let deadline = Date().addingTimeInterval(HoldHarnessFlow.elementTimeout)
        var gone = false
        while Date() < deadline {
            if !app.buttons["ProfileAccountRow"].exists {
                gone = true
                break
            }
            Thread.sleep(forTimeInterval: HoldHarnessFlow.shellPollStep)
        }
        guard gone else {
            throw HoldHarnessError.blocker("Profile sheet did not dismiss on tab \(tab)")
        }
        shoot(app, named: "\(named)-back")
        try assertFramesSettle(in: app, before: before, tab: tab)
    }

    /// Frames of every watched content element currently on screen.
    /// The tab bar is deliberately excluded: it hides on push by design.
    private func stableFrames(in app: XCUIApplication) -> [String: String] {
        var out: [String: String] = [:]
        for id in [
            "TimerStartButton", "TimerStopButton", "PlannerProgressControl",
            "PlannerPaneProgress", "HistoryList", "InsightsList",
        ] {
            let element = app.descendants(matching: .any)[id]
            if element.exists {
                out[id] = frameKey(element.frame)
            }
        }
        return out
    }

    private func assertFramesSettle(in app: XCUIApplication, before: [String: String], tab: Int) throws {
        // A vacuous pass hides a broken round trip: with no baseline
        // frames an empty post-state trivially "settles". Fail loudly.
        guard !before.isEmpty else {
            throw HoldHarnessError.blocker("no watched content frames captured on tab \(tab)")
        }
        let deadline = Date().addingTimeInterval(HoldHarnessFlow.elementTimeout)
        var last: [String: String] = [:]
        while Date() < deadline {
            last = stableFrames(in: app)
            if !last.isEmpty, last == before { return }
            Thread.sleep(forTimeInterval: 0.2)
        }
        HoldHarnessFlow.attachNote(
            "tab=\(tab) before=\(before) after=\(last)", named: "layout-jump", to: self
        )
        XCTAssertEqual(last, before, "layout jumped on Profile round-trip (tab \(tab))")
    }

    private func frameKey(_ rect: CGRect) -> String {
        "\(Int(rect.minX))x\(Int(rect.minY)):\(Int(rect.width))x\(Int(rect.height))"
    }

    private func switchTab(in app: XCUIApplication, index: Int) throws {
        let button = app.tabBars.buttons.element(boundBy: index)
        guard button.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("tab bar button \(index) missing")
        }
        button.tap()
    }

    private func shoot(_ app: XCUIApplication, named name: String) {
        _ = app
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: name, to: self)
    }
}
