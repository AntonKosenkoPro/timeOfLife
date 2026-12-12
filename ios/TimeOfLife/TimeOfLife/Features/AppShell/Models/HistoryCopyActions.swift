import Foundation

/// Copy-only History row commands (history-entry-list spec,
/// add-history-copy-actions change). Pure payload mapping for the native
/// row context menu: no pasteboard access here, so the mapping stays
/// unit-testable — the view writes the returned string to
/// `UIPasteboard.general` only on explicit command.
///
/// The notes-eligibility rule mirrors `HistoryViewModel.hasNotes(for:)`
/// (trimmed non-empty); both must stay in sync.
enum HistoryCopyActions {
    /// The single-field copy commands a History row offers.
    enum Action: Equatable, Hashable, Sendable {
        case copyName
        case copyNotes
    }

    /// Whether the entry offers a notes command: true only when notes
    /// carry non-whitespace text (whitespace-only counts as empty).
    static func canCopyNotes(for entry: TimeEntry) -> Bool {
        !entry.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// The commands for the pressed row: always Copy name, plus Copy
    /// notes when the entry carries non-blank notes.
    static func actions(for entry: TimeEntry) -> [Action] {
        canCopyNotes(for: entry) ? [.copyName, .copyNotes] : [.copyName]
    }

    /// The exact stored field the command copies: the entry's own name
    /// verbatim (case preserved), or the full stored notes with
    /// whitespace and line breaks intact (never the display excerpt).
    static func text(for action: Action, entry: TimeEntry) -> String {
        switch action {
        case .copyName: entry.activityText
        case .copyNotes: entry.notes
        }
    }
}
