import Testing
import Foundation
@testable import TimeOfLife

/// Pins the History context-menu delete + icons (show-history-notes-in-preview
/// change, history-entry-list spec): Delete is always offered alongside the
/// copy actions with a trash icon, copy items carry their own icons, and
/// confirming removes the entry through the existing durable undo path.
/// The system menu/alert presentation itself is covered by the manual
/// simulator checklist in `docs/manual-testing.md`.
@MainActor
@Suite("History context-menu delete")
struct HistoryDeleteTests {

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

    private func store() throws -> LocalStore {
        try LocalStore(url: URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "u1")))
    }

    @Test("Delete is always offered last, whatever the notes hold")
    func deleteIsAlwaysOfferedLast() {
        #expect(HistoryCopyActions.actions(for: entry(notes: "")) == [.copyName, .deleteEntry])
        #expect(HistoryCopyActions.actions(for: entry(notes: "   ")) == [.copyName, .deleteEntry])
        #expect(
            HistoryCopyActions.actions(for: entry(notes: "leg day"))
                == [.copyName, .copyNotes, .deleteEntry]
        )
    }

    @Test("Every menu item carries its icon")
    func menuItemsCarryIcons() {
        #expect(HistoryCopyActions.iconName(for: .copyName) == "doc.on.doc")
        #expect(HistoryCopyActions.iconName(for: .copyNotes) == "note.text")
        #expect(HistoryCopyActions.iconName(for: .deleteEntry) == "trash")
    }

    @Test("Delete removes the entry through the durable undo buffer")
    func deleteRemovesEntryThroughUndoBuffer() async throws {
        let store = try store()
        let source = entry(id: "e-del", name: "Doomed", notes: "keep me")
        try await store.createEntry(source)
        let outcome = try await store.deleteEntryUndoable(id: source.id)
        guard case .deleted = outcome else {
            Issue.record("expected .deleted, got \(outcome)")
            return
        }
        #expect(try await store.entry(id: source.id) == nil)
        guard let row = try await store.undoBufferMostRecent() else {
            Issue.record("expected a buffered deletion row")
            return
        }
        let restored = try await store.undoEntryDeletion(bufferID: row.id)
        #expect(restored?.id == source.id)
        #expect(try await store.entry(id: source.id)?.activityText == "Doomed")
    }
}
