## Why

Reusing a saved entry's name or notes currently means opening its editor. The History portion of [#329](https://github.com/AntonKosenkoPro/timeOfLife/issues/329) makes those two fields easy to copy directly from the list without entering edit mode.

## What Changes

- Long-press a saved History entry to open a native, copy-only context menu. **Copy name** copies the exact saved name. **Copy notes** appears only for non-blank notes and copies the full saved text, including line breaks.
- Use the same actions for unfiltered rows and search results. The notes excerpt remains display-only.
- Keep tap-to-edit, scrolling, pull-to-refresh, and the existing absence of swipe and row-level edit/delete actions. Today/Tasks is out of scope.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `history-entry-list`: allow read-only clipboard commands on History rows while preserving existing tap and swipe behavior.

## Impact

- iOS History row interaction, accessibility, two localized labels, and targeted UI verification. Update the History screen design and implementation checklist, reconcile the History FURPS and roadmap wording, and record the verification steps in the manual testing guide.
- No change to saved entries, search matching or layout, persistence, undo, backend, OpenAPI, app sync, or dependencies.
- See [design research](design.md#research) for the Context7 queries and SDK pin.
