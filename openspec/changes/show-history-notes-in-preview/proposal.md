## Why

The History copy menu lifts the same compact row the user already sees, so it doesn't help them confirm which note they're about to copy. Showing notes in the long-press preview gives users that context without making the History list denser.

## What Changes

- Show the pressed entry's notes below its summary in the native long-press preview in both unfiltered History and search results. Show short notes in full and mark longer notes with an ellipsis.
- Keep the default preview for entries with blank or whitespace-only notes. Leave the regular row's notes icon and existing search-match excerpts unchanged.
- Keep the menu copy-only: **Copy name** and **Copy notes** retain their current eligibility and exact clipboard behavior. Regular row taps still open the editor.
- Non-goals: no new navigation, note editing, search changes, or changes outside History.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `history-entry-list`: Add notes to the native preview alongside the existing copy-only context menu.

## Impact

- iOS History row context-menu presentation and its verification. `Design/SCREENS/History.md`, FURPS Timetracking F13, and the History manual smoke checklist describe the affected interaction; F16 search behavior is unchanged.
- The preview uses the existing saved entry. No API, storage, sync, dependencies, or new copy actions are needed.
- Research (iOS 18 SDK via Xcode 16+): Context7 SwiftUI `/websites/developer_apple_swiftui` — “native context menu custom preview separate from source List row on long press” and “SwiftUI Text multiline note snippets preserve line breaks and bound preview text with lineLimit and tail truncation for Dynamic Type”; Apple HIG `/websites/developer_apple_design_human-interface-guidelines` — “context menus iOS long press preview contextual information visible menu actions concise preview.” Third-party best-practice lookup is not applicable: the interaction uses native SwiftUI and no external dependency.
