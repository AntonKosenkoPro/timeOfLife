import SwiftUI

/// Custom long-press preview for History rows that carry notes
/// (show-history-notes-in-preview change, history-entry-list spec).
/// Read-only: shows the pressed entry's own summary followed by its saved
/// notes from the beginning with line breaks preserved. Long notes are
/// bounded display-only with tail truncation; copying still uses the full
/// stored text via `HistoryCopyActions`.
struct HistoryContextPreview: View {
    let entry: TimeEntry
    let icon: String
    let categoryNames: String
    let timeframeText: String
    let durationText: String

    @Environment(\.dynamicTypeSize)
    private var dynamicTypeSize

    /// Whether the entry shows a notes section: same trimmed rule as the
    /// row indicator and the copy menu, so all three stay in sync.
    static func showsNotes(for entry: TimeEntry) -> Bool {
        HistoryCopyActions.canCopyNotes(for: entry)
    }

    /// The full saved notes for the preview, or nil when blank. Truncation
    /// is display-only in `body`; this stays complete so the preview starts
    /// at the beginning of the note rather than at a search match.
    static func notesText(for entry: TimeEntry) -> String? {
        showsNotes(for: entry) ? entry.notes : nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacingSmall) {
            HStack(alignment: .top, spacing: EntryRow.columnSpacing) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: EntryRow.iconColumnWidth)
                    .padding(.top, EntryRow.iconTopAdjustment)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(entry.activityText)
                            .font(.headline)
                            .foregroundStyle(Theme.textPrimary)
                        Spacer(minLength: Theme.spacingSmall)
                        Text(durationText)
                            .font(.headline)
                            .foregroundStyle(Theme.textPrimary)
                            .monospacedDigit()
                    }
                    HStack(alignment: .firstTextBaseline) {
                        Text(categoryNames)
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                        Spacer(minLength: Theme.spacingSmall)
                        Text(timeframeText)
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                            .monospacedDigit()
                    }
                }
            }
            if let notes = Self.notesText(for: entry) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.spacingExtraSmall) {
                    Image(systemName: "note.text")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                    Text(L10n.historySearchNotesLabel.text)
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
                Text(notes)
                    .font(.body)
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.leading)
                    // Bounded display-only truncation: full text stays in
                    // the entry and in Copy notes; relax the cap for very
                    // large Dynamic Type so content stays reachable instead
                    // of shrinking the text — always finite so overlong
                    // notes still end with an ellipsis.
                    .lineLimit(dynamicTypeSize >= .xxLarge ? 12 : 4)
                    .truncationMode(.tail)
            }
        }
        .padding(Theme.spacingMedium)
        .background(Theme.backgroundPrimary)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
    }
}

#if DEBUG
#Preview("History preview with notes") {
    HistoryContextPreview(
        entry: TimeEntry(
            id: "e1",
            activityText: "Morning Gym",
            startedAt: Date(timeIntervalSinceNow: -3_600),
            endedAt: Date(),
            durationSeconds: 3_600,
            notes: "line one\nline two with  double  spaces\nline three"
        ),
        icon: "figure.run",
        categoryNames: "Health, Morning",
        timeframeText: "14:00 – 15:00",
        durationText: "1h"
    )
    .padding(.horizontal, Theme.spacingMedium)
    .background(Theme.backgroundSecondary)
}

#Preview("History preview long note") {
    HistoryContextPreview(
        entry: TimeEntry(
            id: "e2",
            activityText: "Deep work",
            startedAt: Date(timeIntervalSinceNow: -4_800),
            endedAt: Date(),
            durationSeconds: 4_800,
            notes: "first line\nsecond line\nthird line\nfourth line\nfifth line\nsixth line"
        ),
        icon: "figure.run",
        categoryNames: "Work",
        timeframeText: "09:00 – 10:20",
        durationText: "1h 20m"
    )
    .padding(.horizontal, Theme.spacingMedium)
    .background(Theme.backgroundSecondary)
}
#endif
