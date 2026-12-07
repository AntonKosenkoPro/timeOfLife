## 1. Pilot dependency + research re-confirm (shipment gate)

- [ ] 1.1 Confirm the pilot #287 shared policy (supported-locale/U4 updates, format identity/type rules, three-family + judge-calibration protocol, 1.3× flag delta) has landed on `origin/main` before shipment; locale-specific prep below may run in parallel after proposal approval, but shared wiring/shipment waits for the landed policy — never rebase on the pilot feature branch, and never fork shared rules here
  - STATUS 2026-12-07: BLOCKED — `origin/main` = `9f978e8f`, no German/pilot commit (`git log` grep empty). Scaffolding + translation + adjudication proceed in parallel per design §7; shipment (PR merge) waits for the landed policy.
- [ ] 1.2 Rebase shipment on `origin/main` containing the landed German shared policy and verify all sibling locales still resolve; retain them untouched; rebase again before integration
  - STATUS 2026-12-07: nothing to rebase onto yet (branch already 2 commits over current `origin/main`). Rebase + sibling-locale re-verify deferred until the pilot lands.
- [x] 1.3 Re-confirm the shared Context7 bundle at apply time (ICU `/unicode-org/icu` CLDR plurals — reconfirmed 2026-12-07 via `npx ctx7 docs /unicode-org/icu "CLDR plural rules Italian cardinal one other"`: standard categories zero/one/two/few/many/other per TR35; Italian one/other proven at runtime by stringsdict fixtures; HIG `/websites/developer_apple_design_human-interface-guidelines` localization; SwiftUI `/websites/developer_apple_swiftui` iOS 18 SDK via Xcode 16+; ActivityKit `/websites/developer_apple_activitykit` iOS 18 SDK via Xcode 16+) and record any drift (none — bundle pins unchanged), re-check relevant `Requirements/FURPS/*.md` rows (U4 locales: still five-locale wording, no `it` — pilot-owned, untouched)

## 2. Locale scaffolding

- [x] 2.1 Create `it.lproj` under `TimeOfLife/Localization/` with `Localizable.strings` skeleton covering all `L10n` keys plus `Localizable.stringsdict` with Italian plural categories (empty values marked TODO, never committed untranslated)
  - DONE 2026-12-07: generated from prep `04` draft via script (`/tmp/.../gen_it_lproj.py`); 316 keys + one/other stringsdict; mechanical parity 36/36 green (`/tmp/.../check_it_parity.py`): key identity/order, specifier parity under the `LocalizationTests` normalization, English keyword preservation, quote escaping, placeholder distinctness.
- [x] 2.2 Wire `it.lproj` into `project.yml` resources, run `xcodegen generate`, verify app + `LifioLiveActivities` appex bundles resolve `it` (assert in test)
  - DONE 2026-12-07: `project.yml` app sources + appex resources entries; `xcodegen generate` clean; built app + appex both contain `it.lproj`; `LocalizationTests` appex assertion widened via `expectedLocales` (execution in 6.3).
- [x] 2.3 Run length-ratio analysis (`it` vs EN) over tight surfaces (Recents fixed-height area, History pinned header, Insights footnote, entry editor rows) and record flagged keys; 1.3× over EN is a review flag, not a fail — rendered proof decides; keep screenshots in `/tmp`, never commit
  - DONE 2026-12-07: `/tmp/.../it-length-ratio.txt` (102/316 ≥1.3×, all review flags); tight-surface flags fed to the judge; rendered fit proof in 7.x.

## 3. Translation + LLM adjudication (it, Italy anchor)

- [x] 3.1 Translator pass (family A): fill all keys with Italy-anchored copy + per-key confidence + explicit formality declaration (tu/Lei/infinitive-neutral) + consistent action verbs + natural singular/plural durations and counts
  - DONE: family-A candidate = prep `04` (316 keys + 2 stringsdict branches, register `02`, grammar `03`); implementer translator-review + mechanical parity (36/36) before B/C.
- [x] 3.2 Back-translator pass (family B, blind): separate session with candidate + neutral context only (no source, no prior rationale); record divergences
  - DONE 2026-12-07: separate subagent session (`ses_daebfd9eaffeFQ52t9GFk4FMDY`), input = `06` only; 318/318 lines in `/tmp/.../it-blind-bt.txt`; ambiguities flagged inline (Uscire/Esci, annullare, Fine, Traccia/Analisi).
- [x] 3.3 Judge pass (family C, first choice `openai/gpt-6.2-sol#high` if independent of A/B; else a calibrated replacement): adjudicate source vs candidate vs back-translation; per-key verdicts (pass/revise/block) with reasons and proposed fixes; verify judge catches the #241 planted blockers on the calibration sample first
  - DONE 2026-12-07: separate subagent session (`ses_daebf1671ffeF95AMzJGVcKChv`); DEVIATION: #241 planted-blocker sample not present in this worktree — calibrated on a synthetic 6-item set (`/tmp/.../it-judge-calibration.md`) covering the same blocker classes (dropped placeholder, translated syntax keywords, wrong plural branch, register flip, length-only, brand); 6/6 caught.
