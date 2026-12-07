## Why

Italy is a Tier-1/2 launch market (parent #241), but Lifio ships no Italian UI: every `L10n` key falls back to English for `it`-region users. English-only copy bounces Italian buyers in the same way it did for the zh/es/pt markets, and translating after screenshots are shot (#285) multiplies rework. Add the `it` locale now, alongside the sibling locale issues, while screenshot and listing scope stays separate.

## What Changes

- Add the `it` (Italy anchor) iOS localization: `it.lproj/Localizable.strings` covering every `L10n` key plus `it.lproj/Localizable.stringsdict` for Italian plural rules. No `L10n` key changes.
- Translate with Italy-anchored tone: declare the formality choice (tu/Lei/infinitive-neutral) in the review packet, use consistent imperative/infinitive action verbs for short actions, and natural singular/plural copy for results, durations, and counts. Dates, 12/24-hour times, intervals, durations, and counts render through the existing Foundation formatters (format argument identity/type unchanged, per the pilot contract).
- Cover the full app and Live Activities: Welcome/guest mode, sign-in and sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, accessibility labels, and running + saved Live Activity copy.
- Keep stored data unchanged: new `it`-first guest/account datasets seed localized starter categories; switching app language never renames or reseeds existing categories, rewrites user text, or alters timer, planner, or sync behavior.
- Ship the #241 review packet (three distinct LLM families, blind back-translation in a separate session, per-key verdicts, re-review of fixes, no unresolved blockers) plus the runtime QA smoke matrix. Verdict is **LLM-reviewed, not native-verified**.
- Depend on the German pilot (#287) shared contract — supported-locale/U4 updates, format identity/type rules, three-family + judge-calibration protocol, and the approved 1.3× length-flag delta — before apply/release. Rebase onto the pilot so other locales are retained; this change makes no competing shared-policy edits.
- Wire `it.lproj` into `project.yml` resources (via `xcodegen generate`) so it ships in the app + `LifioLiveActivities` appex.

## Capabilities

### New Capabilities

(none — behavior is covered by the existing `localization` capability.)

### Modified Capabilities

- `localization`: ADDED Italian (`it`) requirements only — string coverage, tone/verb/grammar + fit rules, full-surface + Live Activity coverage with unchanged stored data, and review-packet + runtime-QA gates. The shared locale-count/policy updates (five-locale wording, U4, 1.3× gate) are owned by the pilot #287 and arrive here via rebase, not via competing edits in this change.

## Impact

- Affected: `ios/TimeOfLife/TimeOfLife/Localization/it.lproj/` (new `Localizable.strings` + `Localizable.stringsdict`), `project.yml` resources (one locale added), `LocalizationTests` widening (parity + format + plural assertions include `it`), change-local review packet/report (kept out of git binaries rule: evidence in PR + `/tmp`, never committed).
- No backend, API, sync, or on-disk format changes. No new dependencies. No behavior changes. No `L10n` key renames.
- Non-goals (NOT this change): App Store screenshots/listings (#285), backend OTP email localization, website translation, shared-policy/U4/1.3× edits (pilot #287), other sibling locales.

## Research bundle (shared verified Context7 bundle from parent #241 — do not rerun; pin: iOS 18 SDK via Xcode 16+)

- ICU `/unicode-org/icu` — "CLDR locale-specific plural categories for units and counts, Arabic zero one two few many other, regional numbering systems and locale fallback on localized user interfaces" (reference only; Italian uses a subset — `one`/`other` — verified at apply time by `stringsdict` tests, not by docs).
- HIG `/websites/developer_apple_design_human-interface-guidelines` — "Localization adapting text length, international date and number formats, Dynamic Type and accessibility; right-to-left layouts for Arabic" (RTL portion is Arabic-scope context only; Italian is LTR — layout/fit rules still apply).
- SwiftUI `/websites/developer_apple_swiftui` — "iOS 18 SDK (Xcode 16+) SwiftUI localization locale environment, formatting numbers dates and durations, testing with Dynamic Type and semantically mirroring RTL controls".
- ActivityKit `/websites/developer_apple_activitykit` — "iOS 18 SDK (Xcode 16+) Live Activities widget extension Lock Screen and Dynamic Island leading trailing layout, attributes and content state, system clock updates".
- No new runtime library/service (LLM review is out of band).
- Change-local direct cites (fetched 2026-12-07 before the shared bundle landed): Foundation `/websites/developer_apple_foundation` — "Locale language identifier BCP-47 it Italy" (`Locale.init(identifier:)` accepts BCP-47; `it` + Italy region is the test target); HIG `/websites/developer_apple_design_human-interface-guidelines` — "localization internationalization layout text expansion" (stacked layouts at accessibility sizes; preview every localization at multiple sizes).
- Waivers: no further ctx7 at propose time per parent instruction (shared bundle is authoritative and parent-audited). CLDR Italian plural-rule specifics re-confirmed at apply time (tasks 1.x) with formatter behavior proven by tests.
