## 1. Common-contract dependency

- [x] 1.1 Wait for the German-owned (#287) common contract to land on `origin/main`; then rebase this branch onto `origin/main` (never onto the German feature branch), preserving ALL registered locales (union — sibling locales may have landed; never drop to the original five). Adopt its placeholder/judge/length-flag rules verbatim and re-run the localization suite.
- [x] 1.2 Confirm no conflicting edits: this branch touches only `fr`-specific files plus additive `project.yml`/`LocalizationTests` entries; shared wording stays German-owned and no exact-count locale policy is introduced.
- [x] 1.3 Gate discipline: preparation and non-shipping locale-specific verification (§§2–6) may run in parallel after French proposal approval; shared wiring/shipment (§7 landing and any shared-list conflict resolution) waits for 1.1.

## 2. French resources and wiring

- [x] 2.1 Create `ios/TimeOfLife/TimeOfLife/Localization/fr.lproj/Localizable.strings` + `Localizable.stringsdict` covering every `L10n` key (France French, single form of address, shared product-term glossary applied uniformly).
- [x] 2.2 Wire both `fr` files into `project.yml` app-target and `LifioLiveActivities` extension resource lists (same pattern as the five existing locales, single sources list), run `xcodegen generate`, verify `fr` renders via iOS-settings selection with no raw-key/English fallback.
- [x] 2.3 Verify French punctuation (non-breaking spaces, U+2019 apostrophes) and wrapping on a compact width; verify relative dates, durations, intervals, 12/24-hour times, and pluralized counts for the France region (Context7: `/websites/developer_apple_swiftui` formatting, `/unicode-org/icu` CLDR plurals — pins recorded in design.md).

## 3. Coverage of app-owned surfaces

- [x] 3.1 Localize and walk through in French: Welcome/guest mode, email-OTP sign-in, Enable-sync enrollment, Track, My Day planner, History/search, Insights, Categories, Profile, editors, empty/error states, accessibility labels (all icon accessibility names included).
- [x] 3.2 Verify running and saved Live Activity copy in French (Context7: `/websites/developer_apple_activitykit` layout/attributes guidance — pins in design.md).

## 4. LLM three-family review (out-of-band, #241 gates)

- [x] 4.1 Prepare the review packet: stable keys, source/candidate text, screen + purpose, glossary/register, placeholder notes with fixture values, screenshots for ambiguous/tight surfaces (synthetic data only).
- [x] 4.2 Run translation (family A) → blind back-translation (family B, separate session, candidate + neutral context only) → independent judge (family C, calibrated per #241); pin and record exact model IDs/variants.
- [x] 4.3 Record per-key verdicts (pass/revise/block) with reasons and proposed fixes; fix flagged keys, re-review, close all blockers; report LLM-reviewed, never native-verified.

## 5. Automated tests

- [x] 5.1 Extend `LocalizationTests`: `fr` bundle/key parity, no key echo or English leak, icon accessibility names, format-argument identity/type under the shared placeholder rule (positional reordering accepted exactly as the common contract permits), `fr` plural rules.
- [x] 5.2 Extend CI-detectable format checks for `fr` (invalid identity/type or broken plurals fail before release); verify date/time/interval/duration/count cases for France region.
- [x] 5.3 Run linters + build green and both test suites green (`gofmt`/`go vet`/`golangci-lint`/`go test ./...`; `swiftlint lint --strict`, `xcodebuild` build + test per `docs/ios-test-loop.md`).

## 6. Seeding and no-regression checks

- [x] 6.1 Verify new guest/account datasets created under French seed French starter categories.
- [x] 6.2 Verify language switching neither renames/reseeds existing categories nor rewrites user text, and timer/planner/sync behavior is unchanged.

## 7. Device QA and PR record (issue acceptance)

- [x] 7.1 Smoke-test on a compact iPhone and iPad at default and accessibility text sizes: no clipped action labels, overlapping controls, or blocked flows; check VoiceOver labels (Context7: `/websites/developer_apple_design_human-interface-guidelines` Dynamic Type/accessibility — pins in design.md).
- [ ] 7.2 Record build, devices, locales, and QA results plus the review packet summary in the PR; confirm out-of-scope items untouched (screenshots #285, backend email, `fr-CA`, schemas/behavior).

## 8. Documentation reconciliation

- [x] 8.1 Reconcile the relevant `Requirements/FURPS` rows and U4 documentation wording (`AGENTS.md`, `docs/project-context.md`) at implementation: describe the registered locale set with no exact-count policy; record the length ratio only as a flag per the landed pilot delta, with release gated on semantic accuracy and actual fit.
