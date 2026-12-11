## ADDED Requirements

### Requirement: The app adapts to supported rotations and window sizes

The app SHALL remain portrait-only on regular iPhones and the iPhone Duo outer display in normal on-device use. On iPad the app SHALL support portrait and both landscape directions, and on the Duo inner display it SHALL adapt to portrait and both landscape directions presented by the system. Presentation SHALL respond to usable space in the current window, accounting for system controls, safe areas, text size, and the keyboard. When panes cannot fit with readable content and reachable controls, the app SHALL use its single-column presentation rather than clipping essential controls or shrinking tap targets. Changing layout SHALL keep the selected tab, current logical destination, running timer, and in-progress search or edits, and SHALL NOT submit or discard user data.

#### Scenario: Phone orientation policy stays portrait-only
- **WHEN** a user rotates a regular iPhone or the closed Duo while using the app directly on the device
- **THEN** the app retains its single-column portrait presentation

#### Scenario: Wide devices rotate without restarting the app flow
- **WHEN** a user rotates an iPad or the fully opened Duo into either landscape direction
- **THEN** the app uses the available safe area and keeps the current tab and destination, with actionable controls clear of system chrome

#### Scenario: A smaller window preserves the current task
- **WHEN** a user narrows an iPad window, folds the Duo from its inner display to its outer display, or reduces usable space by opening a keyboard while working
- **THEN** the app falls back to one column if needed and retains the running timer, current destination, query, and any in-progress input without an implicit save or discard

### Requirement: Profile presents as a sheet over the shell

Profile SHALL present as a single sheet over the current tab with its own navigation stack — never as a pushed page on a tab path, so there is no push-transition title jump. Opening Profile SHALL NOT change the selected tab or append to any tab path. The sheet SHALL offer an explicit Close control plus swipe-to-dismiss (reusing the existing sheet-dismiss label — no new copy), and Account + Manage Categories SHALL keep pushing with system Back inside the sheet's own stack. Dismissing the sheet SHALL reload Track data once (the sheet-era equivalent of the old Profile-exit reload). Its existing rows and destinations SHALL remain reachable with VoiceOver and Dynamic Type.

#### Scenario: Profile on a wide window
- **WHEN** the user opens Profile from any tab in a wide window
- **THEN** Profile presents its native full-width list as a sheet with the existing rows and destinations, and the underlying tab and timer are untouched

#### Scenario: Dismissing Profile refreshes Track
- **WHEN** the user dismisses the Profile sheet after editing categories in Account or Manage Categories
- **THEN** Track data reloads once so the new categories are immediately usable, with no navigation change
