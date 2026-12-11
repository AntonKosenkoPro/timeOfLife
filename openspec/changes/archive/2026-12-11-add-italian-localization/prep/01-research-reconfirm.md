# 01 — Research reconfirmation (apply-time, local-only, no new fetch)

> Non-shipping note. Shared Context7 bundle is owned and audited by parent #241;
> per proposal, do not rerun at propose time. This file reconfirms applicability
> to Italian from the LOCAL tree only. No `npx ctx7` call was made this session
> (no network, no spend); re-fetch at shipment time only if the pilot drifted.

## Shared bundle (from proposal §Research bundle, pinned iOS 18 SDK via Xcode 16+)

| # | Library | Query (authoritative) | Reconfirm for `it` |
|---|---|---|---|
| 1 | `/unicode-org/icu` | CLDR locale-specific plural categories for units and counts; regional numbering; locale fallback | Holds. Italian CLDR: cardinals **one / other** only (`one`: exactly `i = 1, v = 0`, i.e. integer 1; `other`: 0, 2+, fractions). Draft `stringsdict` in `03` uses exactly these two branches. No zero/one/few/many branches (unlike Arabic). Verified by tests at shipment, not by docs. |
| 2 | `/websites/developer_apple_design_human-interface-guidelines` | Localization: text expansion, international date/number formats, Dynamic Type + accessibility; RTL layouts | Holds, minus RTL. Italian is LTR — layout/fit rules still apply (stacked layouts at accessibility sizes; preview every localization at multiple sizes). Tight surfaces flagged in `05`: Recents fixed-height area, History pinned header, Insights one-line footnote, entry-editor rows. 1.3×-over-EN is a review flag, never a fail (pilot rule). |
| 3 | `/websites/developer_apple_swiftui` | iOS 18 SDK (Xcode 16+) SwiftUI localization locale environment; formatting numbers/dates/durations; Dynamic Type; semantically mirroring RTL | Holds. No code change: `LocalizedStringKey` + Foundation formatters stay as-is; only positional reordering inside `it` strings allowed, never identity/type changes (format parity test enforces). |
| 4 | `/websites/developer_apple_activitykit` | iOS 18 SDK (Xcode 16+) Live Activities widget extension Lock Screen + Dynamic Island layout, attributes/content state, system clock updates | Holds. Appexs copy (`activity.savedWithDuration`, `timer.compact*`) drafted in `04` (IT-0090..IT-0107); appex bundle-resolution test widens to `it` only at shipment. |
| 5 | Change-local cites (fetched 2026-12-07, before shared bundle landed) | Foundation `Locale.init` BCP-47 `it` Italy; HIG layout text expansion | Holds. QA target: `it` + Italy region (24-hour time, `dd/MM/yyyy` via system formatters, no custom code). `it-CH` fallback surprise recorded as risk; QA documents it at shipment. |

## Drift watch

- No drift detected from local evidence (bundle IDs and queries unchanged since proposal).
- If the German pilot lands with altered bundle pins or a revised 1.3× rule, re-fetch ONLY the
  changed items at shipment time and record the new cites in tasks 1.3 before wiring `it`.
- Waivers: no new runtime library/service (LLM review is out of band) — no best-practice/setup
  bundle item needed. No backend/API surface — no server docs needed.

## FURPS re-check (U4 locales, read-only this session)

- `Requirements/FURPS/Common.md` U4 today: *"Should support localization (English, Russian,
  Simplified Chinese, Latin American Spanish, Brazilian Portuguese)"* — five locales, no `it` yet.
- Expected: pilot #287 widens U4/supported-locale wording; this change arrives via rebase and makes
  NO competing edit here. If at shipment time U4 still lacks the pilot wording, this change WAITS —
  it does not fork the shared rule (tasks 1.1/1.2, 8.1).
- No other FURPS row conflicts with Italian prep (strings-only scope; LocalStore chokepoint,
  Theme-only views, Keychain/OTP rules untouched).
