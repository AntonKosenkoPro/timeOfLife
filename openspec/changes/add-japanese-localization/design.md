## Context

See proposal.md (Why). Current state on this tree (`main @ 9f978e8f`): `L10n` enum (~316 keys, `String+Localized.swift`) + five `Localizable.strings` bundles + one `en` stringsdict (`history.search.summary`, `one`/`other`), `LocalizationTests` parity over a pinned five-locale list (`expectedLocales`), format-specifier equality with positional (`%N$`) reordering allowed, appex-locale test, `project.yml` shipping five `.lproj` dirs to the app plus five explicit `Localizable.strings` resource files to `LifioLiveActivities`. Starter categories seed per dataset with names materialized in the active language (`LocalStore.seedStarterCategoriesIfNeeded`, never renamed after). Guest datasets and Enable-sync enrollment come from the active `optional-account-sync` change on base. Constraints: keys frozen (no `L10n` additions here), `Localizable.strings` format stays (no `.xcstrings` migration), no new deps, Theme-only views, no binaries committed (screenshots/evidence in `/tmp` or attached, never in git).

Shared research bundle (parent #241, pin iOS 18 SDK via Xcode 16+): ICU `/unicode-org/icu` (CLDR plural categories incl. Arabic zero/one/two/few/many/other, regional numbering, locale fallback — reference only, no ICU dependency); HIG `/websites/developer_apple_design_human-interface-guidelines` (text-length adaptation, international date/number formats, Dynamic Type + accessibility; RTL for Arabic); SwiftUI `/websites/developer_apple_swiftui` (locale environment, formatting numbers/dates/durations, Dynamic Type testing, RTL mirroring); ActivityKit `/websites/developer_apple_activitykit` (Lock Screen / Dynamic Island leading-trailing layout, attributes + content state, system clock updates). Exact-case cross-references: Apple testing documentation (locale-environment + Dynamic Type-size testing) and the CLDR plural-rule chart.

## Goals / Non-Goals

**Goals:**

- Ship `ja` with the same mechanics as the shipped locales, plus the `ja`-specific behaviors in `specs/localization/spec.md` (です・ます調 register, Japanese counters with `other`-only plurals, 年月日 date ordering via device formatters, kana-to-kanji IME + kinsoku line breaks).
- Keep the shared contract untouched: this change references the #241 gates and #287's piloted transition but modifies neither; adopt whichever length rule is in force at apply time (baseline 1.3× hard block, or #287's approved flag-based successor).
- Prove tight-surface rendering (Recents chips, History pinned header, Insights footnote) and IME behavior on compact iPhone + iPad at default and accessibility sizes before merge.

**Non-Goals:**

- No shared-baseline edits (supported-locale list, placeholder rules, review-process or length-rule changes — all #287). No `AGENTS.md` U4 wording edits here.
- No String Catalog migration, no key renames, no backend/OTP-email work, no screenshots/listings (#285).

## Decisions

### 1. ADDED-only delta on the existing `localization` capability

Why: the delta at `specs/localization/spec.md` contains ADDED requirements only and alters no existing requirement, so there is nothing to conflict with #287's shared-policy delta at merge: distinct change dirs eliminate file collision (each locale change carries its own `specs/localization/spec.md` under its own change directory; no nested `localization/japanese` capability). The cumulative locale registry is preserved by union, never by rewriting a permanent exact count. Alternatives considered: a nested `localization/japanese` capability — rejected, it would add a domain level the project's flat capability layout does not use and would orphan the `ja` requirements from the `localization` contract they extend.

### 2. Stay on `Localizable.strings`; `ja` stringsdict holds `other` only

Why: matches the five shipped locales and the `expand-localizations-zh-es-pt` precedent; per the ICU/CLDR bundle reference, Japanese cardinals have only `other`, so the `ja` stringsdict defines `history.search.summary` with `other` and no `one` form. The `formatSpecifiersMatchEN` regex compares normalized markers, so the missing `one` entry is not specifier drift. Alternative (copying en's `one`/`other` pair into `ja`) rejected: it would impose English plural wording the spec forbids.

### 3. です・ます調 register; counters per Japanese usage; device-locale dates

Why: です・ます調 is the standard consumer-app register; counters (つ/個/人/回/件…) have no singular/plural axis, so translation must pick the counter per noun, never mirror en quantity words. Dates/times come from device-locale `DateFormatter`/`DateIntervalFormatter` output (年月日 ordering, Japan-appropriate 12/24-hour) with zero custom ordering code — SwiftUI bundle reference covers locale-environment formatting. Alternative (keigo/sonkeigo throughout) rejected: over-formal for a personal tracker; the adjudication report records the register choice for audit.

### 4. `ja.lproj` wired exactly like the shipped locales

Why: `project.yml` gets `TimeOfLife/Localization/ja.lproj` in app-target sources plus one explicit `ja.lproj/Localizable.strings` appex resource file (the appex block requires explicit file entries — YAML duplicate-`sources` would empty the compile phase; see the in-file comment). Then `xcodegen generate`. The existing `shippedLocales`/`appexShipsAllLocales` tests fail loudly if either wiring is missed. No `Info.plist` locale list exists to update (bundle-localization derived).

### 5. Length rule: comply with whichever rule is in force at apply time

Why: the baseline demands the 1.3× hard block; #287 proposes replacing it with flag-for-review + fit-gated release after approval. This change cannot preempt that decision, so tasks rebase onto `origin/main` only (never a feature branch) at apply time and comply with the then-approved rule; the `ja` adjudication packet records per-key EN-length ratios either way, so it satisfies both regimes' evidence needs. Alternative (hard-coding 1.3× into this delta) rejected: it would conflict with #287's delta if approved first.

### 6. IME and kinsoku verified by exercise, not by new formatting code

Why: kana-to-kanji composition (marked text) and kinsoku line breaking are handled by TextKit/SwiftUI automatically; the risk is app-level (filtering on uncommitted marked text in `.searchable`, fixed-height truncation in Recents chips). So the design adds verification tasks (compose + commit in Track/My Day/History search; compact + iPad + accessibility-size passes; VoiceOver labels) rather than new code paths. If exercise finds premature marked-text filtering, the fix rides this change's tasks; otherwise no behavior code changes at all.

## Risks / Trade-offs

- [`ja` translations run long in fixed-height Recents/headers/footnote] → Mitigation: per-key EN-ratio recorded in the packet; rendered truncation pass in `/tmp` on compact iPhone before merge; must-fix under the in-force length rule.
- [Three distinct LLM families unavailable in the implementing session (the `expand-localizations` precedent hit single-family)] → Mitigation: do NOT silently substitute — record the deviation in tasks, transfer residual tone risk to explicit author sign-off, and keep the calibrated-judge step mandatory (calibrate a replacement judge on the planted-blocker sample if `gpt-6.2-sol#high` is unavailable).
- [`expectedLocales` one-line overlap with sibling locale changes (#286–#292)] → Mitigation: rebase against `origin/main` only (never a feature branch) before apply and before release; resolve by cumulative union of locale identifiers, never by dropping one or pinning an exact count; German #287's shared-list edit (if landed) is adopted, not re-declared.
- [Appex misses `ja` despite app wiring] → Mitigation: explicit appex resource entry + `appexShipsAllLocales` test covers it; verify `xcodegen generate` output.
- [Seeding names localize but existing users see no change] → Mitigation: by design (spec: language switch never renames); new-dataset-only seeding is asserted in tests.
- [Scope creep into screenshots/listings/OTP email] → Mitigation: #285 and backend-email work are explicit non-goals with issue links in tasks.

## Migration Plan

Additive: one new `.lproj` dir + `project.yml` entries + test-pin union. No migration, no on-disk format change (pre-release, no compat branches). Rollback = revert the `ja` dir + wiring + test diff. Land via normal PR checks (`swiftlint --strict`, warning-free `xcodebuild` build, `xcodebuild test` on a booted-sim-by-ID destination per `docs/ios-test-loop.md`, `openspec validate --all --strict`, FURPS U4 re-check). Rebase twice on `origin/main` (before apply, before release PR) and re-run affected checks after each rebase.

## Open Questions

- None that change specs, approach, or task breakdown. Register edge cases (loanword katakana vs kanji choices, counter-per-noun picks) are adjudicator decisions recorded in the packet, not design questions.

## Apply-time re-confirmation (2026-12-07, implementer)

- Regime: German #287 (PR #306) still DRAFT/OPEN, not on `origin/main` (`9f978e8f`); #241 epic OPEN. Baseline governs: three-family LLM review, 1.3× hard block. Per-key EN ratios recorded either way.
- Context7 drift check: same library IDs/pins as proposal §Research bundle, reference-only usage (no versioned API calls, no ICU dependency) → **no drift**.
- Single-family deviation (recorded per Risk #2): the implementing session exposes one model family (`muse-spark-1.3-contributor`), so translator/back-translator/judge run in procedurally separated passes (blind opaque-ID input, mapping never consulted during back-translation, planted-blocker calibration before judging) but NOT three distinct families. Residual tone risk transfers to explicit author sign-off; result is called LLM-reviewed, never native-verified.
- Length-rule note: the sole >1.3× key is `emailEntry.email` ("Email"→"メールアドレス", 1.40×) — a short-source artifact; shipped es-419 exceeds the same key at 3.6× ("Correo electrónico"), and the label renders unclipped in the form. Kept with rendered-fit proof + precedent citation, not shortened to an unnatural abbreviation.
- Task 7.1 ("no commits, no pushes, no PR") is superseded by the apply directive: push to existing `opsx/add-japanese-localization`, reuse draft PR #304, no second PR, no ready-for-review, no `/review`.
