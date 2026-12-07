## 1. Pilot gate and rebase

- [ ] 1.1 Confirm the German pilot (#287) approved delta has landed on `origin/main` and rebase this change onto fresh `origin/main` carrying it (never onto a pilot feature branch), retaining all existing locales
- [ ] 1.2 Adopt the pilot's shared contract (supported-locale/U4 wording, format identity/type rule, model-family pins, judge calibration, 1.3x review flag) with no local forks
- [x] 1.3 Non-shipping `ko` prep (translation drafts, packet scaffolding) may proceed in parallel after proposal approval; shared wiring and shipment stay gated on 1.1 — DONE (prep-only, verified 2026-12-07: `prep/ko-catalog.compact.json` 316/316 keys, 0 missing/empty/echo, 5 EN-identical all allowlisted [Lifio brand, %d/2000 counters, Debug/Internal], 1 positional-reorder placeholder diff valid under pilot rule, stringsdict other-form OK, blind file 316 items 0 key-leak, 0 over-1.3x flags; backend no-op gates green: gofmt/vet/golangci-lint/go test). No `ko.lproj`, no `project.yml` edit.

## 2. Korean resources

- [ ] 2.1 Add `ko.lproj` (`Localizable.strings` + `Localizable.stringsdict`) covering every `L10n` key
- [ ] 2.2 Wire `ko` resources into app and `LifioLiveActivities` targets via `project.yml` and regenerate with `xcodegen generate`
- [ ] 2.3 Verify iOS Settings language selection shows Korean UI with no English or raw-key fallback, and unsupported-language fallback still works

## 3. Translation and review packet

- [ ] 3.1 Translate all keys to Korean with a consistent politeness level and Seoul-anchored starter-category/entry copy for new datasets
- [ ] 3.2 Run blind back-translation in a separate session (candidate + neutral context only, no source or prior rationale)
- [ ] 3.3 Record the adjudication report: three model families/IDs, per-key verdicts (pass/revise/block) with reasons and fixes, length measurements, re-review outcomes; label the result LLM-reviewed, never native-verified

## 4. Automated coverage

- [ ] 4.1 Extend `LocalizationTests`/CI for `ko` bundle and key parity plus icon accessibility names
- [ ] 4.2 Add format argument identity/type checks (valid positional reordering passes; changed identity/type or dropped arguments fail)
- [ ] 4.3 Verify `ko` plurals via `stringsdict` and rendering of dates, 12/24-hour times, intervals, durations, and counts

## 5. Seeding invariance

- [ ] 5.1 Seed localized `ko` starter categories for new guest/account datasets only
- [ ] 5.2 Verify switching language to/from Korean renames nothing, reseeds nothing, rewrites no user text, and leaves timer, planner, sync, and stored data unchanged

## 6. Korean-specific checks

- [ ] 6.1 Review politeness consistency across labels, instructions, and errors; verify counters, spacing, and unit text
- [ ] 6.2 Exercise Hangul composition, commit, and deletion in Track, My Day, and History search; check wrapping and 12/24-hour display (South Korea region)

## 7. Smoke matrix and PR evidence

- [ ] 7.1 Smoke-test compact iPhone and iPad at default and accessibility text sizes; check VoiceOver labels for clipped/overlapping/blocked surfaces
- [ ] 7.2 Record build, devices, locales, smoke results, review packet, and runtime check outcomes in the PR per the #289 acceptance checklist

## 8. S5 verification and docs reconciliation

- [ ] 8.1 Run backend gates green from `backend/`: `gofmt -l .` empty, `go vet ./...`, `golangci-lint run`, `go test ./...` (no backend changes expected; green suites prove the no-op)
- [ ] 8.2 Run iOS gates green from `ios/TimeOfLife/`: `swiftlint lint --strict`, full build, and the full test suite including `LocalizationTests` on an available simulator
- [ ] 8.3 Re-check the applicable `Requirements/FURPS/*.md` rows and reconcile docs (`docs/project-context.md` U4 locale list, `Design/` locale notes, OpenSpec artifacts) with the shipped state; prefer existing utilities and remove dead code
