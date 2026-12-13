## Why

The running timer’s Start Time sheet offers 15- and 30-minute shortcuts, so a small five-minute correction requires turning the wheel. Add two shortcuts for that correction without changing how the edit is confirmed.

## What Changes

- Add `−5` and `+5` minute shortcuts next to the divider, keeping `−30`, `−15`, `+15`, and `+30` in their existing groups.
- Each shortcut adjusts the current selection by five minutes using the existing cumulative step, day selection, and forward clamp behavior. The running start changes only when the user confirms.
- Non-goals: no changes to the wheel’s minute precision, the Today/Yesterday picker, other editors, or timer persistence and sync.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `timer-capture-experience`: Add five-minute steps to the running start-time editor.

## Impact

- iOS only: `RunningStartEditor`, its preset definitions and accessibility labels, and focused verification.
- Update the relevant Track design and testing documentation at implementation. No backend, OpenAPI, storage, or dependency changes.

### Research

- Topic: Apple HIG `/websites/developer_apple_design_human-interface-guidelines` — `Pickers: editing a local time with an iOS wheel date picker and when to keep the picker available for precise selection`. Keep the existing wheel for precise edits.
- UI: Apple HIG `/websites/developer_apple_design_human-interface-guidelines` — `Buttons and accessibility: iOS recommended minimum touch target, separation for a cluster of buttons, descriptive VoiceOver labels, and Dynamic Type`. The retrieved guidance supports descriptive labels and avoiding truncation as type grows; retain the existing 48-point minimum control height.
- Apple API: SwiftUI `/websites/developer_apple_swiftui` — `iOS 18 SDK via Xcode 16+: adapting a row of Button controls for available width and Dynamic Type using ViewThatFits without losing accessibility labels`. Use the iOS 18 SDK via Xcode 16+ as the API floor; the indexed Apple guide uses `ViewThatFits` to choose between horizontal and vertical button arrangements.
- External-library setup/best practices: not applicable; this uses existing native controls and does not add a package or service.
