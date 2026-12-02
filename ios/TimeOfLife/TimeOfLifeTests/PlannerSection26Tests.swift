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
/// the tests pin the `PlannerComposerMetrics` helpers; the Hold
/// compose-height and even-gaps probes prove the pixels.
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
        #expect(row.contains(".font(.title3.weight(.semibold))"), "the compose glyph is the §27 title3 semibold in the height-matched disc")
    }

    @Test("the composer field keeps its single-line height (issue #269.1)")
    func composerFieldKeepsSingleLine() throws {
        // SwiftUI layout is not unit-testable — this pins the structural
        // consumption (the `fieldCapsule` precedent): the representable
        // keeps its intrinsic single-line height instead of stretching to
        // fill, so the capsule height depends only on font/Dynamic Type
        // (with the `FieldCard` floor), never on text length. The Hold
        // cluster probes prove the pixels.
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(
            row.contains(".fixedSize(horizontal: false, vertical: true)"),
            "the composer field keeps its ideal vertical size — long text scrolls inside instead of growing the capsule"
        )
        let field = try featureSource(named: "PlannerComposerField.swift")
        #expect(
            field.contains("setContentHuggingPriority(.required, for: .vertical)"),
            "the UIKit-side vertical hugging pin stays (stretch to fill swallowed taps below the composer)"
        )
        #expect(
            field.contains("setContentCompressionResistancePriority(.required, for: .vertical)"),
            "the UIKit-side vertical compression pin stays"
        )
        #expect(
            field.contains("maximumNumberOfLines = 1"),
            "the text container locks a single laid-out line — long text scrolls instead of growing the capsule"
        )
    }

    @Test("the composer field owns a discrete down-pan dismiss (issue #269.4)")
    func composerSwipeDismissWiring() throws {
        // The raw-touch fallback alone never fires (the loupe claims the
        // touch, ending the sequence in `touchesCancelled`), and a
        // velocity-gated swipe only fires on fast flicks (the 1-in-5
        // finding) — so the field must own a translation-gated pan
        // recognizer, proven end to end by the Hold probes. Pinned
        // structurally here.
        let field = try featureSource(named: "PlannerComposerField.swift")
        #expect(field.contains("UIPanGestureRecognizer"), "the field owns a pan recognizer, not touches or a swipe alone")
        #expect(field.contains("maximumNumberOfTouches = 1"), "the pan tracks a single finger")
        #expect(
            field.contains("cancelsTouchesInView = false"),
            "the recognizer never claims touches — caret placement and selection survive"
        )
        #expect(
            field.contains("handlePan"),
            "the recognizer funnels into the discrete dismiss handler"
        )
        #expect(
            field.contains("shouldRecognizeSimultaneouslyWith"),
            "the pan coexists with the text system's own recognizers"
        )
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