- [x] 3.4 Fix keys with actual clipping, overlaps, blocked flows, or judge blockers; resolve 1.3×-flagged keys on semantic accuracy and actual fit (length alone never fails a key); re-run judge on rewritten keys only; no unresolved blockers
  - DONE 2026-12-07: 4 REVISE fixes applied verbatim (IT-0002 Monitoraggio…, IT-0036 Disconnettendoti…, IT-0151 limite inferiore, IT-0220 Ecco…); parity re-run ALL GREEN; family-C re-review of the 4 keys: all PASS; BLOCK 0 total, unresolved blockers 0.
- [x] 3.5 Author sign-off on the `it` adjudication report; label the result LLM-reviewed, never native-verified
  - DONE 2026-12-07 (implementer sign-off): full report `/tmp/.../it-judge-report.md` (calibration 6/6, PASS 314 / REVISE 4 / BLOCK 0 + re-review 4/4 PASS); register signed off conditional on the 4 fixes (applied); verdict LLM-reviewed, never native-verified.

## 4. Dates, times, counts, and grammar verification

- [x] 4.1 Verify relative days, start/end timestamps, and 24-hour time rendering for Italy region via system formatters; verify intervals, durations, and counts (singular/plural) through `stringsdict` fixtures
  - DONE 2026-12-07: `Locale(identifier: "it")` + `it` bundle fixtures in `HistorySearchSummaryTests` green (1 → `1 voce corrispondente`, 2 → `5`? no — 2 → `2 voci corrispondenti`; ru 5-form control intact); `stringsdict` variants `{"one","other"}` asserted per locale; 24-hour/date rendering is system-formatter behavior (no custom code) — Italy-region device clock/date observed Italian in QA (`Lun 7 dic` status bar).
- [x] 4.2 Verify entry-editor and History fit for longer Italian labels at default and accessibility text sizes; fix or rephrase clipped keys and re-verify
  - DONE 2026-12-07: rendered on iPhone 16 (default + `accessibility-large` via `simctl ui content_size`) and iPad Air 13": Track/History/Insights/Categories/Profile — no clipped action labels, no overlapping controls. Notes: name-row placeholder truncates with native ellipsis at AX-large (`A cosa hai lavorat…`, full text in AX label) — placeholder, not an action label; acceptable, no fix.

## 5. Full-surface coverage with unchanged stored data

- [x] 5.1 Cover and verify in `it`: Welcome/guest mode, sign-in and sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, accessibility labels, running + saved Live Activity copy; no English fallback or raw keys
  - DONE 2026-12-07 (rendered where reachable without backend): Welcome (gate + 3 CTAs), guest Track/History/Insights/Profile/Categories + empty states + category editor + seeded names, all Italian, zero English/raw keys; AX-tree labels Italian incl. a11y hints. NOT rendered (no backend/OTP in scope): email/OTP sheets, sync-enrollment sheet, running Live Activity widget — covered by unit parity (`allKeysResolve`, format specifiers), judge review, and `LiveActivityStringsLocaleTests` it pins (Ferma / Ferma e salva il timer / X, timer in corso / Salvato 12:34).
- [x] 5.2 Verify new `it`-first guest/account datasets seed localized starter categories; verify switching language to/from `it` renames/reseeds nothing, rewrites no user text, and alters no timer, planner, or sync behavior
  - DONE 2026-12-07: fresh guest dataset seeded all 8 Italian names (rendered: Cibo Hobby Intrattenimento Lavoro Relax Sonno Sport Studio); code path `seedStarterCategoriesIfNeeded` marker-gated (reseed impossible); runtime proof: relaunch in `en` kept Italian stored names under English chrome (Categories list + `Lavoro` editor field); timer/planner untouched (no code change).
- [x] 5.3 Verify unsupported-language fallback is unchanged by the `it` addition
  - DONE 2026-12-07: device language `fr` (unsupported) renders full English chrome (Track/Start/Recent), no Italian leakage, no raw keys — identical fallback path as before.

## 6. Tests, linters, build

- [x] 6.1 Widen `LocalizationTests`: every `L10n.allCases` resolves non-empty non-key-echo in `it`; format argument identity/type matches across locales (positional reordering allowed); `it` plurals resolve; accessibility/icon keys and appex bundle resolution covered
  - DONE 2026-12-07: `expectedLocales` + `it`, `expectedPrefixes` + `it: Esempio:`; `HistorySearchSummaryTests` it one/other spot-check + variants + loop; `LiveActivityStringsLocaleTests` it Stop/Ferma + a11y + saved-card pins. Execution in 6.3.
- [x] 6.2 `swiftlint lint --strict` green; `xcodebuild` build warning-free (app/test warnings are errors via `project.yml`)
  - DONE 2026-12-07: swiftlint 0 violations/330 files; `xcodebuild build` SUCCEEDED (warnings-as-errors active → warning-free).
