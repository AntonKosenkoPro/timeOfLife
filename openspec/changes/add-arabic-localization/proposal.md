## Why

Epic #241 scopes Arabic (#291) as the one right-to-left language in the localization rollout, explicitly split from the left-to-right locales. Arabic needs full Modern Standard Arabic coverage **plus** a distinct RTL workstream (mirroring, bidi content, OTP digit handling, six-form plurals) that no LTR locale exercises. German #287 pilots the shared localization policy (supported-locale/U4 extensibility, format identity/type, three-family review, judge calibration); this change consumes that pilot contract and rebases onto it rather than redefining it.

## What Changes

- Ships `ar` (Modern Standard Arabic) resources in the app target and the `LifioLiveActivities` extension target via XcodeGen (`project.yml` `ar.lproj` entries in both resource lists; `xcodegen generate` after edit).
- Adds an RTL delta to the `localization` capability: mirroring rules for navigation/tab/toolbar order, disclosure chevrons, swipe edges, planner drag/reorder, Recents/category chips, and Insights bars; semantic leading/trailing only; no double-mirroring; brand marks, clock glyphs, and logical item order stay fixed.
- Normalizes Arabic-Indic decimal entry (U+0660–U+0669, U+06F0–U+06F9) to six ASCII digits at the iOS boundary before OTP validate/submit/paste/autofill; wire contract unchanged (Go `validateCode` stays ASCII-only).
- Adds `ar` plural coverage: all six CLDR forms in the History match-count `stringsdict` (exercised at 0/1/2/3/11/100), applicable forms for other messages, plus format-argument identity/type checks (positional reordering allowed); display digits, calendar, and 12/24-hour time follow system preferences.
- Runs the #241 shared review gates for `ar`: three distinct LLM families, blind back-translation in a separate session, judge calibration on a seeded sample with planted blockers (wrong action, placeholder, plural, bidi ambiguity), per-key verdicts with re-review; result is called LLM-reviewed, never native-verified.
- Seeds localized starter categories for new guest/account datasets in `ar`; changing app language never renames/reseeds existing categories, never rewrites user text, and never alters timer, planner, or sync behavior. History query syntax (`duration:>30m` etc.) stays unchanged; no bidi control characters are written into stored data.
- Verifies genuine Lock Screen / Dynamic Island RTL states (Arabic labels, mixed entry text, unchanged Stop behavior) on available surfaces; records layouts checked, never uses a mock as evidence.

## Capabilities

### New Capabilities

- None. All behavior lands as ADDED requirements on the existing `localization` capability to avoid colliding with the German #287 pilot delta, which owns the shared locale-list/U4 rewrite.

### Modified Capabilities

- `localization`: ADDED requirements only (Arabic coverage, RTL layout behavior, OTP digit normalization, Arabic plurals/formats, review-gate application, data invariance). The `exactly five locales` wording and the U4 five-locale rule are intentionally untouched here — supported-locale/U4 extensibility is owned by #287; implementation and shipment gate on `origin/main` carrying its landed policy, never on a feature-branch rebase.

## Impact

- iOS: `project.yml` (two resource lists), `TimeOfLife/Localization/ar.lproj/` (`Localizable.strings` + `Localizable.stringsdict`), `L10n` enum, `LocalizationTests`, `AuthValidator` + `OtpCodeField` input path, `PlannerTaskRow` swipe offset, chevron/offset audit sites (`TrackContent`, `CategoryRow`, `LogTimeView`, `PlannerTaskEditorSheet`, `NotesEditorPage`), `InsightsView` bar direction, `LiveActivityService` locale request (`ar`), `DurationFormatting` (system-locale behavior verified, no logic change).
- No backend change, no OpenAPI change, no stored-data migration: OTP normalization is client-side only; server email defaults to English (#285-adjacent assets and OTP email translation stay out of scope per #291 boundary).
- Docs: this change's proposal/specs/design/tasks only. No baseline spec edited directly.

## Evidence / research basis (shared Context7 bundle, verified by parent #241 — do not rerun)

- `/unicode-org/icu` — `CLDR locale-specific plural categories for units and counts, Arabic zero one two few many other, regional numbering systems and locale fallback on localized user interfaces` (reference only; exact Arabic cases taken from direct CLDR).
- `/websites/developer_apple_design_human-interface-guidelines` — `Localization adapting text length, international date and number formats, Dynamic Type and accessibility; right-to-left layouts for Arabic` (also covers the prior-verified query `Right to left languages Arabic mirroring directional UI symbols navigation numbers clocks playback HIG`).
- `/websites/developer_apple_swiftui` — `iOS 18 SDK (Xcode 16+) SwiftUI localization locale environment, formatting numbers dates and durations, testing with Dynamic Type and semantically mirroring RTL controls` (also covers the prior-verified `layoutDirection` / `flipsForRightToLeftLayoutDirection` / semantic SF Symbols query); pin `iOS 18 SDK via Xcode 16+` (repo floor).
- `/websites/developer_apple_activitykit` — `iOS 18 SDK (Xcode 16+) Live Activities widget extension Lock Screen and Dynamic Island leading trailing layout, attributes and content state, system clock updates`.
- No new runtime library/service: LLM review is out-of-band process, not a dependency. Current direct Apple/Unicode sources may be cited where helpful.
- CLDR Arabic plural rules + UAX #9 live fetch: waived at propose-time — parent #241 owns the shared bundle fetch and audits this change; the apply phase re-confirms before coding (existing per-locale `stringsdict` tests already pin the mechanism; CLDR `ar` six-form categories are stable).
- Landmarks verified on tree `9f978e8f`: `AuthValidator.validateOtpCode` (`$0.isNumber` accepts non-ASCII decimals) vs Go `validateCode` ASCII-only (`backend/internal/handlers/auth.go:403`); `OtpCodeField` (`Core/Design/Components/OtpCodeField.swift`); `chevron.right` sites (`TrackContent:335`, `CategoryRow:24`, `LogTimeView:329`, `PlannerTaskEditorSheet:219`); `PlannerTaskRow:165` raw `offset(x:)`; `InsightsView:173` leading-aligned bars; `LiveActivityService:82` payload-locale request mechanism.
