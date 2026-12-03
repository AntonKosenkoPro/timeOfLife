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
    /// Settle ceiling for the post-drag keyboard verdict (bounded absence
    /// probe, not a fixed sleep: fails fast when the keyboard drops,
    /// settles when it stays).
    private let dragSettleTimeout: TimeInterval = 2.0

    @MainActor
    func testSelectionDragKeepsKeyboard() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        let composer = try openTodayComposer(in: app)
        composer.typeText("Keep this draft selection")
        guard app.keyboards.element.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("software keyboard lost after typing the draft")
        }
        // Establish a genuine word selection first: a bare press-drag never
        // engages the text-selection path in this environment (no snapshot
        // difference, nothing to guard), so double-tap to select the word
        // under the caret — the drag below then extends it. The edit menu
        // proves a selection was actually established: without it the drag
        // below is a plain pan and the test would pass vacuously (passing
        // pre-fix too, with nothing for the guard to protect).
        composer.doubleTap()
        guard app.menuItems.firstMatch.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("word selection never established (no edit menu) — no drag verdict possible")
        }
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "selection-established", to: self)
        guard app.keyboards.element.exists else {
            throw HoldHarnessError.blocker("keyboard lost establishing the word selection — no drag verdict possible")
        }
        // Selection drag: press into the selected word, drag downward to
        // extend, release. Bounded absence probe, not a fixed sleep.
        let start = composer.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let end = start.withOffset(CGVector(dx: 0, dy: 64))
        start.press(forDuration: 0.3, thenDragTo: end)
        let dismissed = app.keyboards.element.waitForNonExistence(timeout: dragSettleTimeout)
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "selection-drag", to: self)
        XCTAssertFalse(dismissed, "selection drag dismissed the keyboard")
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
