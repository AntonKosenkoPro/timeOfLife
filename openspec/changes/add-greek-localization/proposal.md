## Why

Greek (#292, child of #241) extends Lifio's locale coverage to Modern Greek (`el`, Greece region) so Greek-setting users get a fully translated, locale-correct UI. German (#287) pilots the shared review/QA policy; Greek reuses it instead of redefining it, keeping the change small and rebase-safe.

## What Changes

- Add `el` iOS resources (`el.lproj/Localizable.strings` + `Localizable.stringsdict`) for every existing `L10n` key — full app coverage: Welcome/guest mode, email-OTP + Apple sign-in, sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, accessibility labels, and Live Activity copy (running + saved).
- Wire `el` through XcodeGen (`project.yml` resources) so it ships in the app and the `LifioLiveActivities` extension; verify iOS-settings selection, unsupported-language fallback, and no raw-key/English fallback in `el`.
- Apply Greek locale specifics: monotonic accents and Greek punctuation (tonos, dialytika, `;` as erotimatiko, `·` ano teleia), verb/register choices, `one`/`other` plural handling per CLDR Greek, locale-aware dates / 12/24-hour times / intervals / durations / counts via system formatters (no custom format strings).
- Keep data behavior unchanged: new guest/account datasets seed localized starter categories; switching language never renames/reseeds existing categories, rewrites user text, or alters timer, planner, or sync behavior. Accented Greek input saves, reopens, and searches under existing search semantics.
- Verify layout at default and accessibility Dynamic Type sizes on compact iPhone + iPad (no clipped actions, overlaps, or blocked flows), including VoiceOver labels; full-app runtime QA recorded in the PR.
- Deliver the #241 review packet (stable keys, source/candidate text, screen/purpose, glossary/register, placeholder notes + fixtures, screenshots for tight surfaces) plus a separate blind back-translation input; three independent model families (translate → blind back-translate → judge, judge calibrated per #241), per-key verdicts, re-review of fixes, zero unresolved blockers. Result is called **LLM-reviewed, not native-verified**.
- Depend on the German pilot (#287) for supported-locale/U4 wording, format argument identity/type rules, three-family/judge-calibration procedure, and the 1.3× length-flag rule. Non-shipping preparation can proceed after proposal approval; shared wiring and shipment wait for a rebase onto `origin/main` containing the landed pilot policy.

## Capabilities

### New Capabilities

(none — Greek introduces no new capability; it extends the existing localization contract.)

### Modified Capabilities

- `localization`: Add Greek (`el`) requirements for resources, plural/formatter behavior, review evidence, parity tests, and runtime QA. The German pilot (#287) owns the shared policy; this proposal makes no competing modification.

## Impact

- Affected: `ios/TimeOfLife/TimeOfLife/Localization/el.lproj/` (new), `project.yml` resource lists (app + appex), `LocalizationTests` parity/coverage extensions, starter-category seeding verification, OpenSpec `localization` delta only.
- No backend, API/OpenAPI, sync-protocol, or on-disk format changes. No new dependencies.
- Non-goals (explicit): App Store screenshots/listings (#285 separate), backend OTP email localization (separate), website translation, `zh-Hant`/Spain-Spanish/Canadian-French scope decisions (owned by #241), shared-policy edits (owned by German #287), data migrations or user-text rewrites.

## Research bundle (ctx7, pin: iOS 18 SDK via Xcode 16+; shared bundle verified by parent — do not rerun)

- Shared (parent-verified, recorded here): `/unicode-org/icu` — "CLDR locale-specific plural categories for units and counts, Arabic zero one two few many other, regional numbering systems and locale fallback on localized user interfaces" (reference only); `/websites/developer_apple_design_human-interface-guidelines` — "Localization adapting text length, international date and number formats, Dynamic Type and accessibility; right-to-left layouts for Arabic"; `/websites/developer_apple_swiftui` — "iOS 18 SDK (Xcode 16+) SwiftUI localization locale environment, formatting numbers dates and durations, testing with Dynamic Type and semantically mirroring RTL controls"; `/websites/developer_apple_activitykit` — "iOS 18 SDK (Xcode 16+) Live Activities widget extension Lock Screen and Dynamic Island leading trailing layout, attributes and content state, system clock updates". No new runtime library/service (LLM review is out of band).
- Supplemental official references: [Apple localization testing](https://developer.apple.com/documentation/xcode/testing-localizations-when-running-your-app), [Foundation date formatting](https://developer.apple.com/documentation/foundation/dateformatter), and [Unicode CLDR cardinal rules](https://www.unicode.org/cldr/charts/48/supplemental/language_plural_rules.html) (`el`: `one` and `other`). RTL-specific design is not applicable because Greek is left to right.
