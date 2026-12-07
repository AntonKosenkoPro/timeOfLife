## 1. Research and pilot alignment

- [x] 1.1 Re-confirm the actual shared Context7 queries at apply time (apply-time reconfirmed 2026-12-07: `/unicode-org/icu` plural/fallback reference — "CLDR plural categories one other Greek locale fallback" returned locale-hierarchy fallback rules; `/websites/developer_apple_design_human-interface-guidelines` text-length/Dynamic Type/RTL — "localization adapting text length Dynamic Type accessibility" returned Adaptability/Dynamic Type layout guidance; `/websites/developer_apple_swiftui` iOS 18 SDK locale-environment/formatting/Dynamic-Type — "locale-aware date and duration formatting" returned SystemFormatStyle live-time guidance; `/websites/developer_apple_activitykit` iOS 18 SDK Lock Screen/Dynamic Island layout — "Lock Screen Dynamic Island layout leading trailing" returned ActivityConfiguration compactLeading/compactTrailing guidance; all four IDs resolve with High source reputation. Supplements (no ctx7 IDs): Apple localization-testing + Foundation date-formatting docs, CLDR Greek `one`/`other` table. Pin: iOS 18 SDK via Xcode 16+). Non-shipping prep (this task, translations §2.1–2.2, packet drafts §4.1–4.2) may proceed in parallel after proposal approval.
- [x] 1.2 Gate shared wiring/shipment on fresh `origin/main` carrying the landed German-pilot (#287) policy (gate checked 2026-12-07: `git fetch origin` clean; pilot commit `988dcb61` lives only on `opsx/add-german-localization`, NOT an ancestor of `origin/main`; `origin/main` baseline `openspec/specs/localization/spec.md` still mandates exactly five locales with no pilot policy; no competing `localization` baseline edits since #210; all five shipped locales resolve in this worktree with 316/316 `.strings` keys + `history.search.summary` stringsdict each). VERDICT: wiring/shipment (§2.3–2.4, §3, §5) is BLOCKED — prep only (translations §2.1–2.2 drafts, packet drafts §4.1–4.2) until rebase onto pilot-carrying `origin/main`.

## 2. Greek resources and wiring

- [ ] 2.1 Author `el.lproj/Localizable.strings` covering every `L10n` key with monotonic accents and Greek punctuation (tonos, dialytika, `;` erotimatiko, `·` ano teleia) and consistent action verbs.
- [ ] 2.2 Author `el.lproj/Localizable.stringsdict` with CLDR Greek `one`/`other` variants only for every count key.
- [ ] 2.3 Wire `el` into `project.yml` app + `LifioLiveActivities` resources via `xcodegen generate`; verify Greek selection through iOS settings, unsupported-language fallback, and no raw-key/English fallback in `el`.
- [ ] 2.4 Verify system-formatter dates, 12/24-hour times, intervals, durations, and counts in `el` (no custom patterns; format argument identity/type preserved, positional reordering only).

## 3. Automated coverage

- [ ] 3.1 Extend `LocalizationTests` for `el` bundle and key parity, icon accessibility names, format argument identity/type checks, and `one`/`other` plural coverage; keep CI detecting missing resources, invalid placeholders, and broken plurals.
- [ ] 3.2 Verify new guest/account datasets seed Greek starter categories and that switching to/from Greek renames nothing, reseeds nothing, rewrites no user text, and leaves timer/planner/sync behavior unchanged.
- [ ] 3.3 Type, save, reopen, and search accented Greek text under existing search semantics; verify wrapping and font rendering at accessibility sizes.
- [ ] 3.4 Verify per repo S5 (no API/sync/DB edits in this change — no backend changes expected, backend suites must still pass clean): backend `gofmt -l .` empty + `go vet ./...` + `golangci-lint run` + `go test ./...` green, and iOS `swiftlint lint --strict` + app build + full `xcodebuild test` suite green; re-check the relevant `Requirements/FURPS/*.md` rows — FURPS/U4 shipped-locale doc updates are expected in apply — and update `docs/project-context.md` + related docs/specs accordingly.

## 4. Review packet (LLM-reviewed, not native-verified)

- [ ] 4.1 Prepare the #241 packet (stable keys, source/candidate, screen/purpose, glossary/register, placeholder notes + fixtures, tight-surface screenshots with synthetic data) plus a separate blind back-translation input without source.
- [ ] 4.2 Run three independent model families (translate → blind back-translate → judge with #241 calibration, replacement if unavailable); pin exact model IDs/variants and record per-key verdicts with reasons/fixes.
- [ ] 4.3 Re-review all fixes; close with zero unresolved blockers and label the result LLM-reviewed, not native-verified.

## 5. Runtime QA and handover

- [ ] 5.1 Smoke-test compact iPhone + iPad at default and accessibility Dynamic Type sizes in Greek (Greece): full app incl. guest/sync enrollment, running + saved Live Activity copy, empty/error states; check tight surfaces and VoiceOver labels for clipping/overlap/blocked flows. Flag every `el` key over 1.3× its EN source for reviewer/fit inspection; the ratio alone never requires a rewrite — actual clipping at supported text sizes or an unresolved reviewer blocker does. Gate release on semantic accuracy plus actual fit (pilot-owned rule).
- [ ] 5.2 Record build, devices, locales, and results in the PR; confirm screenshots/listings (#285) and OTP email remain separate scope.
