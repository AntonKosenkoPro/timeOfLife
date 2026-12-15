## Why

The History copy menu lifts the same compact row the user already sees, so it doesn't help them confirm which note they're about to copy. Showing notes in the long-press preview gives users that context without making the History list denser. In the same menu, users also need a fast delete without opening the editor, guarded by confirmation and undo.

## What Changes

- Show the pressed entry's notes below its summary in the native long-press preview in both unfiltered History and search results. Show short notes in full and mark longer notes with an ellipsis.
- Keep the default preview for entries with blank or whitespace-only notes. Leave the regular row's notes icon and existing search-match excerpts unchanged.
- The menu offers **Copy name** and **Copy notes** with their current eligibility and exact clipboard behavior, plus a destructive **Delete** that is always offered and removes the entry only after the user confirms in an alert. Regular row taps still open the editor.
- Every menu item carries a suitable icon: **Copy name** a document icon, **Copy notes** a notes icon, **Delete** a trash icon with destructive red styling.
- Non-goals: no new navigation or destination (delete reuses the existing entry-removal path), no note editing, no search changes, no changes outside History.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `history-entry-list`: Add notes to the native preview plus a destructive context-menu delete with confirmation/undo and icons on every menu item.

## Impact

- iOS History row context-menu presentation and its verification. `Design/SCREENS/History.md`, FURPS Timetracking F13, and the History manual smoke checklist describe the affected interaction; F16 search behavior is unchanged.
- The preview uses the existing saved entry. Delete reuses the entry-form removal semantics (confirmation alert naming the entry text, durable undo buffer, shake-to-undo, cold-launch commit, existing sync path). No API, storage, sync, dependencies, or new copy actions are needed.
- No new localized strings: the confirmation reuses the existing delete alert copy and the icons are SF Symbols. Research (iOS 18 SDK via Xcode 16+): Context7 SwiftUI `/websites/developer_apple_swiftui` — “native context menu custom preview separate from source List row on long press” and “SwiftUI Text multiline note snippets preserve line breaks and bound preview text with lineLimit and tail truncation for Dynamic Type”; Apple HIG `/websites/developer_apple_design_human-interface-guidelines` — “context menus iOS long press preview contextual information visible menu actions concise preview” plus destructive confirmation guidance. Third-party best-practice lookup is not applicable: the interaction uses native SwiftUI and no external dependency.
