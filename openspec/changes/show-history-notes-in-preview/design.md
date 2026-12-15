## Context

`HistoryView` attaches the native context menu and VoiceOver copy actions to the same `EntryRow` in both list modes. Its menu has no custom preview today. `HistoryCopyActions` already checks notes eligibility and reads the exact saved values from the pressed `TimeEntry`. Search excerpts are a separate display-only projection.

## Goals / Non-Goals

**Goals:** Keep normal row rendering intact and use one source of truth for the note's presence and the entry it belongs to. Give the preview enough space to identify the note without crowding the copy actions.

**Non-Goals:** No new gesture recognizer, destination, note presentation state in the view model, or reuse of the search excerpt builder for this preview.

## Decisions

1. **Keep the system menu and customize only the preview for entries with notes.** Use SwiftUI's `contextMenu(menuItems:preview:)` at the existing row attachment point for those entries. Keep the existing default-preview form for blank notes. Share the existing menu command builder and leave the row's accessibility actions and tap wiring intact. Attaching the menu at the screen keeps `EntryRow` free of navigation and clipboard ownership. A custom overlay or expanding the source row would duplicate native behavior or change the list layout.
2. **Use saved text for the preview, not search display text.** Reuse `HistoryCopyActions.canCopyNotes(for:)` so the preview, notes indicator, and copy action agree on whitespace-only notes. Render an entry summary without a duplicate search excerpt, then show the saved note as plain multiline text. Start with a four-line cap at default text size, using semantic text styles and tail truncation; adapt the available space for compact widths and larger Dynamic Type instead of shrinking the text. Reuse an existing localized notes label if a label is needed and use semantic `Theme` colors. Neither display truncation nor search matching enters the clipboard path.

Context7 research (iOS 18 SDK via Xcode 16+): SwiftUI `/websites/developer_apple_swiftui` — “native context menu custom preview separate from source List row on long press” ([preview API](https://developer.apple.com/documentation/swiftui/view/contextmenu(menuitems:preview:))) and “SwiftUI Text multiline note snippets preserve line breaks and bound preview text with lineLimit and tail truncation for Dynamic Type” ([tail truncation](https://developer.apple.com/documentation/swiftui/view/truncationmode(_:))). Apple HIG `/websites/developer_apple_design_human-interface-guidelines` — “context menus iOS long press preview contextual information visible menu actions concise preview” ([Context menus](https://developer.apple.com/design/human-interface-guidelines/context-menus)). No third-party guidance applies: there is no external dependency.

## Risks / Trade-offs

- **A custom preview can crowd the native menu or visibly jump during the lift.** Verify the lift, menu reachability, and truncation in the running app at compact and wide widths and large text sizes; use the documented native lift-shape option only if adjustment is needed.
- **Showing the note in the preview intentionally reveals more than the normal row.** Keep note content scoped to the summoned preview; do not make the regular row's VoiceOver label read the full note. Verify VoiceOver copy actions and the unchanged label.
- **System presentation may not be exposed reliably to automation.** Before implementation, record a failing current-tree check that a known short note appears in the opened preview, using a visual assertion if possible or a manual capture with the reason automation is impractical. Repeat it after the change, keep meaningful regression coverage and no temporary absence checks, and run final app verification. No red or green application check was run during proposal.

## Migration Plan

None. The change reads the existing entry only; reverting the presentation restores the default preview without affecting saved data or copy actions.
