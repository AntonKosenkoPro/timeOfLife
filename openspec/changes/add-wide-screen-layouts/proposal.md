## Why

On iPad and the iPhone Duo inner display, a wider window can show the timer and today's plan together instead of making people switch between them. [#293](https://github.com/AntonKosenkoPro/timeOfLife/issues/293) makes that space useful without adding landscape mode to regular iPhones or redesigning the app.

## What Changes

- Support landscape left and right on iPad and adapt to both landscape directions on the Duo inner display. Retain the portrait-only app orientation on regular iPhones and the Duo outer display. Choose the layout by usable window space, not by a device model or a physical orientation.
- Put the full Today planner on the left and the existing timer on the right when both fit. Show task progress only in the planner header in this layout. When space is tight, keep the existing single-column Track, toolbar progress control, and pushed Today route without losing the current run or edits. Keep the same task editor, composer, and Start/Stop actions.
- Show By category and By text together in wide Insights, under one period picker and one total with shared scrolling. Keep the current lens toggle at narrower sizes. History stays a single centered reading column. Profile presents as one sheet over the shell (native tab-app convention — no push, no title jump); its grouped cards stay native full-width inside the sheet.
- Keep the implementation limited to adapting existing UI. No new sidebar, navigation flow, planner behavior, or Insights metrics. No App Store capture, device art, or upload changes ([#285](https://github.com/AntonKosenkoPro/timeOfLife/issues/285)). Device-only follow-ups stay in [#294](https://github.com/AntonKosenkoPro/timeOfLife/issues/294) and [#295](https://github.com/AntonKosenkoPro/timeOfLife/issues/295); do not duplicate the shared layouts there.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `app-shell`: supported orientations, continuity across geometry changes, and sheet-presented Profile.
- `timer-capture-experience`: Track presents Today alongside the timer when both fit; the existing push remains the compact presentation.
- `insights-breakdown`: both existing breakdowns share one period, total, and scroll in the wide presentation.
- `history-entry-list`: regular-width day headings and rows share a readable column; pinned header behavior remains unchanged.

## Impact

- iOS shell and app orientation configuration, Track/Today composition, Insights presentation, History/Profile widths, and device-layout QA. iOS 18 remains the deployment floor. No backend, OpenAPI, persistence, sync, Live Activity, or dependency changes.
- Apply updates the relevant `Design/SCREENS/` guidance, `docs/project-context.md`, `docs/manual-testing.md`, and FURPS device/layout rows. Existing labels are reused; no new copy is planned.
- See [design research](design.md#research) for SDK pins, Apple guidance, and the pre-implementation device/layout checks.
