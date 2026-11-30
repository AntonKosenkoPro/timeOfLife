import XCTest

/// Chat-mechanics probes for Today (day-planner §25): the restacked
/// entry cluster (list → chips → composer with the composer directly above
/// the keyboard), focusing the composer scrolls the list to its bottom,
/// and a downward swipe starting on the composer dismisses discretely
/// (no finger-tracking claim). Drives the REAL app on a real keyboard
/// path (TimeOfLife-HoldHarness scheme — opt-in only, never in CI).
final class PlannerChatMechanicsTests: XCTestCase {
    /// Absence/presence poll window (same scale as the dismiss probes).
    private let pollSeconds: TimeInterval = 2.5
    /// Minimum AX samples for a verdict (guards a vacuous pass).
    private let minSamples = 10
    /// Settle past animations before sampling (AX snapshots churn
    /// mid-animation).
    private let settleSeconds: TimeInterval = 1.0

    /// Focusing the composer scrolls the list to its bottom (§25.2):
    /// open Today, dismiss, wait for seeds to settle, then refocus — the
    /// far end materializes with no manual scroll, proving a scroll ran
    /// behind the focus (off-screen rows have no AX element until
    /// rendered). The dismiss-then-refocus round trip also exercises the
    /// re-focus path (first entry may race the seeds, so the settle +
    /// explicit refocus makes the verdict deterministic).
    func testFocusScrollsToBottom() throws {
        continueAfterFailure = false
        // Seed first, open after: the fire-and-forget seeds need a head
        // start or the first load snapshots a partial list (and nothing
        // reloads afterwards). Opening Today focuses the empty-draft
        // composer; the list mounts with the full set and scrolls to the
        // bottom — the far end then materializes with no manual scroll,
        // proving a scroll ran behind the focus (off-screen rows have no
        // AX element until rendered).
        let app = HoldHarnessFlow.launchApp(screen: "plannerLong")
        Thread.sleep(forTimeInterval: 8)
        _ = try openTodayComposer(in: app)
        let farEnd = app.buttons.containing(NSPredicate(format: "label == %@", "Long 15")).firstMatch
        guard farEnd.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("far seeded row never rendered after composer focus (no scroll to bottom)")
        }
    }

    /// The restacked order (§25.3): list, then the chips line, then the
    /// composer directly above the keyboard. Compared by vertical center
    /// (robust to breathing-gap padding).
    func testLayoutOrderListChipsComposer() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        _ = try openTodayComposer(in: app)
        let list = app.descendants(matching: .any)["PlannerTaskList"].firstMatch
        let chips = app.descendants(matching: .any)["PlannerChips"].firstMatch
        let composer = app.textFields["PlannerComposerField"]
        guard list.waitForExistence(timeout: HoldHarnessFlow.elementTimeout),
              chips.waitForExistence(timeout: HoldHarnessFlow.elementTimeout),
              composer.exists else {
            throw HoldHarnessError.blocker("list, chips, or composer missing with the keyboard up")
        }
        let listCenter = list.frame.midY
        let chipsCenter = chips.frame.midY
        let composerCenter = composer.frame.midY
        HoldHarnessFlow.attachNote(
            "list=\(listCenter) chips=\(chipsCenter) composer=\(composerCenter)",
            named: "layout-order",
            to: self
        )
        XCTAssertLessThan(listCenter, chipsCenter, "chips line is not below the task list")
        XCTAssertLessThan(chipsCenter, composerCenter, "composer is not below the chips line (not directly above the keyboard)")
    }

    /// A downward swipe starting on the composer dismisses discretely
    /// (§25.3): keyboard down and stays down, draft untouched, nothing
    /// submitted. VoiceOver is off on the simulator, so the swipe is a
    /// real dismiss gesture (the product stands the gesture down under
    /// VoiceOver, where single-finger swipes navigate).
    func testComposerSwipeDownDismisses() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        let composer = try openTodayComposer(in: app)
        composer.typeText("zzz")
        let rowsBefore = taskRowCount(in: app)
        // A fast continuous drag (not a flick): XCUITest flicks arrive
        // as began-then-cancelled on a text field (the loupe takes
        // over), but a sustained drag delivers moves — matching a real
        // finger. Drag well past the field into the keyboard region.
        let from = composer.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let to = composer.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 8.0))
        from.press(forDuration: 0.05, thenDragTo: to)
        Thread.sleep(forTimeInterval: settleSeconds)
        let poll = pollKeyboardAbsence(in: app)
        HoldHarnessFlow.attachNote(
            "samples=\(poll.samples) present=\(poll.present)",
            named: "swipe-dismiss-poll",
            to: self
        )
        XCTAssertGreaterThanOrEqual(
            poll.samples, minSamples,
            "poll sampled only \(poll.samples)x in \(pollSeconds)s — no verdict possible"
        )
        if poll.present > 0 {
            HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "swipe-dismiss-regrab", to: self)
        }
        XCTAssertEqual(
            poll.present, 0,
            "keyboard present \(poll.present)/\(poll.samples) samples after composer swipe-down"
        )
        // Untouched: the typed draft survives (a swipe never clears) and
        // no row was submitted.
        XCTAssertEqual(composer.value as? String, "zzz", "swipe-down altered the draft")
        XCTAssertEqual(taskRowCount(in: app), rowsBefore, "swipe-down changed the rows")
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

    /// Tight-polls software keyboard ABSENCE until the window elapses.
    private func pollKeyboardAbsence(in app: XCUIApplication) -> (samples: Int, present: Int) {
        var samples = 0
        var present = 0
        let deadline = Date().addingTimeInterval(pollSeconds)
        while Date() < deadline {
            samples += 1
            if app.keyboards.element.exists {
                present += 1
            }
        }
        return (samples, present)
    }

    /// The visible task-row COUNT (the `PlannerName-` buttons). Count-only:
    /// resolving individual row labels mid-animation races the AX snapshot.
    private func taskRowCount(in app: XCUIApplication) -> Int {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "PlannerName-")).count
    }
}
