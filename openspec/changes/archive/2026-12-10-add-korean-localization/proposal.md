## Why

Lifio's localization epic (#241) targets Tier-1/Tier-2 App Store markets, and Korean (#289) is the Tier-1 East-Asia child issue. Korean-speaking users currently get an English (or fallback) UI; shipping a complete `ko` localization removes that adoption blocker while the shared review/QA policy is piloted once in German (#287) and reused here.

## What Changes

- Ship `ko` resources in the app and the Live Activity extension via XcodeGen (`ko.lproj` wired into target resources). Language is selected through iOS Settings; unsupported-language fallback keeps working and the new locale shows no English or raw-key fallback.
- Cover all app-owned copy: Welcome/guest mode, sign-in and sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, accessibility labels, plus running and saved Live Activity copy.
- Run the #241 review packet with a separate blind back-translation input: record the three model families/IDs, per-key judge verdicts, and re-review of fixes. No unresolved blockers. Result is called LLM-reviewed, never native-verified.
- Extend automated coverage for bundle and key parity, icon accessibility names, format argument identity/type (valid positional reordering allowed), and locale-specific plurals. Verify dates, 12/24-hour times as appropriate, intervals, durations, and counts.
- Seed localized starter categories only for new guest/account datasets. Changing app language never renames or reseeds existing categories, rewrites user text, or alters timer, planner, or sync behavior; stored data is unchanged.
- Smoke-test on a compact iPhone and iPad at default and accessibility text sizes (no clipped action labels, overlapping controls, or blocked flows). Check VoiceOver labels; record build, devices, locales, and results in the PR.
- Korean-specific checks: one consistent politeness level across labels, instructions, and errors; review counters, spacing, and unit text; exercise Hangul keyboard composition, commit, and deletion in Track, My Day, and History search; check wrapping and 12/24-hour display (South Korea region).
- Process dependency: the shared supported-locale/U4 policy, format identity/type rule, three-family model pinning, judge calibration, and the 1.3x length flag are owned by the German pilot (#287). This change consumes that contract and applies/releases only after the pilot's approved delta lands; it rebases onto fresh `origin/main` carrying the landed pilot policy (never onto a pilot feature branch) and retains all other locales. The 1.3x rule is a review flag only, not a release gate: release is gated on semantic accuracy and actual fit at supported text sizes.

## Capabilities

### New Capabilities

(none — this change introduces no new capability; it extends locale coverage under the existing contract.)

### Modified Capabilities

- `localization`: add `ko` (South Korea region) locale requirement — resource shipment, screen/state coverage, review packet, automated parity/format/plural checks, seeding invariance, smoke matrix, and Korean-specific politeness/Hangul/spacing/counter/12-24-hour checks.

## Impact

- Affected: `ios/TimeOfLife/TimeOfLife/Localization/ko.lproj/` (new), `project.yml` resource lists (via `xcodegen generate`), `LocalizationTests` (+ CI parity/format/plural gates), starter-category seed decks for `ko`, `docs/project-context.md` U4 wording (locale list), OpenSpec `localization` delta in this change.
- No backend, API, sync-protocol, or on-disk format changes. No new dependencies. No behavior changes beyond string resolution in `ko`.
- Non-goals (explicitly out of scope): App Store screenshot assets (#285), backend OTP-email localization, website/marketing translation, Traditional Chinese / Spain Spanish / Canadian French scope decisions (parent #241), and any competing rewrite of the shared locale policy (owned by #287).

## Research bundle (ctx7, shared — parent-fetched, not rerun)

- Shared verified bundle from the parent epic (pin: iOS 18 SDK via Xcode 16+):
  - `/unicode-org/icu` — "CLDR locale-specific plural categories for units and counts, Arabic zero one two few many other, regional numbering systems and locale fallback on localized user interfaces" (reference only).
  - `/websites/developer_apple_design_human-interface-guidelines` — "Localization adapting text length, international date and number formats, Dynamic Type and accessibility; right-to-left layouts for Arabic".
  - `/websites/developer_apple_swiftui` — "iOS 18 SDK (Xcode 16+) SwiftUI localization locale environment, formatting numbers dates and durations, testing with Dynamic Type and semantically mirroring RTL controls".
  - `/websites/developer_apple_activitykit` — "iOS 18 SDK (Xcode 16+) Live Activities widget extension Lock Screen and Dynamic Island leading trailing layout, attributes and content state, system clock updates".
- No new runtime library/service (LLM review is out of band). Korean apply work cites the landed pilot (#287) contract plus this bundle; no independent Context7 fetches were performed in this change.
