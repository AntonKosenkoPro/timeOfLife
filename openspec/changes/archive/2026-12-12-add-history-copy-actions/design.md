## Context

See [proposal.md](proposal.md) and the [History delta](specs/history-entry-list/spec.md). History renders the same `EntryRow` in its native list with or without a search query. `HistoryView` owns the whole-row tap and has the saved entry as well as an optional presentation-only search excerpt. The active `add-wide-screen-layouts` change keeps History a single readable column, so the copy interaction can use the same row at compact and regular widths.

## Goals / Non-Goals

**Goals:** Use native menu and clipboard behavior and retain the one-element accessible row.

**Non-Goals:** A custom gesture recognizer, selection mode, new toolbar or row chrome, custom copy confirmation, or changes to shared row layout and data flow.

## Decisions

1. Attach a SwiftUI view-level context menu at the History row composition point, beside the existing tap behavior. The row already identifies the saved entry; a list-wide selection menu would introduce selection state that History does not need. Keep editing and standard editor text selection as the existing route for selecting part of a field.
2. Read the name and notes from the entry represented by the row. Reuse History's existing `hasNotes` rule to decide whether to offer the notes command; never trim or reformat the copied payload and never use `searchPresentation` as its source. Write a single plain-text item to the general system pasteboard only on explicit command. Keep the system's normal clipboard policy, including user-controlled Universal Clipboard; Lifio does not read the clipboard for this flow, log the payload, persist a copy, or sync it itself.
3. Keep the existing row label and default accessibility activation. Check native menu access with VoiceOver; if needed, expose named accessibility actions on that same row element, using the same localized labels, eligibility, and copy handlers. Avoid duplicate announcements or actions. Register both labels through `L10n` in all shipped locales instead of hard-coding menu text.

## Risks / Trade-offs

- **A native menu may change the hit area or compete with the existing tap or scroll** → Check long-press and normal tap on a plain row and a search row, including its excerpt; dismiss the menu and verify tap, scrolling and pull-to-refresh still work. Smoke-test on compact and regular width.
- **Search and clipboard privacy** → Validate by pasting a synthetic multiline note and comparing it with the saved fixture, not the excerpt. A passive accessibility read must not announce hidden note text, and opening or dismissing the menu must leave the clipboard alone.

## Migration Plan

No data migration or server rollout. The interaction can be rolled back by removing the row's copy commands without touching saved entries.

## Research

- **Topic/HIG** — Context7 `/websites/developer_apple_design_human-interface-guidelines`: “Context menus: long press, exactly targeted list item, hide unavailable commands rather than disable, avoid putting critical tasks only in context menus, Copy text action”. [Apple's context-menu guidance](https://developer.apple.com/design/human-interface-guidelines/context-menus) favors relevant commands and hiding unavailable items.
- **Apple API** (iOS/iPadOS 18 SDK via Xcode 16+) — Context7 `/websites/developer_apple_swiftui`: “iOS 18 SDK via Xcode 16+: view contextMenu on individual SwiftUI List Button row; long press, contextMenu(forSelectionType:) with empty selection, and accessibility actions”. Prefer the documented [view-level context menu](https://developer.apple.com/documentation/swiftui/view/contextmenu(menuitems:)) to the selection-based overload; see [named accessibility actions](https://developer.apple.com/documentation/swiftui/view/accessibilityaction(named:_:)).
- **Clipboard practice** (same SDK floor) — Context7 `/websites/developer_apple_uikit`: “iOS 18 SDK via Xcode 16+: write plain text to the general system pasteboard after an explicit Copy action using UIPasteboard.general.string; distinguish writing from reading and understand localOnly privacy”. Confirmed single-item replacement and plain-text representation in Apple's [`UIPasteboard.string`](https://developer.apple.com/documentation/uikit/uipasteboard/string) reference. No new external dependency or service requires setup research.

Test-first evidence is pending apply. Start with a synthetic saved entry whose row does not yet expose **Copy name** on long-press, then rerun the same check after implementation. Record any tooling limitation and substitute before writing production code.
