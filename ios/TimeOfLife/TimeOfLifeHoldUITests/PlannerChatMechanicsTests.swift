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
    /// scroll back to the top after the mount settles, drop the keyboard,
    /// then refocus — only a focus-driven (keyboard-DidShow) scroll can
    /// materialize the far end again. The mount scroll and the first
    /// DidShow scroll would render it either way, so asserting the far end
    /// right after opening proves nothing (off-screen rows have no AX
    /// element until rendered). Seeds commit synchronously before launch
    /// returns (runPlannerSeedSync), so no head start is needed.
    func testFocusScrollsToBottom() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerLong")
        let composer = try openTodayComposer(in: app)
        let list = try taskList(in: app)
        // Mount settled: the far end renders (seed present, mount/DidShow
        // scrolls ran). Wait it out rather than sleeping blind.
        guard farEnd(in: app).waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("far seeded row never rendered after mount (seed or mount scroll broken)")
        }
        Thread.sleep(forTimeInterval: settleSeconds)
        // Dismiss first (empty-draft Return — the established §24 path),
        // then scroll back to the top with the keyboard down: scrolling
        // with the keyboard up risks mid-gesture dismiss states the
        // return-key tap cannot settle on. The far end must leave the
        // rendered window (AX virtualizes off-screen rows).
        try dismissKeyboard(in: app)
        try scrollToTop(list: list, in: app)
        guard !farEnd(in: app).exists else {
            throw HoldHarnessError.blocker("far end still rendered after scrolling to top (cannot isolate the refocus scroll)")
        }
        // Refocus: only the focus-driven scroll can bring the far end back.
        composer.tap()
        guard app.keyboards.element.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("software keyboard never re-appeared on refocus")
        }
        guard farEnd(in: app).waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("far seeded row never rendered after composer refocus (no scroll to bottom)")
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

    @MainActor
    func testLongDraftKeepsComposerSize() throws {
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        let composer = try openTodayComposer(in: app)
        composer.typeText("First")
        let create = app.buttons["PlannerCreateButton"]
        let shortField = composer.frame
        let shortButton = create.frame
        let tail = String(repeating: " wide", count: 16) + " End"
        composer.typeText(tail)

        XCTAssertEqual(composer.value as? String, "First" + tail)
        XCTAssertEqual(composer.frame.height, shortField.height, accuracy: 1)
        XCTAssertEqual(composer.frame.width, shortField.width, accuracy: 1)
        XCTAssertEqual(create.frame.height, shortButton.height, accuracy: 1)
        XCTAssertTrue(app.keyboards.element.exists)
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "long-draft", to: self)
    }

    @MainActor
    func testOverlongDraftShowsErrorAndKeepsKeyboard() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        let composer = try openTodayComposer(in: app)
        // Clearly over the 60-char composer limit (ActivityName.maxLength):
        // a 2-char margin cannot tell a boundary regression from a
        // miscounted fixture, so this draft exceeds it by an order of
        // magnitude instead of sitting at the edge.
        let draft = String(repeating: "abcde ", count: 20) + "ab"
        let initialCount = taskRowCount(in: app)
        composer.typeText(draft)
        let error = app.staticTexts["PlannerComposerTooLongError"]
        XCTAssertFalse(error.exists, "error appeared before submission")

        try tapReturnKey(in: app)
        XCTAssertTrue(error.waitForExistence(timeout: HoldHarnessFlow.elementTimeout))
        XCTAssertEqual(error.label, "Name is too long (max 60 characters).")
        XCTAssertEqual(composer.value as? String, draft)
        XCTAssertTrue(app.keyboards.element.exists)
        XCTAssertEqual(taskRowCount(in: app), initialCount)
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "overlong-draft-error", to: self)

        let clear = app.buttons["PlannerComposerClear"]
        clear.tap()
        XCTAssertTrue(error.waitForNonExistence(timeout: 3))
        composer.typeText(draft)
        app.buttons["PlannerCreateButton"].tap()
        XCTAssertTrue(error.waitForExistence(timeout: HoldHarnessFlow.elementTimeout))
        XCTAssertEqual(composer.value as? String, draft)
        XCTAssertTrue(app.keyboards.element.exists)

        clear.tap()
        composer.typeText("Corrected draft")
        try tapReturnKey(in: app)
        XCTAssertTrue(app.buttons["Corrected draft"].waitForExistence(timeout: HoldHarnessFlow.elementTimeout))
        XCTAssertFalse(error.exists)
        XCTAssertTrue(app.keyboards.element.exists)
    }

    @MainActor
    func testShortSlowSwipeDownDismissesFromComposer() throws {
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        let composer = try openTodayComposer(in: app)
        composer.typeText("Keep this draft")
        let start = composer.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let end = start.withOffset(CGVector(dx: 0, dy: 48))
        start.press(forDuration: 0.01, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0)

        XCTAssertTrue(app.keyboards.element.waitForNonExistence(timeout: 3), "slow downward swipe left the keyboard open")
        XCTAssertEqual(composer.value as? String, "Keep this draft")
    }

    @MainActor
    func testSwitchingAwayFromTrackOnColdLaunch() {
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        let progress = app.buttons["PlannerProgressControl"]
        guard progress.waitForExistence(timeout: HoldHarnessFlow.shellSettleTimeout) else {
            XCTFail("Track never appeared")
            return
        }
        app.tabBars.buttons["History"].tap()
        XCTAssertTrue(app.buttons["HistoryLogTimeButton"].waitForExistence(timeout: 3))
        XCTAssertFalse(progress.waitForExistence(timeout: 3), "startup returned to Track")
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

    /// The task list surface, failing loudly when absent.
    private func taskList(in app: XCUIApplication) throws -> XCUIElement {
        guard let list = app.descendants(matching: .any)["PlannerTaskList"].firstMatch as XCUIElement?,
              list.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("PlannerTaskList missing on Today; nothing to scroll")
        }
        return list
    }

    /// The far-end seeded row query (fresh each call: predicates do not
    /// cross isolation regions).
    private func farEnd(in app: XCUIApplication) -> XCUIElement {
        app.buttons.containing(NSPredicate(format: "label == %@", "Long 15")).firstMatch
    }

    /// Scrolls back to the first row: the far end leaves the rendered
    /// window (AX virtualizes off-screen rows), isolating the refocus
    /// scroll from the mount scroll.
    private func scrollToTop(list: XCUIElement, in app: XCUIApplication) throws {
        for _ in 1...6 {
            list.swipeDown()
            Thread.sleep(forTimeInterval: 0.5)
            if app.buttons.containing(NSPredicate(format: "label == %@", "Long 01")).firstMatch.exists {
                return
            }
        }
        throw HoldHarnessError.blocker("never scrolled back to the top (Long 01 never rendered)")
    }

    /// Drops the keyboard via empty-draft Return (day-planner 24: Return
    /// on an empty draft dismisses) so the refocus starts keyboard-down.
    private func dismissKeyboard(in app: XCUIApplication) throws {
        if app.keyboards.element.exists {
            try tapReturnKey(in: app)
            Thread.sleep(forTimeInterval: settleSeconds)
        }
        if app.keyboards.element.exists {
            throw HoldHarnessError.blocker("keyboard would not dismiss before refocus")
        }
    }

    /// Taps the REAL keyboard return key (never typeText("\n"), whose AX
    /// round-trip would blind the dismiss itself). Throws a blocker when
    /// the key never settles hittable.
    private func tapReturnKey(in app: XCUIApplication) throws {
        var key: XCUIElement?
        for keyID in ["Done", "done", "Return", "return", "Send", "send"] {
            let candidate = app.keyboards.element.buttons[keyID]
            if candidate.exists {
                key = candidate
                break
            }
        }
        guard let key else {
            throw HoldHarnessError.blocker("keyboard return key absent")
        }
        let hittable = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "hittable == true"),
            object: key
        )
        guard XCTWaiter.wait(for: [hittable], timeout: HoldHarnessFlow.elementTimeout) == .completed else {
            throw HoldHarnessError.blocker("keyboard return key never became hittable (frame=\(key.frame))")
        }
        key.tap()
    }

    /// The visible task-row COUNT (the `PlannerName-` buttons). Count-only:
    /// resolving individual row labels mid-animation races the AX snapshot.
    private func taskRowCount(in app: XCUIApplication) -> Int {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "PlannerName-")).count
    }
}
