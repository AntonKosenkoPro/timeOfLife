import Foundation

/// History row menu commands (history-entry-list spec,
/// show-history-notes-in-preview change). Pure menu composition for the
/// native row context menu: no pasteboard or database access here, so the
/// mapping stays unit-testable — the view writes to `UIPasteboard.general`
/// only on explicit copy, and routes Delete through the existing
/// `deleteEntryUndoable` undo path only after alert confirmation.
///
/// The notes-eligibility rule mirrors `HistoryViewModel.hasNotes(for:)`
/// (trimmed non-empty); both must stay in sync.
enum HistoryCopyActions {
    /// The commands a History row offers: the single-field copy commands
    /// plus the always-offered destructive delete.
    enum Action: Equatable, Hashable, Sendable {
        case copyName
        case copyNotes
        case deleteEntry
    }

    /// Whether the entry offers a notes command: true only when notes
    /// carry non-whitespace text (whitespace-only counts as empty).
    static func canCopyNotes(for entry: TimeEntry) -> Bool {
        !entry.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// The commands for the pressed row: always Copy name, plus Copy
    /// notes when the entry carries non-blank notes, plus always Delete
    /// (destructive, guarded by the confirmation alert) last.
    static func actions(for entry: TimeEntry) -> [Action] {
        (canCopyNotes(for: entry) ? [.copyName, .copyNotes] : [.copyName]) + [.deleteEntry]
    }

    /// The SF Symbol each menu command carries: a document for the name,
    /// a notes glyph for the notes, a trash can for the destructive delete.
    static func iconName(for action: Action) -> String {
        switch action {
        case .copyName: "doc.on.doc"
        case .copyNotes: "note.text"
        case .deleteEntry: "trash"
        }
    }

    /// The exact stored field the copy command copies: the entry's own name
    /// verbatim (case preserved), or the full stored notes with
    /// whitespace and line breaks intact (never the display excerpt).
    /// Delete never uses this path — it presents the confirmation alert
    /// and routes through `deleteEntryUndoable` instead.
    static func text(for action: Action, entry: TimeEntry) -> String {
        switch action {
        case .copyName: entry.activityText
        case .copyNotes: entry.notes
        case .deleteEntry: ""
        }
    }
}
