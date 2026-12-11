## Why

Lifio ships a set of registered iOS locales and has open demand for Dutch (issue #290, under parent #241). A Netherlands-Dutch (nl) bundle extends Track, auth, sync, guest, and the Live Activities extension to Dutch-speaking users without changing stored data or other registered locales.

## What Changes

- Adds an `nl` iOS string bundle (`nl.lproj/Localizable.strings` + plural `stringsdict`) covering every existing `L10n` key alongside all currently registered locales, preserving siblings (full app + `LifioLiveActivities` extension, including guest/sync surfaces).
- Uses Netherlands Dutch throughout: informal `je` as the default second-person form (switching to `u` only where the source string is explicitly formal), Dutch compound-label conventions, and `nl-NL` dates/time/count/duration via system formatters of the pilot-specified identity/type (no hardcoded formats).
- Adds fresh `nl` guest/account starter names; switching language SHALL NOT rename existing categories, reseed content, or change stored data in any way.
- Ships the standard locale packet + report: independent LLM three-family adjudication per #241 (translator → blind back-translator → reviewer, per-key confidence, je/u choice, risk list) with the German 1.3× review flag (ratio alone is not rejection; truncation in tight surfaces or unresolved blockers fail), plus runtime QA (parity suite green, app locale/fallback, accessibility sizes, VoiceOver, genuine Live Activity evidence).
- Follow-up gate: rebase onto `origin/main` containing the landed German shared policy (#287) before shared wiring or shipment — never onto the pilot feature branch. Locale-specific preparation may proceed in parallel once each proposal is approved.

## Capabilities

### New Capabilities

None — this change introduces no new capability paths.

### Modified Capabilities

- `localization`: add `nl` (Netherlands Dutch) locale requirements — string-bundle + stringsdict coverage alongside all currently registered locales, guest/account starter names with no rename/reseed on language switch, and nl adjudication packet/report requirements. Shared policy mechanics (supported-locale/U4 rule text, formatter identity/type, model-family calibration, 1.3× flag workflow) stay owned by the pilot (German #287); this delta only ADDS the `nl` locale requirements and references the pilot contract.

## Impact

- Affected: `ios/TimeOfLife/TimeOfLife/Localization/nl.lproj/`, `L10n` coverage / `LocalizationTests` locale set, guest/account starter names, locale adjudication packet + report.
- Not affected: stored data formats and existing user content (no rename/reseed on language switch), all other registered locales (preserved; no hardcoded locale totals anywhere), backend API/OpenAPI (no endpoint changes), OTP email copy (separate surface, out of scope), persona/content decks and App Store screenshots #285 (separate change).
- Non-goals: Flemish (nl-BE) as a separate variant; persona/deck deliverables; full-app retranslation workflow changes; any baseline modification competing with the pilot shared contract.

## Research

Shared verified Context7 bundle (via parent #241, no rerun):

- `/unicode-org/icu` — `CLDR locale-specific plural categories for units and counts, Arabic zero one two few many other, regional numbering systems and locale fallback on localized user interfaces` (reference only)
- `/websites/developer_apple_design_human-interface-guidelines` — `Localization adapting text length, international date and number formats, Dynamic Type and accessibility; right-to-left layouts for Arabic`
- `/websites/developer_apple_swiftui` — `iOS 18 SDK (Xcode 16+) SwiftUI localization locale environment, formatting numbers dates and durations, testing with Dynamic Type and semantically mirroring RTL controls`
- `/websites/developer_apple_activitykit` — `iOS 18 SDK (Xcode 16+) Live Activities widget extension Lock Screen and Dynamic Island leading trailing layout, attributes and content state, system clock updates`

No new runtime library/service (LLM review is out of band). Current direct Apple and CLDR sources cited where helpful in design.
