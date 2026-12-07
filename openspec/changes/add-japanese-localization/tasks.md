## 1. Rebase + shared-contract sync (before any locale work)

- [ ] 1.1 `git fetch origin`; rebase this branch onto current `origin/main` — and only `origin/main`: never rebase onto the German #287 feature branch or any other feature branch. The first shared wiring/shipment gate additionally requires the rebased-onto `origin/main` to contain the landed German shared policy; until it lands, only non-shipping locale-specific preparation (§2–§3) may proceed, and only after each proposal approval
- [ ] 1.2 Read the landed-or-active state of German #287 and the #241 epic gates; adopt the length rule in force at apply time (baseline 1.3× hard block, or #287's approved flag-based successor) and record which regime governs this change. Non-shipping locale-specific preparation (translation drafts, review packet assembly) proceeds independently of #287's landing; shared wiring and shipment do not
- [ ] 1.3 Re-confirm the shared Context7 bundle (ICU `/unicode-org/icu`, HIG `/websites/developer_apple_design_human-interface-guidelines`, SwiftUI `/websites/developer_apple_swiftui`, ActivityKit `/websites/developer_apple_activitykit`; pin iOS 18 SDK via Xcode 16+) for doc drift; record any drift in design.md, otherwise record "no drift"
- [ ] 1.4 Resolve the `LocalizationTests.expectedLocales` overlap by cumulative union: keep every locale sibling changes added, append `ja`; never drop a locale, never pin a permanent exact count; never edit shared `localization` baseline requirements or `AGENTS.md` U4 wording (owned by #287)

## 2. Locale scaffolding

- [ ] 2.1 Create `TimeOfLife/Localization/ja.lproj/` with `Localizable.strings` skeleton covering all ~316 `L10n` keys + `catalogIcon.*` names (values TODO, never committed untranslated) and `Localizable.stringsdict` with `history.search.summary` `other`-only (CLDR Japanese cardinals: no `one` form)
- [ ] 2.2 Wire `ja.lproj` into `project.yml` (app-target sources entry + one explicit appex `Localizable.strings` resource file entry), run `xcodegen generate`, verify app + `LifioLiveActivities` appex bundles resolve `ja`
- [ ] 2.3 Run mechanical checks on the skeleton: `plutil -lint`, key-order parity vs `en`, zero format-specifier mismatches (positional `%N$` reordering allowed)

## 3. Translation + LLM adjudication (three distinct families)

- [ ] 3.1 Translator pass (family A): fill all keys in です・ます調 with Japanese counter phrasing (no English singular/plural imposition) + per-key confidence + register declaration; record model ID/variant
- [ ] 3.2 Calibrate the judge on a small Japanese sample with planted blockers (wrong action, placeholder, plural, date-ordering); proceed to the full pass only after the judge catches the planted blockers; record calibration evidence (if the first-choice judge `openai/gpt-6.2-sol#high` is unavailable or not independent, calibrate a replacement and record why — never silently reuse the author model)
- [ ] 3.3 Back-translator pass (family B, blind): back-translate candidates to EN without the source or prior rationale; record divergences; record model ID/variant
- [ ] 3.4 Reviewer pass (family C / calibrated judge): adjudicate source vs candidate vs back-translation; per-key verdicts (pass/revise/block), reasons + proposed fixes for flagged keys, length ratios vs EN, tight-surface risk list; record model ID/variant
- [ ] 3.5 Fix must-fix keys under the in-force length rule + rendered-truncation proof from `/tmp` screenshots (never committed); re-run the judge on rewritten keys only
- [ ] 3.6 Assemble the #241 review packet (stable keys, source/candidate, screen + purpose, glossary/register, placeholder notes + fixture values, per-key verdicts, model IDs, calibration evidence, re-review outcome) + separate blind back-translation input; author sign-off with no unresolved blockers; call the result LLM-reviewed, never native-verified. If any step cannot use three distinct families, record the deviation explicitly (per the `expand-localizations` precedent) and transfer residual tone risk to sign-off — do not claim gates that did not run

## 4. IME, line breaks, dates (Japan region device)

- [ ] 4.1 Exercise kana-to-kanji IME composition + commit in Track name field, My Day composer, and History search; confirm committed text lands intact and search filters on committed text (file a fix task here if marked-text filtering misbehaves)
- [ ] 4.2 Verify Japanese line breaks (kinsoku) and 年月日 ordering with device language Japanese + region Japan; confirm 12/24-hour times appropriate to the region; no custom ordering code added
- [ ] 4.3 Smoke-test on a compact iPhone and iPad at default and accessibility text sizes: no clipped action labels, overlapping controls, or blocked flows across Recents chips, History pinned header, and Insights footnote; check VoiceOver labels; record build, devices, locales, and results for the PR

## 5. Whole-app coverage + seeding (no behavior changes)

- [ ] 5.1 Cover in `ja` with no English/raw-key fallback: Welcome/guest mode, sign-in and Enable-sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, accessibility labels, running + saved Live Activity copy; verify unsupported-language fallback stays clean
- [ ] 5.2 Assert new guest/account datasets created under Japanese device language seed Japanese starter names; assert language switch renames nothing, rewrites no user text, and changes no timer/planner/sync behavior; no data/schema/backend changes
- [ ] 5.3 Confirm out-of-scope items untouched: no App Store screenshots/listings (#285), no backend OTP-email changes, no website changes, no String Catalog migration, no `L10n` key changes

## 6. Tests, linters, build

- [ ] 6.1 Widen `LocalizationTests`: `expectedLocales` union incl `ja`; `ja` stringsdict `other`-form resolution; format-specifier identity/type incl `ja`; appex `ja` resolution
- [ ] 6.2 `swiftlint lint --strict` green; `xcodebuild` build warning-free (app/test warnings are errors via `project.yml`)
- [ ] 6.3 `xcodebuild test -scheme TimeOfLife` green on a booted-sim-by-ID destination (one `xcodebuild` at a time per `docs/ios-test-loop.md`)
- [ ] 6.4 Run both implementation-time gates per S5 with no waivers: backend (`gofmt -l .` empty, `go vet ./...`, `golangci-lint run`, `go test ./...`) AND iOS (`swiftlint lint --strict`, warning-free `xcodebuild` build, `xcodebuild test`); record both results even though this change touches no `backend/` paths
- [ ] 6.5 `openspec validate --all --strict` green; re-check relevant `Requirements/FURPS/*.md` rows (U4 locales); rebase onto `origin/main` a second time before the release PR and re-run affected checks

## 7. Readiness report

- [ ] 7.1 Report artifacts ready with the §1.2 regime recorded, §3.6 deviations (if any), and §4.3 device/build/locale results attached; no commits, no pushes, no PR from this change
