# Research re-confirmation (apply-time, prep phase)

Recorded shared Context7 bundle (fetched once by parent #241, cited in `design.md`, reference-only here — no duplicate fetch to avoid six racing bundle pulls):

- `/unicode-org/icu` — CLDR locale-specific plural categories, regional numbering, locale fallback. Used for: `02-fr-candidates.stringsdict` one/other structure (fr `one` covers 0/1), count wording.
- `/websites/developer_apple_design_human-interface-guidelines` — adapting text length, international date/number formats, Dynamic Type + accessibility. Used for: tight-surface watchlist (§2.3/7.1 plan), `« »` + NBSP wrapping rule.
- `/websites/developer_apple_swiftui` — iOS 18 SDK (Xcode 16+) SwiftUI localization/locale environment, formatting numbers/dates/durations. Used for: system-formatter-backed relative dates/durations/intervals/12-24h/count plan (verified on device post-gate, not claimed here).
- `/websites/developer_apple_activitykit` — iOS 18 SDK Live Activities widget/extension layout, attributes/content-state, system clock updates. Used for: `activity.savedWithDuration` → `%@ enregistré` + running/saved copy plan (§3.2, post-gate render check).

Re-confirmation performed 2026-12-07 (prep): design.md pins re-read against current base `9f978e8f`; French is LTR so RTL portions of the bundle apply to sibling locales only; no new runtime library/service involved (LLM review is out-of-band), so no setup/best-practice query applies. No independent ctx7 fetch in this phase per proposal waiver (parent #241 owns the single shared bundle + audit). Full docs-procedure re-confirmation re-runs at implementation resume, after the 1.1 rebase onto the landed common contract.
