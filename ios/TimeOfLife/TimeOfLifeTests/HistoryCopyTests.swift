import Testing
import Foundation
@testable import TimeOfLife

/// Pins the History copy-only menu payload mapping
/// (add-history-copy-actions change, history-entry-list spec): the menu
/// offers Copy name always and Copy notes only for non-blank notes, and
/// each command copies the exact stored field — the name verbatim, the
/// full notes with whitespace and line breaks intact (never the
/// whitespace-collapsed search excerpt). The system menu and pasteboard
/// write themselves are not unit-assertable, so these tests pin the
/// helpers the view consumes; the menu presentation is covered by the
/// manual simulator checklist in `docs/manual-testing.md`.
@Suite("History copy actions")
struct HistoryCopyTests {

    private func entry(
        id: String = "e1",
        name: String = "Morning Gym",
        notes: String = ""
    ) -> TimeEntry {
        TimeEntry(
            id: id,
            activityText: name,
            startedAt: Date(timeIntervalSinceNow: -3_600),
            endedAt: Date(),
            durationSeconds: 3_600,
            notes: notes
        )
    }

    @Test("Copy name is always offered, Copy notes only for non-blank notes")
    func menuEligibility() {
        #expect(HistoryCopyActions.actions(for: entry(notes: "")) == [.copyName])
        #expect(HistoryCopyActions.actions(for: entry(notes: "   ")) == [.copyName])
        #expect(HistoryCopyActions.actions(for: entry(notes: "\n  \n")) == [.copyName])
        #expect(
            HistoryCopyActions.actions(for: entry(notes: "leg day")) == [.copyName, .copyNotes]
        )
        #expect(
            HistoryCopyActions.actions(for: entry(notes: "  padded  ")) == [.copyName, .copyNotes]
        )
    }

    @Test("notes eligibility mirrors the row indicator rule")
    func notesEligibilityMatchesHasNotes() {
        for notes in ["", "   ", "\n  \n", "leg day", "  padded  "] {
            let flagged = HistoryCopyActions.canCopyNotes(for: entry(notes: notes))
            let indicator = !notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            #expect(flagged == indicator, "notes: \(notes.debugDescription)")
        }
    }

    @Test("Copy name copies the exact stored name, casing preserved")
    func copyNameIsVerbatim() {
        let source = entry(name: "Morning GYM")
        #expect(HistoryCopyActions.text(for: .copyName, entry: source) == "Morning GYM")
    }

    @Test("Copy notes copies the full stored notes, not the excerpt")
    func copyNotesIsFullText() {
        let full = "line one\nline two with  double  spaces\nline three"
        let source = entry(notes: full)
        #expect(HistoryCopyActions.text(for: .copyNotes, entry: source) == full)
    }

    @Test("commands act on the pressed row when several rows exist")
    func commandsArePerRow() {
        let first = entry(id: "e1", name: "First", notes: "first notes")
        let second = entry(id: "e2", name: "Second", notes: "")
        #expect(HistoryCopyActions.text(for: .copyName, entry: second) == "Second")
        #expect(HistoryCopyActions.actions(for: second) == [.copyName])
        #expect(HistoryCopyActions.text(for: .copyNotes, entry: first) == "first notes")
    }
}
