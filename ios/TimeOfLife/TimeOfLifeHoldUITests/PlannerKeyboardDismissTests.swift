import XCTest

/// Keyboard-dismiss probes for Today (day-planner §24): the spec demands
/// Return on an empty draft dismiss the keyboard AND the dismissal stick
/// until the user refocuses, and a downward pull reaching the keyboard
/// dismiss it interactively — while upward scrolling always keeps the
/// keyboard — with draft, chips, and selection untouched and nothing
/// submitted. Drives the REAL keyboard path in a real scene:
/// hosted unit tests never present a software keyboard, so they prove
/// first-responder bookkeeping only — this probe owns the actual
/// dismiss/stays-dismissed verdict, on sim AND device (day-planner 24.3).
///
/// Opt-in only (TimeOfLife-HoldHarness scheme): never runs in CI.
final class PlannerKeyboardDismissTests: XCTestCase {
    /// Absence-poll window after the dismiss gesture: covers the dismiss
    /// animation plus any delayed re-grab (the device symptom is a reopen
    /// within ~2s).
    private let pollSeconds: TimeInterval = 2.5
    /// Blind settle before polling: the 0.25s dismiss animation churns
    /// the AX hierarchy, and raw queries during the transition can fail
    /// the snapshot itself. A re-grab lands well inside the settle; the
    /// waiter below still observes the full absence window.
    private let settleSeconds: TimeInterval = 1
    /// Minimum AX samples for a verdict (guards a vacuous pass).
    private let minSamples = 10

