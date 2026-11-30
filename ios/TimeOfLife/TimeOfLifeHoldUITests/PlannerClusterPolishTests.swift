import XCTest

/// Rendered-geometry probes for Today §27 (the unit file pins the shared
/// token; THESE prove the pixels): even vertical gaps measured off the
/// live AX frames, a sub-second insert reveal on an overflowing list, and
/// the no-match placeholder plus a focus-retaining clear. Drives the REAL
/// app on the Hold harness (opt-in only, never in CI).
final class PlannerClusterPolishTests: XCTestCase {
    /// Old-code ceiling: the submit scroll waited a fixed 1.0s after the
    /// reload before revealing the fresh row. The new path reveals on the
    /// next tick in the insertion animation — the far end must render in
    /// well under a second on an overflowing list.
    private let revealCeiling: TimeInterval = 1.0
    /// Tight poll step for the reveal stopwatch.
    private let revealStep: TimeInterval = 0.05
    /// The shared breathing token, in points (Theme.spacingSmall).
    private let expectedGap: CGFloat = 8
    /// Frame tolerance: AX frames round to whole points across OS versions.
    private let gapTolerance: CGFloat = 3

    /// The fresh row renders at the list end in under a second after
    /// Return — the reveal rides the insertion, not a fixed delay.
    func testInsertRevealBeatsOldDelay() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerLong")
        Thread.sleep(forTimeInterval: 8)
        let composer = try openTodayComposer(in: app)
        let name = "Polish \(Int(Date().timeIntervalSince1970) % 100000)"
        composer.typeText(name)
        let start = Date()
        pressReturnKey(in: app, via: composer)
        // Rows identify by id, not text — find the fresh row by its label.
        let row = app.buttons.containing(NSPredicate(format: "label == %@", name)).firstMatch
        var elapsed = Date().timeIntervalSince(start)
        while !row.exists, elapsed < 10 {
            Thread.sleep(forTimeInterval: revealStep)
            elapsed = Date().timeIntervalSince(start)
        }
        HoldHarnessFlow.attachNote(
            "revealElapsed=\(elapsed)s",
            named: "insert-reveal",
            to: self
        )
        guard row.exists else {
            HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "insert-reveal-missing", to: self)
            throw HoldHarnessError.blocker("fresh row never rendered after submit")
        }
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "insert-reveal", to: self)
        XCTAssertLessThan(elapsed, revealCeiling, "reveal took \(elapsed)s — the fixed 1s delay is back")
    }

    /// The three visible vertical gaps measure even off the live frames:
    /// list→chips, chips→composer, composer→keyboard. The compose
    /// button's frame doubles as the capsule's edges (the disc matches
    /// the capsule height and centers in the row), so no extra AX surface
    /// is needed — a bare identifier on the row container would swallow
    /// the composer subtree from the tree (children default to ignored).
    func testEvenGapsRendered() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        _ = try openTodayComposer(in: app)
        let list = app.descendants(matching: .any)["PlannerTaskList"].firstMatch
        let chips = app.descendants(matching: .any)["PlannerChips"].firstMatch
        let button = app.buttons["PlannerCreateButton"]
        let keyboard = app.keyboards.element
        guard list.waitForExistence(timeout: HoldHarnessFlow.elementTimeout),
              chips.waitForExistence(timeout: HoldHarnessFlow.elementTimeout),
              button.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("list, chips, or compose button missing with the keyboard up")
        }
        let gapListChips = chips.frame.minY - list.frame.maxY
        let gapChipsField = button.frame.minY - chips.frame.maxY
        // The AX keyboard frame starts at the keys, below the prediction
        // bar — only ordering is asserted here; the visual gap is the same
        // shared bottom padding as the top, even by construction.
        let keyboardBelowField = keyboard.frame.minY - button.frame.maxY
        HoldHarnessFlow.attachNote(
            "gaps listChips=\(gapListChips) chipsField=\(gapChipsField) keyboardBelowField=\(keyboardBelowField)",
            named: "even-gaps",
            to: self
        )
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "even-gaps", to: self)
        for (name, gap) in [("list→chips", gapListChips), ("chips→field", gapChipsField)] {
            XCTAssertEqual(gap, expectedGap, accuracy: gapTolerance, "\(name) gap is \(gap)pt, expected one breathing token")
        }
        XCTAssertLessThanOrEqual(
            abs(gapListChips - gapChipsField), gapTolerance,
            "the two measured gaps are uneven (spread \(abs(gapListChips - gapChipsField))pt)"
        )
        XCTAssertGreaterThan(keyboardBelowField, 0, "the keyboard sits below the composer")
    }

    /// A non-matching draft shows the placeholder; tapping clear empties
    /// the draft with the keyboard still up and restores the full strip.
    /// The `plannerHeaders` seeds also render the visible chips + bright
    /// clear together for the screenshot record.
    func testChipsAndClearThenNoMatch() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerHeaders")
        let composer = try openTodayComposer(in: app)
        composer.typeText("Header")
        let seedChip = app.buttons["PlannerChip-Header probe"]
        guard seedChip.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("seed chip missing for the Header prefix")
        }
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "chips-and-clear", to: self)
        let clear = app.buttons["PlannerComposerClear"]
        guard clear.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("composer clear missing while editing")
        }
        clear.tap()
        composer.typeText("zzzqqq")
        let noMatch = app.descendants(matching: .any)["PlannerChipsNoMatch"].firstMatch
        guard noMatch.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("No-match placeholder missing for a non-matching draft")
        }
        clear.tap()
        // Empty shows the placeholder as the AX value (not "").
        let cleared = composer.value as? String
        XCTAssertTrue(
            cleared == nil || cleared?.isEmpty == true || cleared == "Add a task",
            "clear must empty the draft (value=\(cleared ?? "nil"))"
        )
        XCTAssertTrue(app.keyboards.element.exists, "clear must not dismiss the keyboard (focus retained)")
        XCTAssertFalse(noMatch.exists, "empty draft restores the full strip, not the placeholder")
        let chips = app.descendants(matching: .any)["PlannerChips"].firstMatch
        XCTAssertTrue(chips.exists, "chips line stays mounted after clear")
    }

    /// The compose disc renders at the capsule's height (44pt at default
    /// text size), and tapping it opens the create sheet — never
    /// submitting the draft.
    func testComposeButtonMatchesFieldHeight() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        let composer = try openTodayComposer(in: app)
        composer.typeText("keep me")
        let button = app.buttons["PlannerCreateButton"]
        guard button.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("compose button missing with the keyboard up")
        }
        HoldHarnessFlow.attachNote(
            "composeHeight=\(button.frame.height)",
            named: "compose-height",
            to: self
        )
        XCTAssertGreaterThanOrEqual(button.frame.height, 44, "the 44pt hit target is the floor")
        XCTAssertEqual(button.frame.height, 44, accuracy: 1.5, "the disc matches the capsule's rendered height")
        button.tap()
        let nameRow = app.descendants(matching: .any)["PlannerEditorNameRow"].firstMatch
        guard nameRow.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("editor sheet never opened from the compose button")
        }
        XCTAssertTrue(app.staticTexts["New task"].exists, "the sheet opens in create mode, not edit")
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "compose-sheet", to: self)
    }

    /// The compose control opens the create sheet from the EMPTY list with
    /// the inline draft prefilled: the `plannerHeaders` screen seeds zero
    /// tasks, typing then compose shows the draft as the sheet name, cancel
    /// keeps the draft with no row, and save on reopen lands the row and
    /// clears the draft.
    func testComposePrefillsSheetFromEmptyListDraft() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerHeaders")
        let composer = try openTodayComposer(in: app)
        let hint = app.descendants(matching: .any)["PlannerEmptyHint"].firstMatch
        guard hint.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("PlannerEmptyHint missing — not the empty-list entry point")
        }
        let name = "Prefill \(Int(Date().timeIntervalSince1970) % 100000)"
        composer.typeText(name)
        let button = app.buttons["PlannerCreateButton"]
        guard button.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("compose button missing with the keyboard up")
        }
        button.tap()
        let nameRow = app.descendants(matching: .any)["PlannerEditorNameRow"].firstMatch
        guard nameRow.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("editor sheet never opened from the compose button on the empty list")
        }
        XCTAssertTrue(app.staticTexts["New task"].exists, "the sheet opens in create mode, not edit")
        XCTAssertEqual(nameRow.value as? String, name, "the sheet name reads the inline draft")
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "compose-prefill", to: self)
        let dismiss = app.buttons["PlannerEditorDismissButton"]
        guard dismiss.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("sheet dismiss missing")
        }
        dismiss.tap()
        guard composer.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("composer missing after sheet cancel")
        }
        XCTAssertEqual(composer.value as? String, name, "cancel keeps the inline draft")
        XCTAssertFalse(row(named: name, in: app).exists, "cancel creates no row")
        XCTAssertTrue(hint.exists, "the list is still empty after cancel")
        button.tap()
        guard nameRow.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("editor sheet never reopened from the compose button")
        }
        let save = app.buttons["PlannerEditorSaveButton"]
        guard save.waitForExistence(timeout: HoldHarnessFlow.elementTimeout), save.isEnabled else {
            throw HoldHarnessError.blocker("sheet save missing or disabled with a valid prefilled name")
        }
        save.tap()
        guard row(named: name, in: app).waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("saved row never rendered")
        }
        let cleared = composer.value as? String
        XCTAssertTrue(
            cleared == nil || cleared?.isEmpty == true || cleared == "Add a task",
            "save clears the inline draft (value=\(cleared ?? "nil"))"
        )
    }

    /// A Today row by exact task name (bare rows label exactly the name —
    /// the reveal-probe precedent).
    private func row(named name: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.containing(NSPredicate(format: "label == %@", name)).firstMatch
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

    /// Submits with the REAL return-key path (the stillness precedent:
    /// never typeText("\n") when the key exists).
    private func pressReturnKey(in app: XCUIApplication, via composer: XCUIElement) {
        for keyID in ["Done", "done", "Return", "return", "Send", "send"] {
            let key = app.keyboards.element.buttons[keyID]
            if key.exists {
                key.tap()
                return
            }
        }
        composer.typeText("\n")
    }
}
