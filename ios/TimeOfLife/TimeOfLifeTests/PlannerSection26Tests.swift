import Testing
import Foundation
import SwiftUI
@testable import TimeOfLife

/// Day-planner §26: iMessage composer metrics — the entry cluster reads
/// like iMessage against the owner reference (compact circular create
/// button, true capsule field, even insets): the capsule radius is half
/// the field height at any Dynamic Type size, the create visual is
/// iMessage-size inside its 44pt target, and the cluster's outer edges
/// align with the row content edges by shared token (never a hardcoded
/// indent). SwiftUI rendering is not unit-testable — the tests pin the
/// `PlannerComposerMetrics` helpers and the structural consumption (the
/// §25 `entryClusterChrome` precedent).
@MainActor
@Suite("Planner section 26 (iMessage composer metrics)")
struct PlannerSection26Tests {
    // MARK: - Metric helpers (pure, Theme-token-measured)

    @Test("the create visual is compact inside the 44pt target")
    func createButtonGeometry() {
        #expect(PlannerComposerMetrics.createVisualDiameter == Theme.minTapArea - 2 * Theme.spacingSmall)
        #expect(PlannerComposerMetrics.createVisualDiameter < Theme.minTapArea)
        #expect(PlannerComposerMetrics.createVisualDiameter > Theme.spacingSmall)
    }

    @Test("the cluster and the rows share one outer inset token")
    func sharedOuterInset() {
        #expect(PlannerComposerMetrics.outerInset == Theme.spacingMedium)
        #expect(PlannerComposerMetrics.interItemSpacing == Theme.spacingSmall)
    }

    // MARK: - Structural pins

    @Test("the field chrome is a true capsule, never a fixed-radius box")
    func fieldCapsule() throws {
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(row.contains("FieldCard(shape: Capsule())"), "the composer card takes the capsule chrome (§26.1)")
        #expect(row.contains("plannerGlass(Capsule())"), "the glass surface follows the capsule (§26.1)")
        #expect(!row.contains("cornerRadius"), "no fixed-radius corners survive in the composer (§26.1)")
    }

    @Test("the create button keeps a 44pt target around the compact visual")
    func createTarget() throws {
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(row.contains("PlannerComposerMetrics.createVisualDiameter"), "the visual reads the shared metric (§26.1)")
        #expect(row.contains("minWidth: Theme.minTapArea"), "the 44pt target survives (§26.1)")
        #expect(row.contains("minHeight: Theme.minTapArea"), "the 44pt target survives (§26.1)")
        #expect(row.contains("in: Circle()"), "the visual stays a compact circle (§26.1)")
        #expect(!row.contains(".font(.title3)"), "the oversized glyph is gone (§26.1)")
    }

    @Test("rows and the cluster share the outer inset by construction")
    func sharedInsets() throws {
        let view = try featureSource(named: "PlannerView.swift")
        #expect(view.contains("listRowInsets"), "the rows take explicit insets (§26.1)")
        #expect(view.contains("PlannerComposerMetrics.outerInset"), "rows and cluster share one token (§26.1)")
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(row.contains("PlannerComposerMetrics.outerInset"), "the cluster reads the shared token (§26.1)")
        #expect(row.contains("PlannerComposerMetrics.interItemSpacing"), "one breathing token between button and field (§26.1)")
    }

    // MARK: - Helpers

    /// Reads a view source file for the structural tripwires (the §18
    /// precedent): resolved from this file's own path, so a move of any
    /// file fails loudly instead of passing vacuously.
    private func featureSource(named file: String) throws -> String {
        let testsDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let url = testsDir
            .deletingLastPathComponent()
            .appendingPathComponent("TimeOfLife/Features/Planner/Views/\(file)")
        return try String(contentsOf: url, encoding: .utf8)
    }
}
