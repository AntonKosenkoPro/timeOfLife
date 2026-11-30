## Why

App Review rejected Lifio under [Guideline 5.1.1(v)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) because sign-in blocked features that work on the device ([#259](https://github.com/AntonKosenkoPro/timeOfLife/issues/259)). People should be able to track and plan without an account, then enable cross-device sync without losing what they logged or interrupting a running timer.

## What Changes

- Keep Welcome on a fresh launch and add **Continue without an account** alongside the existing sign-in choices. Once chosen, local-only use survives relaunch and works offline: Track, Live Activities, History and search, manual entry and editing, Insights, Categories, and My Day.
- Offer a dismissible **Enable sync** flow in Profile. Successful enrollment appends the device's local history, categories, and My Day tasks to the authenticated account, new or existing, automatically and without a separate import prompt. Existing account records are not replaced. An untouched local starter category reuses a same-name account category, ignoring case; custom or ambiguous categories are preserved.
- Keep an active timer running through enrollment, with its original start and My Day task link. A draft or unfinished time entry never goes to the relay. The normal Stop path saves one completed entry, which syncs under the account when connected.
- A signed-in person can keep tracking offline. Signing out starts a fresh local-only dataset; account data, including pending sync work and timer drafts, remains with its account. There is no unlink or copy-back path.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `app-shell`: optional Welcome choice, guest Profile, and a dismissible sync enrollment flow.
- `account-bound-store`: isolated guest dataset and recoverable, one-way adoption into a new or existing account.
- `local-first-store`: guest storage, starter seeding, suspension safety, and transactional account import.
- `sync-client`: guest isolation, pull before adoption and upload, and only completed time entries on the wire.
- `timer-capture-experience`: uninterrupted device-local run through enrollment and exactly-once Stop routing.
- `live-activities`: guest mirroring and bound-run Stop, including while enrollment is in progress or after a cold open.
- `category-management`: guest catalog access and preservation of category identity during enrollment.
- `insights-breakdown`: Insights against the active local dataset, including when signed out.
- `device-sessions`: revocation locks the affected account without locking people out of guest use.
- `account-deletion`: guest data is outside account cleanup; re-registration cannot recover old account data.
- `demo-account-access`: review-account authentication remains required for its account features, without a special guest path.

## Impact

- **Dependency:** [#260 / `add-day-planner`](https://github.com/AntonKosenkoPro/timeOfLife/pull/260) must land before implementation. This proposal targets `main`; it specifies guest access and handoff of My Day data without defining or replacing the planner feature. Rebase onto the landed planner and reconcile overlapping deltas before applying.
- **Affected:** iOS launch, Profile, account and store lifecycle, sync, Track, Live Activities, and My Day; five locales; FURPS/use cases, design, privacy policy, and App Review notes.
- **Non-goals:** No new relay endpoints, OpenAPI changes, server-side validation changes, silent account creation, account detachment, or restoration of retired pre-release anonymous files. No change to authentication methods, account-deletion security, planner behavior, or starter identity across languages.
- **Research:** [Apple App Review 5.1.1(v)](https://developer.apple.com/app-store/review/guidelines/#5.1.1); Context7 HIG `/websites/developer_apple_design_human-interface-guidelines` — onboarding and optional sign-in; SwiftUI `/websites/developer_apple_swiftui` — optional Profile sheet; ActivityKit `/websites/developer_apple_activitykit` — local activity updates and timer anchor (both Apple API queries pinned to iOS 18 SDK via Xcode 16+); GRDB.swift `/groue/grdb.swift` — atomic `DatabaseQueue.write` and destination receipt, cross-checked against the project's v7.8.0 pin.
