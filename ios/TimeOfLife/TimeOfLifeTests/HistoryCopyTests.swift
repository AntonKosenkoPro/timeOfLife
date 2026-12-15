import Testing
import Foundation
@testable import TimeOfLife

/// Pins the History row menu payload mapping
/// (add-history-copy-actions + show-history-notes-in-preview changes,
/// history-entry-list spec): the menu offers Copy name always, Copy notes
/// only for non-blank notes, and Delete always last; each copy command
/// copies the exact stored field — the name verbatim, the full notes with
/// whitespace and line breaks intact (never the whitespace-collapsed search
/// excerpt). The system menu, alert, and pasteboard writes themselves are
/// not unit-assertable, so these tests pin the helpers the view consumes;
/// the menu presentation is covered by the manual simulator checklist in
/// `docs/manual-testing.md`.
@MainActor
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

    @Test("Copy name is always offered, Copy notes only for non-blank notes, Delete always last")
    func menuEligibility() {
        #expect(HistoryCopyActions.actions(for: entry(notes: "")) == [.copyName, .deleteEntry])
        #expect(HistoryCopyActions.actions(for: entry(notes: "   ")) == [.copyName, .deleteEntry])
        #expect(HistoryCopyActions.actions(for: entry(notes: "\n  \n")) == [.copyName, .deleteEntry])
        #expect(
            HistoryCopyActions.actions(for: entry(notes: "leg day")) == [.copyName, .copyNotes, .deleteEntry]
        )
        #expect(
            HistoryCopyActions.actions(for: entry(notes: "  padded  ")) == [.copyName, .copyNotes, .deleteEntry]
        )
    }

    @Test("menu eligibility matches the row indicator rule")
    func menuEligibilityMatchesIndicator() throws {
        let store = try LocalStore(url: URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "u1")))
        let vm = HistoryViewModel(store: store, undoBuffer: UndoBufferStore(store: store))
        for notes in ["", "   ", "\n  \n", "leg day", "  padded  "] {
            let source = entry(notes: notes)
            #expect(
                HistoryCopyActions.canCopyNotes(for: source) == vm.hasNotes(for: source),
                "notes: \(notes.debugDescription)"
            )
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

    @Test("payload mapping is per entry")
    func payloadMappingIsPerEntry() {
        let first = entry(id: "e1", name: "First", notes: "first notes")
        let second = entry(id: "e2", name: "Second", notes: "")
        #expect(HistoryCopyActions.text(for: .copyName, entry: second) == "Second")
        #expect(HistoryCopyActions.actions(for: second) == [.copyName, .deleteEntry])
        #expect(HistoryCopyActions.text(for: .copyNotes, entry: first) == "first notes")
    }
}
