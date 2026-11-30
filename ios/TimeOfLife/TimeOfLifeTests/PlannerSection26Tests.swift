import Testing
import Foundation
import SwiftUI
@testable import TimeOfLife

/// Day-planner §26: iMessage composer metrics — the entry cluster reads
/// like iMessage against the owner reference (true capsule field, even
/// insets; the compose disc went full capsule height in §27): the capsule
/// radius is half the field height at any Dynamic Type size, and the
/// cluster's outer edges align with the row content edges by shared token
/// (never a hardcoded indent). SwiftUI rendering is not unit-testable —
/// the tests pin the `PlannerComposerMetrics` helpers and the structural
/// consumption (the §25 `entryClusterChrome` precedent).
@MainActor
@Suite("Planner section 26 (iMessage composer metrics)")
struct PlannerSection26Tests {
    // MARK: - Metric helpers (pure, Theme-token-measured)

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

    @Test("the compose button matches the capsule with a 44pt target")
    func createTarget() throws {
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(row.contains("square.and.pencil"), "the compose glyph replaces the submit-implying plus (§27)")
        #expect(row.contains("max(Theme.minTapArea, cardHeight)"), "the disc tracks the capsule's rendered height (§27)")
        #expect(row.contains("L10n.plannerCreateTitle"), "VoiceOver names the compose intent, not the inline submit (§27)")
        #expect(row.contains("in: Circle()"), "the disc stays a circle (§27)")
        #expect(row.contains("minWidth: Theme.minTapArea"), "the 44pt target survives (§27)")
        #expect(row.contains("minHeight: Theme.minTapArea"), "the 44pt target survives (§27)")
        #expect(!row.contains("createVisualDiameter"), "the fixed compact visual is gone (§27)")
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
