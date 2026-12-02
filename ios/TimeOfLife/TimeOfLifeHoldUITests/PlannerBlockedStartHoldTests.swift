import XCTest

/// Day-planner §20 probe (TimeOfLife-HoldHarness scheme — opt-in only,
/// never CI): the blocked-Start error mounts for a BARE seed task (no
/// categories, no notes) while another run is active. The pre-fix error
/// lived inside the chips/notes gate, so bare rows showed the reject
/// haptic with no message. The oracle is the AX tree (the identifier +
/// the localized copy), including disappearance while Today stays open.
final class PlannerBlockedStartHoldTests: XCTestCase {
    func testBlockedStartErrorMountsForBareTask() throws {
        continueAfterFailure = false
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        try openToday(in: app)
        // Start the first bare seed: the run links and pops to Track.
        let alphaID = try rowID(label: "Warm Alpha", in: app)
        app.buttons["PlannerStart-\(alphaID)"].tap()
        // Back to Today with the run active.
        let progress = app.buttons["PlannerProgressControl"]
        guard progress.waitForExistence(timeout: HoldHarnessFlow.shellSettleTimeout) else {
            throw HoldHarnessError.blocker("PlannerProgressControl missing after the linked Start")
        }
        progress.tap()
        // Start the second bare seed: blocked in place, error mounts.
        let betaID = try rowID(label: "Warm Beta", in: app)
        app.buttons["PlannerStart-\(betaID)"].tap()
        let error = app.descendants(matching: .any)["PlannerBlockedStartError"]
        guard error.waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "blocked-start-missing", to: self)
            throw HoldHarnessError.blocker("PlannerBlockedStartError missing for the bare task under an active run")
        }
        HoldHarnessFlow.attach(XCUIScreen.main.screenshot(), named: "blocked-start", to: self)
        XCTAssertEqual(
            error.label, "Stop the timer first.",
            "the blocked error carries the reason (label=\(error.label))"
        )
        XCTAssertTrue(error.waitForNonExistence(timeout: 6), "blocked Start error lingered")
        XCTAssertTrue(app.buttons["PlannerStart-\(betaID)"].exists)
    }

    @MainActor
    func testRunningDeleteErrorExpiresWithoutClosingEditor() throws {
        let app = HoldHarnessFlow.launchApp(screen: "plannerWarm")
        try openToday(in: app)
        let alphaID = try rowID(label: "Warm Alpha", in: app)
        app.buttons["PlannerStart-\(alphaID)"].tap()
        try openToday(in: app)
        app.buttons["PlannerName-\(alphaID)"].tap()
        let delete = app.buttons["PlannerEditorDeleteButton"]
        XCTAssertTrue(delete.waitForExistence(timeout: HoldHarnessFlow.elementTimeout))
        delete.tap()

        let error = app.staticTexts["PlannerEditorDeleteError"]
        // Bounded mount wait (not an immediate `exists`): the delete tap
        // returns before the async delete round-trip + SwiftUI insert
        // mount the error, so an immediate read races the mount green.
        XCTAssertTrue(
            error.waitForExistence(timeout: HoldHarnessFlow.elementTimeout),
            "running delete error never mounted"
        )
        XCTAssertTrue(error.waitForNonExistence(timeout: 6), "running delete error lingered")
        XCTAssertTrue(delete.exists, "running delete closed the editor")
    }

    private func openToday(in app: XCUIApplication) throws {
        let progress = app.buttons["PlannerProgressControl"]
        guard progress.waitForExistence(timeout: HoldHarnessFlow.shellSettleTimeout) else {
            throw HoldHarnessError.blocker("PlannerProgressControl missing on Track; cannot open Today")
        }
        progress.tap()
        guard app.descendants(matching: .any)["PlannerTaskList"].waitForExistence(timeout: HoldHarnessFlow.elementTimeout) else {
            throw HoldHarnessError.blocker("PlannerTaskList missing on Today")
        }
    }

    private func rowID(label: String, in app: XCUIApplication) throws -> String {
        let prefix = "PlannerName-"
        let deadline = Date().addingTimeInterval(HoldHarnessFlow.elementTimeout)
        while Date() < deadline {
            let rows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", prefix))
            for index in 0..<rows.count {
                let element = rows.element(boundBy: index)
                if element.exists, element.label == label, element.identifier.hasPrefix(prefix) {
                    return String(element.identifier.dropFirst(prefix.count))
                }
            }
            Thread.sleep(forTimeInterval: 0.2)
        }
        throw HoldHarnessError.blocker("no row with label \(label)")
    }
}
