## Why

On Track, a large category catalog puts a scrolling chip area below Stop, where its gestures can compete with the page's accessibility scroll. [#283](https://github.com/AntonKosenkoPro/timeOfLife/issues/283) is the running-category follow-up to the Recents work in [#253](https://github.com/AntonKosenkoPro/timeOfLife/pull/253), under the Track scrolling epic [#282](https://github.com/AntonKosenkoPro/timeOfLife/issues/282).

## What Changes

- Keep the complete wrapping category selector, including **Add category**, directly tappable on Track when it fits. When it does not, replace the selector with a compact selection summary and **All categories**, which opens a separate picker on the Track navigation stack.
- Keep the full catalog reachable from that picker. Both presentations edit the same live, ordered running selection. Creation from either returns to its origin and attaches the new category to the same running draft.
- Keep Stop in place when categories overflow or change selection. Preserve the accessibility page-scroll fallback when minimum controls do not fit; a large category catalog alone must not trigger it.
- Non-goals: changing Recents (including its scrolling fallback), removing Track page scroll altogether, changing category assignment in entry or planner forms, altering Profile's management UI, adding a catalog or selection cap, or adding search or a separate Apply step.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `timer-capture-experience`: Track layout stability, the fit/overflow decision, picker navigation, and the live running-draft contract.
- `category-management`: Category selection and creation across both running-timer presentations; retire the running chip viewport and its scroll-edge dividers.

## Impact

iOS Track layout, selector presentation, Track navigation, and localized picker copy. Reuse the existing draft mutation path; no backend, OpenAPI, persistence format, or widget contract changes. The affected design references are `Design/COMPONENTS.md`, `Design/SCREENS/TimeTracking.md`, and `Design/DECISIONS.md`, alongside `Requirements/FURPS/Activity_Catalog_and_Categories.md` and `docs/project-context.md`.

Research: Apple SwiftUI `/websites/developer_apple_swiftui` (iOS 18 SDK via Xcode 16+) on finite fit measurement; Apple HIG `/websites/developer_apple_design_human-interface-guidelines` on Dynamic Type and access to controls when content does not fit. Exact queries, sources, and the external-dependency waiver are recorded in the design.