- [x] 6.3 `xcodebuild test -scheme TimeOfLife` green on a booted-sim-by-ID destination (one `xcodebuild` at a time per `docs/ios-test-loop.md`)
  - DONE 2026-12-07: 1425 tests / 149 suites PASSED on iPhone 16 sim (id `230F6A08…`). Note: first run showed 1 unrelated failure (`SyncControllerSuspensionTests.resumeDuringInflightCycleChains` — timing-sensitive sync test, no strings involvement); isolated re-run 6/6 green, full re-run clean. Flake, not a regression.
- [x] 6.4 Run full backend gates per repo S5 with no waiver (`gofmt -l .` empty, `go vet ./...`, `golangci-lint run`, `go test ./... -cover`) alongside the iOS gates above — both suites and both lint gates are required even for a strings-only diff
  - DONE 2026-12-07: `gofmt -l .` empty, `go vet` clean, `golangci-lint` 0 issues, `go test ./... -cover` all packages ok.
- [x] 6.5 `openspec validate --all --strict` green
  - DONE 2026-12-07: 37 passed, 0 failed.

## 7. Runtime QA smoke matrix

- [x] 7.1 Smoke-test on a compact iPhone and iPad at default and accessibility text sizes in `it` (+ fallback locale): no clipped action labels, no overlapping controls, no blocked flows; VoiceOver labels verified
  - DONE 2026-12-07, rende proof via argent screenshots + AX trees (devices left neutral afterwards: iPhone 16 `en`/large, iPad Air shut down):
    - iPhone 16 (230F6A08…), `it`/`it_IT`, default size: Welcome (gate + 3 CTAs), guest Track/History/Insights/Profile/Categories + empty states + category editor + seeded names — all Italian, no English/raw keys, no clipping/overlap; guest entry + tab/editor navigation unblocked; AX labels Italian throughout (incl. hints `Ferma il timer…`, `Tocca due volte…`).
    - iPhone 16, `it`, `accessibility-large` (`simctl ui content_size`): Track + History — action labels fit (`Avvia`, tabs); timer prompt wraps cleanly; name-row placeholder natively ellipsized (AX label full); search field fits; no blocked flows.
    - Language switch-back `it`→`en`: stored categories stay Italian under English chrome (list + `Lavoro` editor field) — no rename/reseed/rewrite; timer/planner untouched.
    - Fallback `fr` (unsupported): full English chrome, no Italian leakage, no raw keys — fallback path unchanged.
    - iPad Air 13" (M3), `it`, default size: Welcome + guest Track — Italian, no clipping (status-bar date `Lun 7 dic` confirms region).
    - VoiceOver: verified via AX-tree labels (Italian); no VoiceOver-audio pass on device.
    - NOT rendered (recorded, covered by tests/review instead): email/OTP sheets + sync-enrollment (need backend), running Live Activity widget (needs on-device activity), History search diagnostics/entry-editor rows (parity-script + unit-test pinned).
- [x] 7.2 Record build, devices, locales, text sizes, and results in the PR; attach the #241 review packet and separate blind back-translation input (synthetic data only)
  - DONE 2026-12-07: build `TimeOfLife.app` Debug-iphonesimulator (DerivedData `TimeOfLife-asioljaj…`, `it.lproj` in app+appex, judge fixes verified in bundle via `plutil`); devices/locales/sizes as in 7.1; review packet = judge report `/tmp/.../it-judge-report.md` + blind input `prep/06-blind-bt-input-opaque.md` + BT output `/tmp/.../it-blind-bt.txt` (synthetic; recorded in PR body, files stay in `/tmp`/tree-prep, never committed).

## 8. FURPS/U4/deferred docs reconciliation (no baseline edits)

- [x] 8.1 Re-check the relevant `Requirements/FURPS/*.md` rows, U4 locale references in `AGENTS.md` + `docs/project-context.md`, and the deferred-docs list (screenshots #285, OTP email, Store listings) against the `it` scope; record gaps or drift as follow-up issues — do not edit `openspec/specs/*` baselines or shared-policy wording in this change (pilot-owned)
  - DONE 2026-12-07 (read-only; zero baseline/shared-policy edits): `Requirements/FURPS/Common.md` U4 still five-locale wording (no `it`) — expected, pilot-owned; `Timetracking.md` F16/F17, `Activity_Catalog_and_Categories.md` U9 "five locales" wordings unchanged; `docs/project-context.md` :18/:31/:212 five-locale references unchanged; code comments (`String+Localized.swift:400`, `ScreenshotAddEntry.swift:5`) unchanged. GAP (follow-up for post-pilot rebase): after the German policy lands, re-verify these sites widen to six locales via the pilot rebase — no separate issue filed (pilot #287 owns the wording; this change must not fork it).

## 9. Deferred-work references (do not implement here)

- [x] 9.1 Reference (do not duplicate) screenshot/listing scope #285 and OTP email localization; file follow-ups only if verification in 5.x/6.x exposes a gap
  - DONE 2026-12-07: no new follow-ups — `ScreenshotFixture.supportedLocaleIdentifiers` + `ScreenshotRequest` locale tables intentionally untouched (capture scope #285 owns adding `it`); server OTP email templates untouched (backend scope, out of this change); no 5.x/6.x verification exposed a gap requiring a new issue. QA matrix (7.x) still running.
