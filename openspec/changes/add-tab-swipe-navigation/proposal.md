## Why

Moving from a running timer to recent entries and then to a breakdown currently requires reaching for the tab bar each time. [Issue #343](https://github.com/AntonKosenkoPro/timeOfLife/issues/343) proposes a horizontal shortcut that people can use directly on the content they are reading.

## What Changes

- Swipe left on eligible root content to move Track → History → Insights. Swipe right to go back one tab. Stop at each end, even on a long swipe.
- Keep the native tab bar as the primary control. Swiping and tapping select the same destination, preserve each navigation stack and the running timer, and trigger the same refresh behavior.
- Give scrolling, controls, text editing, pushed screens, sheets and assistive navigation priority. On wide Track, swipe on the timer side; Today keeps its row gestures. Both wide Insights columns support the shortcut.
- **Non-goals:** Page indicators, an interactive sliding transition, a replacement tab bar, new row actions, changes to search or timer behavior, and changes to tab order or labels.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `app-shell`: Add adjacent-tab selection by swipe, including where the shell yields to other interactions and how selection preserves state.

## Impact

The change affects the iOS shell, its three root views and navigation tests. `Design/SCREENS/AppShell.md` and `Design/INTERACTIONS.md` own the interaction guidance; `docs/manual-testing.md` will cover compact and wide checks. The existing `history-entry-list` rule against **row actions** still holds: crossing a row can navigate the shell without acting on the entry. `history-search` still controls tab bar visibility.

No new copy, dependencies, storage, sync, backend or OpenAPI changes. See [design research](design.md#research) for the Context7 queries and iOS 18 SDK pin.
