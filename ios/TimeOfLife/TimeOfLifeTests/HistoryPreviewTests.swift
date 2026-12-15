import Testing
import Foundation
@testable import TimeOfLife

/// Pins the History long-press notes preview content
/// (show-history-notes-in-preview change, history-entry-list spec): the
/// preview shows the pressed entry's own saved notes from the beginning
/// with line breaks preserved, and shows nothing extra for blank notes.
/// The native menu presentation itself is covered by the manual simulator
/// checklist in `docs/manual-testing.md`.
@MainActor
@Suite("History notes preview")
struct HistoryPreviewTests {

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

    @Test("Preview shows notes only for non-blank notes")
    func previewEligibility() {
        #expect(HistoryContextPreview.showsNotes(for: entry(notes: "")) == false)
        #expect(HistoryContextPreview.showsNotes(for: entry(notes: "   ")) == false)
        #expect(HistoryContextPreview.showsNotes(for: entry(notes: "\n  \n")) == false)
        #expect(HistoryContextPreview.showsNotes(for: entry(notes: "leg day")) == true)
    }

    @Test("Preview uses the full saved notes from the beginning")
    func previewNotesIsFullText() {
        let full = "line one\nline two with  double  spaces\nline three"
        #expect(HistoryContextPreview.notesText(for: entry(notes: full)) == full)
    }

    @Test("Preview has no notes text for blank notes")
    func previewBlankHasNoNotesText() {
        #expect(HistoryContextPreview.notesText(for: entry(notes: "")) == nil)
        #expect(HistoryContextPreview.notesText(for: entry(notes: "   ")) == nil)
    }

    @Test("Preview notes are per entry")
    func previewNotesArePerEntry() {
        let first = entry(id: "e1", name: "Same", notes: "first notes")
        let second = entry(id: "e2", name: "Same", notes: "second notes")
        #expect(HistoryContextPreview.notesText(for: first) == "first notes")
        #expect(HistoryContextPreview.notesText(for: second) == "second notes")
    }
}