    func testEmptyReturnDismissesAndStaysDismissed() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        let composer = try openTodayComposer(in: app)
        let rowsBefore = taskRowCount(in: app)
        guard rowsBefore == 3 else {
            throw HoldHarnessError.blocker(
                "plannerWarm seed missing (rows=\(rowsBefore), want 3) — dismiss would be unverifiable"
            )
        }
        try tapReturnKey(in: app)
        // Blind settle past the dismiss animation (raw AX queries during
        // the transition can fail the snapshot itself), then assert the
        // keyboard never presents for the whole window.
        Thread.sleep(forTimeInterval: settleSeconds)
        let poll = pollKeyboardAbsence(in: app)
        HoldHarnessFlow.attachNote(
            "samples=\(poll.samples) present=\(poll.present)",
            named: "dismiss-poll",
            to: self
        )
        XCTAssertGreaterThanOrEqual(
            poll.samples, minSamples,
            "poll sampled only \(poll.samples)x in \(pollSeconds)s — no verdict possible"
        )
        if poll.present > 0 {
            HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "dismiss-regrab", to: self)
        }
        XCTAssertEqual(
            poll.present, 0,
            "keyboard present \(poll.present)/\(poll.samples) samples after empty Return (never dismissed, or re-grabbed)"
        )
        // Nothing submitted: the same three seed rows, no probe row.
        // Count-only, after a settle past the chips-unmount animation
        // (label resolution mid-animation races the AX snapshot).
        Thread.sleep(forTimeInterval: settleSeconds)
        XCTAssertEqual(
            taskRowCount(in: app),
            rowsBefore,
            "empty Return submitted a task (rows changed)"
        )
        XCTAssertTrue(composer.exists, "composer gone after empty-Return dismiss")
    }

    func testUpwardScrollKeepsKeyboard() throws {
        continueAfterFailure = false
        // `plannerLong` seeds fifteen open tasks: a scrollable list, so
        // upward swipes genuinely scroll (three rows fit on screen — no
        // scroll, no gesture — which is why this probe does not reuse
        // `plannerWarm`). AX only exposes RENDERED rows (List virtualizes
        // off-screen rows), so the probe scrolls to materialize the far
        // end instead of counting the whole set.
        let app = HoldHarnessFlow.launchApp(screen: "plannerLong")
        _ = try openTodayComposer(in: app)
        let list = try taskList(in: app)
        try materializeFarEnd(list: list, in: app)
        // Upward scrolls with the keyboard up: the keyboard MUST stay
        // (direction gate — browsing never dismisses). Two real scrolls,
        // proven by the far end rendering, then a full window of
        // presence. THIS is the failing-first discriminator for the mode:
        // `.immediately` (dismiss-on-any-scroll) goes red here.
        let rowsBefore = taskRowCount(in: app)
        let keyboard = app.keyboards.element
        guard keyboard.exists else {
            throw HoldHarnessError.blocker("software keyboard lost before the upward scrolls")
        }
        let presence = pollKeyboardPresence(in: app)
        HoldHarnessFlow.attachNote(
            "samples=\(presence.samples) present=\(presence.present)",
            named: "upward-scroll-poll",
            to: self
        )
        XCTAssertGreaterThanOrEqual(
            presence.samples, minSamples,
            "poll sampled only \(presence.samples)x in \(pollSeconds)s — no verdict possible"
        )
        XCTAssertEqual(
            presence.present, presence.samples,
            "keyboard dismissed on upward scroll (\(presence.samples - presence.present)/\(presence.samples) samples absent) — browsing must never dismiss"
        )
        // Content untouched: the far end still renders and the count is
        // unchanged (a scroll neither submits nor deletes).
        XCTAssertTrue(seededRow(named: "Long 15", in: app), "far seeded row missing after upward scrolls")
        XCTAssertEqual(taskRowCount(in: app), rowsBefore, "visible rows changed after upward scrolls")
    }

    func testDownwardPullDismisses() throws {
        continueAfterFailure = false
        // Same scrollable list; the measured gesture is a DOWNWARD pull
        // reaching the keyboard (screen-space drag from the upper list
        // into the keyboard region) — the only path that may dismiss.
        let app = HoldHarnessFlow.launchApp(screen: "plannerLong")
        _ = try openTodayComposer(in: app)
        let list = try taskList(in: app)
        try materializeFarEnd(list: list, in: app)
        // Back to the top and refocus: the measured pull starts from a
        // proven keyboard-up state with downward room to drag into.
        list.swipeDown()
        Thread.sleep(forTimeInterval: settleSeconds)
        list.swipeDown()
        Thread.sleep(forTimeInterval: settleSeconds)
        let composer = app.textFields["PlannerComposerField"]
        composer.tap()
        guard app.keyboards.element.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("software keyboard never re-appeared before the pull")
        }
        // Let the keyboard finish presenting: a pull started mid-animation
        // may not engage dismissal (the keyboard is not "up" yet from
        // UIKit's perspective).
        Thread.sleep(forTimeInterval: settleSeconds)
        // The measured pull, retried until one provably scrolls content
        // downward (event synthesis drops drags on a loaded host — an
        // undelivered pull is inconclusive, never a verdict). Every
        // delivered pull is a dismiss attempt: the first absence ends the
        // loop green; delivered-but-ineffective pulls record the product
        // red inside the helper; a fully undelivered series throws the
        // inconclusive blocker.
        try performMeasuredPull(in: app)
        // Stays dismissed: a full quiet window with zero presence.
        let poll = pollKeyboardAbsence(in: app)
        HoldHarnessFlow.attachNote(
            "samples=\(poll.samples) present=\(poll.present)",
            named: "pull-dismiss-poll",
            to: self
        )
        XCTAssertGreaterThanOrEqual(
            poll.samples, minSamples,
            "poll sampled only \(poll.samples)x in \(pollSeconds)s — no verdict possible"
        )
        if poll.present > 0 {
            HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "pull-dismiss-regrab", to: self)
        }
        XCTAssertEqual(
            poll.present, 0,
            "keyboard present \(poll.present)/\(poll.samples) samples after downward pull (re-grabbed)"
        )
        // Content untouched: scroll back to the top and assert the first
        // row still renders with the composer intact and the keyboard
        // still absent (a pull neither submits nor deletes; labels, not
        // counts — AX virtualizes off-screen rows, so counts are
        // window-dependent, and scrolling itself is the assertion that
        // rows still exist to scroll through).
        list.swipeDown()
        Thread.sleep(forTimeInterval: settleSeconds)
        list.swipeDown()
        Thread.sleep(forTimeInterval: settleSeconds)
        XCTAssertTrue(seededRow(named: "Long 01", in: app), "first seeded row missing after downward pull")
        XCTAssertTrue(composer.exists, "composer gone after downward pull")
        XCTAssertFalse(app.keyboards.element.exists, "keyboard re-appeared while scrolling after dismiss")
    }

    /// The task list surface, failing loudly when absent.
    private func taskList(in app: XCUIApplication) throws -> XCUIElement {
        guard let list = app.descendants(matching: .any)["PlannerTaskList"].firstMatch as XCUIElement?,
              list.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("PlannerTaskList missing on Today; nothing to drag")
        }
        return list
    }

    /// The measured downward pulls: screen-space drags from the upper list
    /// into the keyboard region (the only gesture that may dismiss), each
    /// followed by an immediate keyboard check — the first absence returns
    /// green. Delivery-aware: a pull that provably scrolled content counts
    /// as a dismiss attempt (event synthesis drops drags on a loaded host
    /// — a pull that moves nothing is inconclusive, never a verdict).
    /// Throws a blocker when no pull delivered; records a failure when
    /// delivered pulls never dismissed (the product verdict, not a harness
    /// problem).
    private func performMeasuredPull(in app: XCUIApplication) throws {
        var delivered = false
        for _ in 1...3 {
            let before = visibleRowSignature(in: app)
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35))
            let to = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95))
            from.press(forDuration: 0.1, thenDragTo: to)
            Thread.sleep(forTimeInterval: 0.5)
            if keyboardDismissed(in: app) { return }
            if visibleRowSignature(in: app) != before { delivered = true }
        }
        if !delivered {
            throw HoldHarnessError.blocker(
                "no measured pull reached the list (event synthesis dropped the drags) — inconclusive, not a verdict"
            )
        }
        XCTFail("downward pulls scrolled the list but never dismissed the keyboard (direction gate broken)")
    }

    /// The visible row set as one string: a pull that scrolls content
    /// changes it; a dropped drag leaves it identical (the delivery
    /// signal for `performMeasuredPull`).
    private func visibleRowSignature(in app: XCUIApplication) -> String {
        let rows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "PlannerName-"))
        var ids: [String] = []
        let count = rows.count
        for index in 0..<count {
            let element = rows.element(boundBy: index)
            guard element.exists else { break }
            ids.append(element.identifier)
        }
        return ids.joined(separator: ",")
    }

    /// Tight-polls software keyboard PRESENCE until the window elapses
    /// (the mirror of `pollKeyboardAbsence`): every sample must show the
    /// keyboard for an upward scroll to pass.
    private func pollKeyboardPresence(in app: XCUIApplication) -> (samples: Int, present: Int) {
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

    /// Scrolls through the list until the far end materializes (up to five
    /// swipes); throws a blocker when the seed never renders. AX exposes
    /// only rendered rows, so reaching the far end proves scrollability.
    private func materializeFarEnd(list: XCUIElement, in app: XCUIApplication) throws {
        for _ in 1...5 {
            list.swipeUp()
            Thread.sleep(forTimeInterval: settleSeconds)
            if seededRow(named: "Long 15", in: app) { return }
        }
        throw HoldHarnessError.blocker("seeded Long 15 never rendered (list did not scroll full length)")
    }

    /// Whether the keyboard is currently absent (one immediate sample).
    private func keyboardDismissed(in app: XCUIApplication) -> Bool {
        !app.keyboards.element.exists
    }

    /// Whether the seeded row with a visible AX label currently renders
    /// (atomic existence — DayTwelve precedent).
    private func seededRow(named name: String, in app: XCUIApplication) -> Bool {
        app.buttons.containing(NSPredicate(format: "label == %@", name)).firstMatch
            .waitForExistence(timeout: HoldHarnessFlow.elementTimeout)
    }

    /// Opens Today from Track and focuses the composer (keyboard up,
    /// proven present — a dismiss probe without a raised keyboard is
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

    /// Taps the REAL keyboard return key (never typeText("\n"), whose AX
    /// round-trip would blind the poll to the dismiss itself). Waits for
    /// the key to settle hittable first (a mid-animation tap fails to
    /// scroll-to-visible); throws a blocker when the key never settles —
    /// falling back would test a different path than the owner's finger.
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

    /// Tight-polls software keyboard ABSENCE until the window elapses.
    /// Runs only after the dismiss animation settles (see the callers),
    /// so the hierarchy is stable and every sample is a real verdict.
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
    /// resolving individual row labels mid-animation races the AX snapshot
    /// (the dismiss settle covers the animation; the count query is atomic).
    private func taskRowCount(in app: XCUIApplication) -> Int {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "PlannerName-")).count
    }
}
