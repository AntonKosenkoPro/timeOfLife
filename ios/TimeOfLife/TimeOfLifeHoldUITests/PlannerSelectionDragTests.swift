import XCTest

/// Day-planner follow-up (AI-review finding #2): a downward SELECTION
/// drag (word selected, then drag to extend, release) must not dismiss
/// the keyboard through the simultaneous dismiss pan — that pan exists
/// for deliberate quick downward pulls (pinned by
/// `testShortSlowSwipeDownDismissesFromComposer`), not for
/// text-selection gestures. Regression coverage for the pan's selection
/// snapshot guard in `PlannerComposerField.Coordinator`: fails on the
/// pre-fix translation-only pan, passes with the guard. Opt-in only
/// (TimeOfLife-HoldHarness scheme): never runs in CI.
final class PlannerSelectionDragTests: XCTestCase {
    @MainActor
    func testSelectionDragKeepsKeyboard() throws {
        continueAfterFailure = false
        // NOTE: `HoldHarnessFlow.launchApp` sets only `launchEnvironment`,
        // which this toolchain (Xcode 27.2 / iOS 27.2 sim) does not deliver
        // to the app — runs land on the signed-out welcome screen. The app
        // also accepts the same screen as a launch ARGUMENT
        // (`TimeOfLifeApp.uiTestingScreen()`), so pass it that way here;
        // the shared helper is left untouched.
        let app = XCUIApplication()
        app.terminate()
        app.launchEnvironment["UITEST_SCREEN"] = "plannerWarm"
        app.launchArguments += ["UITEST_SCREEN=plannerWarm"]
        app.launch()
        let composer = try openTodayComposer(in: app)
        composer.typeText("Keep this draft selection")
        guard app.keyboards.element.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("software keyboard lost after typing the draft")
        }
        // Establish a genuine word selection first: a bare press-drag never
        // engages the text-selection path in this environment (no snapshot
        // difference, nothing to guard), so double-tap to select the word
        // under the caret — the drag below then extends it.
        composer.doubleTap()
        Thread.sleep(forTimeInterval: 1.0)
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "selection-established", to: self)
        guard app.keyboards.element.exists else {
            throw HoldHarnessError.blocker("keyboard lost establishing the word selection — no drag verdict possible")
        }
        // Selection drag: press into the selected word, drag downward to
        // extend, release.
        let start = composer.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let end = start.withOffset(CGVector(dx: 0, dy: 64))
        start.press(forDuration: 0.3, thenDragTo: end)
        Thread.sleep(forTimeInterval: 1.0)
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "selection-drag", to: self)
        XCTAssertTrue(app.keyboards.element.exists, "selection drag dismissed the keyboard")
        XCTAssertEqual(composer.value as? String, "Keep this draft selection", "selection drag altered the draft")
    }

    /// Opens Today from Track and focuses the composer (keyboard up,
    /// proven present — a keyboard probe without a raised keyboard is
    /// vacuous).
    private func openTodayComposer(in app: XCUIApplication) throws -> XCUIElement {
        let progress = app.buttons["PlannerProgressControl"]
        guard progress.waitForExistence(timeout: HoldHarnessFlow.shellSettleTimeout) else {
            throw HoldHarnessError.blocker("PlannerProgressControl missing on Track; cannot open Today")
        }
        progress.tap()
        let composer = app.textFields["PlannerComposerField"]
        guard composer.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("PlannerComposerField missing on Today")
        }
        composer.tap()
        guard app.keyboards.element.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("software keyboard never appeared after tapping the composer")
        }
        return composer
    }
}
