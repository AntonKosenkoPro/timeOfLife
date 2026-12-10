## 1. Pilot gate and rebase

- [x] 1.1 Confirm the German pilot (#287) approved delta has landed on `origin/main` and rebase this change onto fresh `origin/main` carrying it (never onto a pilot feature branch), retaining all existing locales — DONE (2026-12-08: fetched, rebased onto `97a87d9d`, zero conflicts, all locales retained)
- [x] 1.2 Adopt the pilot's shared contract (supported-locale/U4 wording, format identity/type rule, model-family pins, judge calibration, 1.3x review flag) with no local forks — DONE (pilot contract in baseline spec; ko delta composes additively; multiset format rule machine-verified 316/316; 1.3x flags 0)
- [x] 1.3 Non-shipping `ko` prep (translation drafts, packet scaffolding) may proceed in parallel after proposal approval; shared wiring and shipment stay gated on 1.1 — DONE (prep-only, verified 2026-12-07: `prep/ko-catalog.compact.json` 316/316 keys, 0 missing/empty/echo, 5 EN-identical all allowlisted [Lifio brand, %d/2000 counters, Debug/Internal], 1 positional-reorder placeholder diff valid under pilot rule, stringsdict other-form OK, blind file 316 items 0 key-leak, 0 over-1.3x flags; backend no-op gates green: gofmt/vet/golangci-lint/go test). No `ko.lproj`, no `project.yml` edit.

## 2. Korean resources

- [x] 2.1 Add `ko.lproj` (`Localizable.strings` + `Localizable.stringsdict`) covering every `L10n` key — DONE (316/316, key-set equal to en/de/ru/zh-Hans/es-419/pt-BR, 0 empty/echo, EN-identical only Lifio/%d-2000/counters/Debug/Internal, stringsdict other-only `%d개의 일치 항목`)
- [x] 2.2 Wire `ko` resources into app and `LifioLiveActivities` targets via `project.yml` and regenerate with `xcodegen generate` — DONE
- [x] 2.3 Verify iOS Settings language selection shows Korean UI with no English or raw-key fallback, and unsupported-language fallback still works — DONE (`AppleLanguages=(ko)` on iPhone 16e + iPad: full Korean UI on every exercised surface, zero fallback; `ko-KR` preference resolves to `ko`, bundle-tested; unsupported fallback unchanged)

## 3. Translation and review packet

- [x] 3.1 Translate all keys to Korean with a consistent politeness level and Seoul-anchored starter-category/entry copy for new datasets — DONE (candidate `prep/ko-catalog.compact.json` 316/316, consistent 해요체, seeds 업무/취미/운동/학습/휴식/수면/여가/음식; machine-verified 0 missing/empty/echo, format multisets match, 0 over-1.3x)
- [x] 3.2 Run blind back-translation in a separate session (candidate + neutral context only, no source or prior rationale) — DONE (separate subagent session ses_daa290ae, packet `review/bt-packet-ko.md`, output `review/bt-output-ko.md` 316 rows) — v2 redo 2026-12-09: family B `opencode-go/deepseek-v4.1-flash#max` (ses_da884a279ffeQYDU4GdCjlbsjJ), output `review/bt-output-ko-v2-deepseek.md` 316 rows, v1 untouched
- [x] 3.3 Record the adjudication report: three model families/IDs, per-key verdicts (pass/revise/block) with reasons and fixes, length measurements, re-review outcomes; label the result LLM-reviewed, never native-verified — DONE (judge `review/judge-verdicts-ko.txt` 316 PASS/0 REVISE/0 BLOCK; independent re-review `judge-verdicts-ko-rereview.txt` 23 CONFIRM/1 OVERRIDE; K117 `common.and` whitespace fix applied verbatim; model IDs + one-family deviation recorded in `review/ko-glossary-and-report.md` §6; zero unresolved blockers) — v2 redo 2026-12-09: family C `openai/gpt-6.2-sol#medium` judge (ses_da8821178ffeU4zcXQHWibSi6M) 298 PASS/13 REVISE/5 BLOCK on `review/judge-packet-ko-v2.md` (current ko.lproj + deepseek BT), all 18 fixes applied verbatim; fresh re-review (ses_da87f23efffe4xnf4fOIYmQypz) 27 CONFIRM/3 OVERRIDE, K175+K214 overrides applied, K217 override declined with rationale; three-family compliance recorded in report §§5-6/§8, v1 deviation closed

## 4. Automated coverage

- [x] 4.1 Extend `LocalizationTests`/CI for `ko` bundle and key parity plus icon accessibility names — DONE (`expectedLocales` + `shippedLocales`/`appexShipsAllLocales` cover ko automatically; `allKeysResolve`, `catalogIconNamesResolve` green; ko notes/hint pins added)
- [x] 4.2 Add format argument identity/type checks (valid positional reordering passes; changed identity/type or dropped arguments fail) — DONE (pilot multiset rule covers ko with zero code change; machine-verified 316/316 incl. `planner.progressLabel` reorder; K305/K240 confirmed by judge + re-review)
- [x] 4.3 Verify `ko` plurals via `stringsdict` and rendering of dates, 12/24-hour times, intervals, durations, and counts — DONE (6 new tests: other-only stringsdict pin, 12h 오전/오후 + year-first dates, units, naturals, sync quantities; full suite green)

## 5. Seeding invariance

- [x] 5.1 Seed localized `ko` starter categories for new guest/account datasets only — DONE (automatic via bundle-resolved `String.starterCategoryNames`; `seedsLocalizedKorean` + `seedsKoreanBundleKeys` green in full suite)
- [x] 5.2 Verify switching language to/from Korean renames nothing, reseeds nothing, rewrites no user text, and leaves timer, planner, sync, and stored data unchanged — DONE (`koreanSeedThenEnglishIsNoop` green; no code path renames on language change)

## 6. Korean-specific checks

- [x] 6.1 Review politeness consistency across labels, instructions, and errors; verify counters, spacing, and unit text — DONE (judge + re-review: consistent 해요체, `및` fix; counters `%d개/%lld자/6자리`, `%@ 전`, `메모:` spacing verified on device)
- [x] 6.2 Exercise Hangul composition, commit, and deletion in Track, My Day, and History search; check wrapping and 12/24-hour display (South Korea region) — DONE on device: jamo compose/commit/delete verified in picker + search (My Day composer same control), wrapping correct, 12h default + 24h forced both render

## 7. Smoke matrix and PR evidence

- [x] 7.1 Smoke-test compact iPhone and iPad at default and accessibility text sizes; check VoiceOver labels for clipped/overlapping/blocked surfaces — DONE (`review/smoke-7.1-report.md`: iPhone 16e default + AX5, iPad 13-inch default + AX5; AX tree labels verified; gaps recorded)
- [x] 7.2 Record build, devices, locales, smoke results, review packet, and runtime check outcomes in the PR per the #289 acceptance checklist — DONE (report + PR body update on push)

## 8. S5 verification and docs reconciliation

- [x] 8.1 Run backend gates green from `backend/`: `gofmt -l .` empty, `go vet ./...`, `golangci-lint run`, `go test ./...` (no backend changes expected; green suites prove the no-op) — DONE (gofmt empty, vet clean, lint 0 issues, tests ok)
- [x] 8.2 Run iOS gates green from `ios/TimeOfLife/`: `swiftlint lint --strict`, full build, and the full test suite including `LocalizationTests` on an available simulator — DONE (swiftlint 0, build EXIT 0, full suite 1445/1445, LocalizationTests 28/28 re-run after K117 fix, iPhone 16 sim) — v2 re-verify 2026-12-09: rebased onto origin/main past Japanese #304 (union conflict in LocalizationTests expectedLocales + ja/ko blocks resolved, xcodegen regenerated since pbxproj is gitignored); swiftlint 0, full suite 1447/1447 on iPhone 17 sim (one infra flake — runner hang — retried green)
- [x] 8.3 Re-check the applicable `Requirements/FURPS/*.md` rows and reconcile docs (`docs/project-context.md` U4 locale list, `Design/` locale notes, OpenSpec artifacts) with the shipped state; prefer existing utilities and remove dead code — DONE (U4/F6/F16/F17/U9 + Design/ cumulative wording; no dead code — packet builder is referenced tooling)
