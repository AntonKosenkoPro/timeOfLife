## Why

Issue #269 reports that long Today drafts can stretch the composer, a downward swipe can leave the keyboard open, and errors can linger. A cold launch can also take the user back to Track after they have selected another tab.

## What Changes

- Keep the Today composer on one line and scroll its text horizontally. Make a downward swipe from the focused field dismiss the keyboard without submitting the draft.
- Show a visible error on an over-limit Today name submit while retaining the draft with no mutation; shorten the blocked-Start wording to `Stop the timer first.`
- Animate away the blocked-Start and running-task-delete messages after five seconds.
- Keep the selected tab during launch settling and handle each pending Live Activity link once.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `day-planner`: Define single-line overflow and the lifetime of the two blocked-action messages; restore the specified composer swipe gesture; require a visible over-limit submit error (retain draft, no mutation) and the short `Stop the timer first.` blocked-Start wording.
- `app-shell`: Preserve user tab selection after launch and prevent handled Live Activity links from repeating.

## Impact

Today composer and error presentation, the iOS app shell's navigation, and their tests. No changes to the relay or stored data; the blocked-Start wording changes localized strings (all five locales + `L10n`).
