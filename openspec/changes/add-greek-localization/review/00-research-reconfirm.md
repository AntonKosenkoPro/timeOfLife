# 00 — Research re-confirm (task 1.1, prep)

Date: 2026-12-07. Base: `origin/main` @ `9f978e8f` (no rebase needed — worktree base already equals `origin/main`; see `git status`).

## Pinned ctx7 library IDs (re-confirmed at apply time, 2026-12-07)

| # | Query | Resolved ID | Pin |
|---|-------|-------------|-----|
| 1 | ICU — CLDR locale-specific plural categories / fallback | `/unicode-org/icu` | reference only (supplement: CLDR chart below) |
| 2 | HIG — localization adapting text length, international date/number formats, Dynamic Type, accessibility | `/websites/developer_apple_design_human-interface-guidelines` | design guidance only |
| 3 | SwiftUI — iOS 18 SDK locale-environment, formatting numbers/dates/durations, Dynamic Type | `/websites/developer_apple_swiftui` | iOS 18 SDK via Xcode 16+ |
| 4 | ActivityKit — iOS 18 SDK Live Activities Lock Screen / Dynamic Island layout | `/websites/developer_apple_activitykit` | iOS 18 SDK via Xcode 16+ |

Docs spot-checks (this session, no rerun of the parent bundle beyond pins):
- `docs /unicode-org/icu "plural rules one other locale fallback"` → `PluralRulesLoader.getRulesIdForLocale`: locale-hierarchy fallback to closest parent, default rules as final fallback. Consistent with shipping `el` with only `one`/`other` and unchanged unsupported-language fallback.
- `docs /websites/developer_apple_swiftui "locale environment formatting dates durations"` → `SystemFormatStyle` / `Text(.currentDate, format:)` locale-aware rendering. Consistent with design decision "system formatters only, no custom Greek patterns".
- HIG + ActivityKit docs not re-fetched this session: parent-verified bundle recorded in `proposal.md` §Research bundle; no new runtime library/service in this change (LLM review is out of band). Waiver reason recorded: IDs re-confirmed live above; full doc re-read deferred to the wiring/QA pass after the German pilot lands, to avoid duplicate spend.

## Supplemental official references (no ctx7 IDs, per proposal)

- Apple locale testing: https://developer.apple.com/documentation/xcode/testing-localizations-when-running-your-app
- Foundation date formatting: https://developer.apple.com/documentation/foundation/dateformatter
- Unicode CLDR cardinal rules (chart 48): https://www.unicode.org/cldr/charts/48/supplemental/language_plural_rules.html — fetched 2026-12-07; `el` cardinal: `one` examples `1, 1.00…` rule `n = 1`; `other` everything else (`0, 2~16, 100… 0.0~0.9, 1.1~1.6…`). Ordinal: `other` only. Confirms `Localizable.stringsdict` with `one`/`other` variants only for every count key (task 2.2).

## RTL note (from proposal)

Not applicable: Greek is left-to-right; no RTL mirroring design work beyond the inherited SwiftUI behavior.

## Status

Task 1.1 prep portion done (pins recorded here); full task remains open until the pilot policy delta lands on `origin/main` and wiring/shipment unblocks (task 1.2 owns that gate).
