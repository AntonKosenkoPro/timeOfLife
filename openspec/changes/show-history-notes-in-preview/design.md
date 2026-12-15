## Context

`HistoryView` attaches the native context menu and VoiceOver copy actions to the same `EntryRow` in both list modes. Its menu has no custom preview today and offers no delete. `HistoryCopyActions` already checks notes eligibility and reads the exact saved values from the pressed `TimeEntry`. Entry-form delete already defines the removal semantics to reuse (confirmation alert naming the entry text, durable undo buffer, shake-to-undo, cold-launch commit, existing sync path). Search excerpts are a separate display-only projection.

## Goals / Non-Goals

**Goals:** Keep normal row rendering intact and use one source of truth for the note's presence and the entry it belongs to. Give the preview enough space to identify the note without crowding the copy actions. Offer a fast delete from the same menu without opening the editor, reusing the existing removal path, and give every menu item a suitable icon.

**Non-Goals:** No new gesture recognizer, destination, note presentation state in the view model, reuse of the search excerpt builder for this preview, new deletion storage/sync path, or new localized strings (the alert reuses the entry-form copy and the icons are SF Symbols).

## Decisions

1. **Keep the system menu and customize only the preview for entries with notes.** Use SwiftUI's `contextMenu(menuItems:preview:)` at the existing row attachment point for those entries. Keep the existing default-preview form for blank notes. Share the existing menu command builder and leave the row's accessibility actions and tap wiring intact. Attaching the menu at the screen keeps `EntryRow` free of navigation and clipboard ownership. A custom overlay or expanding the source row would duplicate native behavior or change the list layout.
2. **Use saved text for the preview, not search display text.** Reuse `HistoryCopyActions.canCopyNotes(for:)` so the preview, notes indicator, and copy action agree on whitespace-only notes. Render an entry summary without a duplicate search excerpt, then show the saved note as plain multiline text. Start with a four-line cap at default text size, using semantic text styles and tail truncation; adapt the available space for compact widths and larger Dynamic Type instead of shrinking the text. Reuse an existing localized notes label if a label is needed and use semantic `Theme` colors. Neither display truncation nor search matching enters the clipboard path.

3. **Add a destructive Delete with confirmation and icons on every item.** Render the menu commands as `Label` rows: **Copy name** with `doc.on.doc`, **Copy notes** with `note.text`, **Delete** with `trash` via `Button(role: .destructive)` so the system renders it red, keeping the existing localized titles and the shared command builder for the context menu and VoiceOver actions. Present the existing "Delete this entry?" confirmation alert (message naming the entry's text) from the History list on a pending-entry state; confirming routes through the same LocalStore + undo-buffer removal the entry form uses (no new storage/sync path, no form to dismiss), dismissing leaves everything unchanged. Alternatives rejected: a separate list-only deletion path (would fork undo/sync semantics) and an icon-less or non-destructive delete (hides the cost of the action).

Context7 research (iOS 18 SDK via Xcode 16+): SwiftUI `/websites/developer_apple_swiftui` — “native context menu custom preview separate from source List row on long press” ([preview API](https://developer.apple.com/documentation/swiftui/view/contextmenu(menuitems:preview:))) and “SwiftUI Text multiline note snippets preserve line breaks and bound preview text with lineLimit and tail truncation for Dynamic Type” ([tail truncation](https://developer.apple.com/documentation/swiftui/view/truncationmode(_:))); destructive `Button(role:)` + confirmation `alert` presentation. Apple HIG `/websites/developer_apple_design_human-interface-guidelines` — “context menus iOS long press preview contextual information visible menu actions concise preview” ([Context menus](https://developer.apple.com/design/human-interface-guidelines/context-menus)) plus destructive confirmation guidance. No third-party guidance applies: there is no external dependency.

## Risks / Trade-offs

- **A destructive item in the same menu raises the cost of a mis-tap.** The confirmation alert is the guard; verify the alert appears for every Delete path (menu + VoiceOver), cancel leaves the entry untouched, and confirm enters the same undo buffer the entry form uses.
- **Alert + undo registration interact with sync.** Confirming while a `DELETE` push is in flight or when the newest buffer row belongs to another surface must follow the existing refusal/supersession rules; verify shake-to-undo restores exactly the deleted entry and cold launch commits it.

- **A custom preview can crowd the native menu or visibly jump during the lift.** Verify the lift, menu reachability, and truncation in the running app at compact and wide widths and large text sizes; use the documented native lift-shape option only if adjustment is needed.
- **Showing the note in the preview intentionally reveals more than the normal row.** Keep note content scoped to the summoned preview; do not make the regular row's VoiceOver label read the full note. Verify VoiceOver copy actions and the unchanged label.
- **System presentation may not be exposed reliably to automation.** Before implementation, record a failing current-tree check that a known short note appears in the opened preview, using a visual assertion if possible or a manual capture with the reason automation is impractical. Repeat it after the change, keep meaningful regression coverage and no temporary absence checks, and run final app verification. No red or green application check was run during proposal.

## Migration Plan

None for the preview: reverting the presentation restores the default preview without affecting saved data or copy actions. Delete reuses the existing removal path, so reverting the menu item removes the entry point without stranding data or undo state.
