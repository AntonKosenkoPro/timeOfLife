import Testing
import Foundation
import SwiftUI
@testable import TimeOfLife

/// Day-planner §27: composer-cluster polish against the owner screenshots —
/// even vertical gaps (list→chips, chips→field, field→keyboard, No-match
/// included), a neutral create disc with a contrasting adaptive plus, a
/// Mail-style bright clear glyph near the capsule cap, and a submit scroll
/// that rides the insertion animation with no fixed delay. SwiftUI
/// rendering is not unit-testable — the tests pin the shared tokens and
/// the structural consumption (the §26 `PlannerSection26Tests` precedent).
@MainActor
@Suite("Planner section 27 (composer cluster polish)")
struct PlannerSection27Tests {
    // MARK: - Even vertical gaps

    @Test("one breathing token sets every vertical gap in the cluster")
    func sharedVerticalGap() throws {
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(row.contains("static var verticalGap"), "the gap is a shared metric (§27)")
        #expect(
            PlannerComposerMetrics.verticalGap == Theme.spacingSmall,
            "the shared gap is one breathing token (§27)"
        )
    }

    @Test("the chips line breathes above and never double-pads below")
    func chipsGapStructure() throws {
        let view = try featureSource(named: "PlannerView.swift")
        #expect(
            view.contains(".padding(.top, PlannerComposerMetrics.verticalGap)"),
            "the chips strip breathes below the list instead of touching its separator (§27)"
        )
        #expect(
            !view.contains(".padding(.bottom, Theme.spacingSmall)"),
            "no double padding under the chips — the composer top supplies the lower half (§27)"
        )
    }

    @Test("the composer keeps its own vertical breathing room")
    func composerGapStructure() throws {
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(
            row.contains(".padding(.vertical, PlannerComposerMetrics.verticalGap)"),
            "field→keyboard and chips→field share the one gap by construction (§27)"
        )
    }

    @Test("the no-match placeholder holds the same row height")
    func noMatchHoldsRowHeight() throws {
        let view = try featureSource(named: "PlannerView.swift")
        #expect(view.contains("PlannerChipsNoMatch"), "the placeholder exists (§11.3)")
        #expect(
            view.contains(".padding(.vertical, 12)"),
            "placeholder and chips share text metrics so gaps never shift (§27)"
        )
    }

    // MARK: - Neutral create disc, contrasting adaptive plus

    @Test("the create disc is neutral glass, the plus carries the action color")
    func neutralCreateDisc() throws {
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(
            row.contains(".background(Theme.backgroundSecondary, in: Circle())"),
            "the disc matches the field surface (§27)"
        )
        #expect(
            row.contains(".foregroundStyle(Theme.accentPrimary)"),
            "the plus contrasts adaptively on the neutral disc (§27)"
        )
        #expect(
            !row.contains(".background(Theme.accentPrimary, in: Circle())"),
            "the blue disc is gone (§27)"
        )
    }

    @Test("the neutral disc keeps the field hairline and the compact target")
    func neutralDiscChrome() throws {
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(row.contains("Circle().stroke(Theme.hairline"), "the disc matches the field chrome (§27)")
        #expect(
            row.contains("PlannerComposerMetrics.createVisualDiameter"),
            "the compact visual survives (§26.1)"
        )
        #expect(row.contains("minWidth: Theme.minTapArea"), "the 44pt target survives (§26.1)")
    }

    // MARK: - Mail-style clear glyph

    @Test("the composer clear is bright and sits near the capsule cap")
    func composerClearProminent() throws {
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(row.contains("prominent: true"), "the composer takes the prominent clear (§27)")
        let button = try coreSource(named: "ClearTextButton.swift")
        #expect(button.contains("prominent"), "the Mail-style variant exists (§27)")
    }

    // MARK: - Same-animation submit scroll, settled focus scroll

    @Test("the submit scroll rides the insertion animation with no fixed delay")
    func submitScrollImmediate() throws {
        let view = try featureSource(named: "PlannerView.swift")
        #expect(
            view.contains("scrollImmediatelyTo(taskID, with: proxy)"),
            "the submit path scrolls without the settle delay (§27)"
        )
        #expect(
            view.contains("DispatchQueue.main.async {"),
            "the reveal defers one tick for layout, never a fixed pause (§27)"
        )
    }

    @Test("the keyboard-open scroll keeps its settle")
    func focusScrollPreserved() throws {
        let view = try featureSource(named: "PlannerView.swift")
        #expect(
            view.contains("after delay: TimeInterval = 1.0"),
            "the mount/focus settle survives — only the submit path goes immediate (§27)"
        )
        #expect(
            view.contains("keyboardDidShowNotification"),
            "the DidShow trigger for the keyboard-open scroll survives (§27)"
        )
        #expect(
            view.contains("scrollTo(vm.snapshot.tasks.last?.id, with: proxy, after: 0)"),
            "the DidShow immediate trigger survives (§27)"
        )
    }

    // MARK: - Helpers

    /// Reads a planner view source file for the structural tripwires (the
    /// §18 precedent): resolved from this file's own path, so a move of any
    /// file fails loudly instead of passing vacuously.
    private func featureSource(named file: String) throws -> String {
        let testsDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let url = testsDir
            .deletingLastPathComponent()
            .appendingPathComponent("TimeOfLife/Features/Planner/Views/\(file)")
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// Reads a shared component source file (same tripwire precedent, Core
    /// design-system path).
    private func coreSource(named file: String) throws -> String {
        let testsDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let url = testsDir
            .deletingLastPathComponent()
            .appendingPathComponent("TimeOfLife/Core/Design/Components/\(file)")
        return try String(contentsOf: url, encoding: .utf8)
    }
}
