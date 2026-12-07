## 1. Pilot dependency + research re-confirm (shipment gate)

- [ ] 1.1 Confirm the pilot #287 shared policy (supported-locale/U4 updates, format identity/type rules, three-family + judge-calibration protocol, 1.3× flag delta) has landed on `origin/main` before shipment; locale-specific prep below may run in parallel after proposal approval, but shared wiring/shipment waits for the landed policy — never rebase on the pilot feature branch, and never fork shared rules here
- [ ] 1.2 Rebase shipment on `origin/main` containing the landed German shared policy and verify all sibling locales still resolve; retain them untouched; rebase again before integration
- [ ] 1.3 Re-confirm the shared Context7 bundle at apply time (ICU `/unicode-org/icu` CLDR plurals; HIG `/websites/developer_apple_design_human-interface-guidelines` localization; SwiftUI `/websites/developer_apple_swiftui` iOS 18 SDK via Xcode 16+; ActivityKit `/websites/developer_apple_activitykit` iOS 18 SDK via Xcode 16+) and record any drift; re-check relevant `Requirements/FURPS/*.md` rows (U4 locales)

## 2. Locale scaffolding

- [ ] 2.1 Create `it.lproj` under `TimeOfLife/Localization/` with `Localizable.strings` skeleton covering all `L10n` keys plus `Localizable.stringsdict` with Italian plural categories (empty values marked TODO, never committed untranslated)
- [ ] 2.2 Wire `it.lproj` into `project.yml` resources, run `xcodegen generate`, verify app + `LifioLiveActivities` appex bundles resolve `it` (assert in test)
- [ ] 2.3 Run length-ratio analysis (`it` vs EN) over tight surfaces (Recents fixed-height area, History pinned header, Insights footnote, entry editor rows) and record flagged keys; 1.3× over EN is a review flag, not a fail — rendered proof decides; keep screenshots in `/tmp`, never commit

## 3. Translation + LLM adjudication (it, Italy anchor)

- [ ] 3.1 Translator pass (family A): fill all keys with Italy-anchored copy + per-key confidence + explicit formality declaration (tu/Lei/infinitive-neutral) + consistent action verbs + natural singular/plural durations and counts
- [ ] 3.2 Back-translator pass (family B, blind): separate session with candidate + neutral context only (no source, no prior rationale); record divergences
- [ ] 3.3 Judge pass (family C, first choice `openai/gpt-6.2-sol#high` if independent of A/B; else a calibrated replacement): adjudicate source vs candidate vs back-translation; per-key verdicts (pass/revise/block) with reasons and proposed fixes; verify judge catches the #241 planted blockers on the calibration sample first
- [ ] 3.4 Fix keys with actual clipping, overlaps, blocked flows, or judge blockers; resolve 1.3×-flagged keys on semantic accuracy and actual fit (length alone never fails a key); re-run judge on rewritten keys only; no unresolved blockers
- [ ] 3.5 Author sign-off on the `it` adjudication report; label the result LLM-reviewed, never native-verified

## 4. Dates, times, counts, and grammar verification

- [ ] 4.1 Verify relative days, start/end timestamps, and 24-hour time rendering for Italy region via system formatters; verify intervals, durations, and counts (singular/plural) through `stringsdict` fixtures
- [ ] 4.2 Verify entry-editor and History fit for longer Italian labels at default and accessibility text sizes; fix or rephrase clipped keys and re-verify

## 5. Full-surface coverage with unchanged stored data

- [ ] 5.1 Cover and verify in `it`: Welcome/guest mode, sign-in and sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, accessibility labels, running + saved Live Activity copy; no English fallback or raw keys
- [ ] 5.2 Verify new `it`-first guest/account datasets seed localized starter categories; verify switching language to/from `it` renames/reseeds nothing, rewrites no user text, and alters no timer, planner, or sync behavior
- [ ] 5.3 Verify unsupported-language fallback is unchanged by the `it` addition

## 6. Tests, linters, build

- [ ] 6.1 Widen `LocalizationTests`: every `L10n.allCases` resolves non-empty non-key-echo in `it`; format argument identity/type matches across locales (positional reordering allowed); `it` plurals resolve; accessibility/icon keys and appex bundle resolution covered
- [ ] 6.2 `swiftlint lint --strict` green; `xcodebuild` build warning-free (app/test warnings are errors via `project.yml`)
- [ ] 6.3 `xcodebuild test -scheme TimeOfLife` green on a booted-sim-by-ID destination (one `xcodebuild` at a time per `docs/ios-test-loop.md`)
- [ ] 6.4 Run full backend gates per repo S5 with no waiver (`gofmt -l .` empty, `go vet ./...`, `golangci-lint run`, `go test ./... -cover`) alongside the iOS gates above — both suites and both lint gates are required even for a strings-only diff
- [ ] 6.5 `openspec validate --all --strict` green

## 7. Runtime QA smoke matrix

- [ ] 7.1 Smoke-test on a compact iPhone and iPad at default and accessibility text sizes in `it` (+ fallback locale): no clipped action labels, no overlapping controls, no blocked flows; VoiceOver labels verified
- [ ] 7.2 Record build, devices, locales, text sizes, and results in the PR; attach the #241 review packet and separate blind back-translation input (synthetic data only)

## 8. FURPS/U4/deferred docs reconciliation (no baseline edits)

- [ ] 8.1 Re-check the relevant `Requirements/FURPS/*.md` rows, U4 locale references in `AGENTS.md` + `docs/project-context.md`, and the deferred-docs list (screenshots #285, OTP email, Store listings) against the `it` scope; record gaps or drift as follow-up issues — do not edit `openspec/specs/*` baselines or shared-policy wording in this change (pilot-owned)

## 9. Deferred-work references (do not implement here)

- [ ] 9.1 Reference (do not duplicate) screenshot/listing scope #285 and OTP email localization; file follow-ups only if verification in 5.x/6.x exposes a gap
