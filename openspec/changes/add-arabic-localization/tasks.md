## 1. Shared contract and gating

- [ ] 1.1 Gate implementation and shipment on `origin/main` carrying the landed German #287 shared policy (locale-list/U4/format-gate wording); never rebase onto a feature branch
- [ ] 1.2 Confirm the #241 shared review packet template, glossary format, and judge-calibration procedure from the pilot before translating (may run in parallel with the RTL pseudolanguage spike after proposal approval)

## 2. Arabic resources and build wiring

- [ ] 2.1 Add `ar.lproj` (`Localizable.strings`, `Localizable.stringsdict` with six CLDR forms) to the app target resource list in `project.yml`
- [ ] 2.2 Add `ar.lproj` to the `LifioLiveActivities` extension resource list in `project.yml` and regenerate with `xcodegen generate`
- [ ] 2.3 Extend `L10n` and `LocalizationTests` parity coverage to `ar` (bundle, key parity, format argument identity/type, icon accessibility names)
- [ ] 2.4 Seed localized Arabic starter categories for new guest/account datasets; verify language switch never renames existing data

## 3. RTL layout pass

- [ ] 3.1 Run the Xcode RTL pseudolanguage as a non-shipping spike (may run in parallel with locale-specific prep after proposal approval); record navigation/back, tab/toolbar order, chevrons, swipe edges, planner reorder, chips, Insights bars
- [ ] 3.2 Audit `chevron.right` sites (`TrackContent`, `CategoryRow`, `LogTimeView`, `PlannerTaskEditorSheet`) for mirroring overrides; keep brand marks, clock glyphs, logical order fixed
- [ ] 3.3 Make `PlannerTaskRow` swipe `offset(x:)` layout-direction-aware and audit `NotesEditorPage` insets for leading/trailing
- [ ] 3.4 Verify real Arabic on Saudi/Egypt settings and Arabic-on-English-system: mixed Latin/Arabic names, notes, punctuation, emails, elapsed timers, `duration:>30m` examples; no stored bidi controls
- [ ] 3.5 VoiceOver pass in Arabic: label language, count/timer reading order, no clipped actions at default and accessibility text sizes on compact iPhone and iPad

## 4. OTP digit normalization

- [ ] 4.1 Normalize Arabic-Indic digits (U+0660–U+0669, U+06F0–U+06F9) to ASCII at the iOS boundary before OTP validate/submit
- [ ] 4.2 Cover manual entry, paste, autofill, and invalid-code paths; assert the wire payload is always six ASCII digits with no protocol change

## 5. Plurals, numerals, calendar, time

- [ ] 5.1 Verify all six CLDR forms in the Arabic History match-count stringsdict at 0/1/2/3/11/100 under both numeral styles (other messages per applicable forms); verify 12/24-hour display and a non-Gregorian calendar
- [ ] 5.2 Verify dates, intervals, durations, and counts via system formatters with no forced digit style

## 6. LLM review and calibration

- [ ] 6.1 Run judge calibration on the seeded Arabic sample with planted blockers (wrong action, placeholder, plural, bidi ambiguity); require all caught
- [ ] 6.2 Produce the full `ar` review packet (three model families/IDs, per-key verdicts pass/revise/block, re-review fixes, synthetic screenshots for tight surfaces); no unresolved blockers; flagged >1.3× keys reviewed for semantic accuracy and actual fit at supported text sizes (ratio flag only, no hard length gate)

## 7. Live Activities

- [ ] 7.1 Extend the payload-locale request to `ar`; verify genuine Lock Screen and Dynamic Island RTL states with Arabic labels and mixed entry text
- [ ] 7.2 Verify Stop behavior unchanged from the Live Activity; record layouts checked and any unavailable surface

## 8. Verification and sign-off

- [ ] 8.1 Smoke-test Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states on compact iPhone and iPad at default and accessibility text sizes
- [ ] 8.2 Run `openspec validate --all --strict` green
- [ ] 8.3 Backend S5 guards (no backend changes expected — OTP normalization is iOS-only): `gofmt -l .` empty, `go vet ./...`, `golangci-lint run`, `go test ./...` green
- [ ] 8.4 iOS S5: `swiftlint lint --strict`, warning-free build, full test suite green; record build, devices, locales, and results in the PR
- [ ] 8.5 Re-check applicable `Requirements/FURPS/*.md` rows and reconcile `docs/project-context.md` (plus related docs if architecture/contract/run steps changed)
