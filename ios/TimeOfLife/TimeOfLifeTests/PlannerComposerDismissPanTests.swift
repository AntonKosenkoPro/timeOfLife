import Testing
@testable import TimeOfLife

/// Day-planner dismiss-pan selection guard (AI-review finding #2): the
/// pan's ignore verdict — dismiss proceeds only when the selection
/// snapshot at pan begin still matches at pan end — pinned without a
/// keyboard (the `isDownwardDismissDrag` / `shouldResignOnReturn`
/// precedent). The gesture-level proof (selection drag keeps the
/// keyboard, quick pull still dismisses) lives in the Hold harness
/// (`PlannerSelectionDragReproTests`, opt-in, never CI).
@MainActor
@Suite("Planner composer dismiss-pan selection guard")
struct PlannerComposerDismissPanTests {
    @Test("an unmoved selection proceeds to the dismiss verdict")
    func unchangedSelectionProceeds() {
        #expect(PlannerComposerField.Coordinator.selectionMatches((4, 4), (4, 4)))
        #expect(PlannerComposerField.Coordinator.selectionMatches((2, 7), (2, 7)))
        #expect(PlannerComposerField.Coordinator.selectionMatches(nil, nil))
    }

    @Test("a selection moved mid-pan is ignored")
    func movedSelectionIgnored() {
        // Word-select during the hold, then extended by the drag.
        #expect(!PlannerComposerField.Coordinator.selectionMatches((4, 4), (4, 9)))
        // Collapsed caret shifted by the drag (kept for completeness —
        // any motion voids the snapshot).
        #expect(!PlannerComposerField.Coordinator.selectionMatches((4, 4), (9, 9)))
        // Range appearing or vanishing mid-pan.
        #expect(!PlannerComposerField.Coordinator.selectionMatches(nil, (4, 9)))
        #expect(!PlannerComposerField.Coordinator.selectionMatches((4, 9), nil))
    }
}
