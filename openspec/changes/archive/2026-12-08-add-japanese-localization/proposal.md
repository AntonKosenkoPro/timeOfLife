## Why

Lifio ships five locales (`en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`), but Japan — a Tier-1 App Store localization market per parent epic #241 — gets English fallback. GitHub #284 (child of #241) orders Japanese (`ja`, Japan region) with the shared #241 review and QA gates. Adding `ja` now reuses the in-repo locale-expansion pattern (`2026-10-27-expand-localizations-zh-es-pt`) while German #287 pilots the shared baseline transition in parallel.

## What Changes

- Add one iOS localization: `ja` (Japanese, Japan-region anchor). Existing `en`/`ru`/`zh-Hans`/`es-419`/`pt-BR` resources unchanged.
- Translate all ~316 `L10n` keys plus `catalogIcon.*` accessibility names into `ja.lproj/Localizable.strings`, with a `ja.lproj/Localizable.stringsdict` covering locale plurals; `L10n` cases frozen (no key renames/additions in this change).
- Wire `ja.lproj` into `project.yml` (app target sources + `LifioLiveActivities` appex explicit resource files), run `xcodegen generate`.
- Cover the whole app in `ja`: Welcome/guest mode, sign-in and sync enrollment (surfaces from `optional-account-sync`), Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, accessibility labels, running and saved Live Activity copy.
- Apply the #241 shared gates verbatim for `ja`: three distinct LLM families (translation → blind back-translation → calibrated independent judge), per-key verdicts with re-review of fixes, length/fit handling per the rule in force at apply time; result is called LLM-reviewed, never native-verified.
- New guest/account datasets created under a Japanese device language seed localized starter-category names; changing app language never renames/reseeds existing categories, rewrites user text, or alters timer/planner/sync behavior. No data/schema changes, no backend changes.

## Capabilities

### New Capabilities

(none — no new capability; the `ja` requirements extend the existing contract as ADDED-only.)

### Modified Capabilities

- `localization`: ADD Japanese-specific requirements only (ADDED delta at `specs/localization/spec.md` — `ja` resource coverage, register/counter/date rules, IME/line-break behavior, whole-app coverage, seeding behavior, review-packet discipline). No existing requirement is altered; the shared baseline transition stays owned by German #287. Distinct change dirs eliminate file collision: each locale change carries its own `specs/localization/spec.md` under its own change directory.

## Impact

- Affected: `ios/TimeOfLife/TimeOfLife/Localization/ja.lproj/` (new), `project.yml` (`ja` resource entries + `xcodegen generate`), `LocalizationTests` expected-locale pin + `ja` stringsdict/plural coverage, `docs/project-context.md` locale mentions only if they enumerate locales (shared-list wording stays owned by #287).
- Explicit dependency: German #287 owns the shared `localization` baseline transition (supported-locale rules, positional-placeholder validity, 3-family review with calibrated judge, replacing the 1.3× hard block with flag-after-approval). This change SHALL rebase against `origin/main` only (never a feature branch) before apply and again before release, adopt the in-force shared contract at that point (including #287's delta if approved; shared wiring/shipment additionally gates on the rebased-onto `origin/main` containing the landed German shared policy), and resolve the one-line `expectedLocales` overlap by cumulative union — never by dropping another locale or pinning a permanent exact count.
- No backend, API, sync-protocol, or on-disk-format changes. No new dependencies.
- Non-goals (NOT this change): App Store screenshots/metadata/listing copy (#285); backend OTP-email localization; website translation; String Catalog migration; Traditional Chinese (`zh-Hant`), Spain Spanish, Canadian French scope decisions (all #241-epic owned).

## Research bundle (ctx7, pin: iOS 18 SDK via Xcode 16+)

Shared verified Context7 bundle provided by the parent #241 epic (no separate fetch in this change; German #287 pilots it, parent audits):

- ICU `/unicode-org/icu` — "CLDR locale-specific plural categories for units and counts, Arabic zero one two few many other, regional numbering systems and locale fallback on localized user interfaces" (ICU fallback/plural reference only; no ICU dependency). For `ja`: CLDR cardinal plurals are `other` only — the `ja` stringsdict needs no `one`/`few`/`many` forms.
- HIG `/websites/developer_apple_design_human-interface-guidelines` — "Localization adapting text length, international date and number formats, Dynamic Type and accessibility; right-to-left layouts for Arabic" (RTL portion N/A for `ja` — recorded, not silently skipped; evidence: Japanese is LTR, no mirroring work in this change).
- SwiftUI `/websites/developer_apple_swiftui` — "iOS 18 SDK (Xcode 16+) SwiftUI localization locale environment, formatting numbers dates and durations, testing with Dynamic Type and semantically mirroring RTL controls" (mirroring N/A for `ja`, same evidence as above).
- ActivityKit `/websites/developer_apple_activitykit` — "iOS 18 SDK (Xcode 16+) Live Activities widget extension Lock Screen and Dynamic Island leading trailing layout, attributes and content state, system clock updates" (extension reads the same `ja` bundles declared as explicit appex resources).
- External runtime libraries/services: N/A — LLM review is offline/out-of-band, no product integration; evidence: no new dependencies in Impact.
- Cross-references for exact cases: Apple testing documentation (locale-environment testing, Dynamic Type sizes) and the CLDR plural-rule chart (Japanese `other`-only) — cited in design.md; implementer re-confirms no doc drift at apply time.
