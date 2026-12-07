## 1. Research bundle (re-confirm at apply time)

- [x] 1.1 Re-confirm the shared Context7 bundle at apply time and record any drift: `/unicode-org/icu` (CLDR plurals/fallback), `/websites/developer_apple_design_human-interface-guidelines` (localization/text length/Dynamic Type/RTL), `/websites/developer_apple_swiftui` (iOS 18 SDK via Xcode 16+ locale/formatting/testing), `/websites/developer_apple_activitykit` (iOS 18 SDK via Xcode 16+ Live Activities layout); cross-reference Apple testing docs and the CLDR plural chart for exact `de` cases
- [x] 1.2 Record cites/pin drift in proposal/design if any doc changed; external runtime libraries/services stay N/A (LLM review is out of band, not an app/relay integration)

## 2. Locale scaffolding + pilot glossary

- [x] 2.1 Create `de.lproj` under `TimeOfLife/Localization/` with a `Localizable.strings` skeleton covering all `L10n` keys plus `Localizable.stringsdict` for German plurals (empty values marked TODO, never committed untranslated)
- [x] 2.2 Wire `de.lproj` into `project.yml` resources, run `xcodegen generate`, verify app + `LifioLiveActivities` appex bundles resolve every registered locale
- [x] 2.3 Publish the pilot glossary: `de`/Germany product profile, one declared `du`/`Sie` register, noun-capitalization rule, short-label preferences for tight surfaces (Recents, History pinned headers, Insights footnote, auth/destructive actions)

## 3. Translation + LLM adjudication (three-family pilot)

- [x] 3.1 Calibrate the judge on the seeded Arabic + Japanese sample (wrong action, placeholder, plural, bidi ambiguity blockers); default judge `openai/gpt-6.2-sol#high` only if independent of the other two roles, else record the calibrated replacement; do not start the full pass until the judge catches every planted blocker
- [x] 3.2 Translator pass (family A, DRAFT — independent review pending): fill all `L10n` keys with German product copy + German starter-category names under the declared register (persona/entry/notes fiction stays in #285) + per-key confidence + register declaration
- [x] 3.3 Blind back-translation (family B): separate packet with candidate + neutral context only (no source, no prior rationale); record divergences; fixtures synthetic, no other project content
- [x] 3.4 Judge pass (family C): adjudicate source vs candidate vs back-translation; record per-key provenance, risk, and verdict (pass/revise/block); flag every key over 1.3× EN for review
- [ ] 3.5 Review every 1.3×-flagged key (passes on confirmed semantic accuracy + rendered fit); rewrite truncated keys and re-run the judge on rewritten keys only; author sign-off with zero unresolved blockers; result recorded as LLM-reviewed, never native-verified

## 4. German starter categories (new datasets only)

- [ ] 4.1 Assert a freshly created guest/account file seeds the German starter-category names; verify changing app language on an already-seeded file renames/reseeds nothing, rewrites no user text, and alters no timer, planner, or sync behavior

## 5. Tests, linters, build

- [ ] 5.1 Widen `LocalizationTests`: every `L10n.allCases` resolves non-empty non-key-echo in every registered bundle, incl. `catalogIcon` accessibility keys, appex bundle resolution, order-independent format-argument identity/type per key (positional reordering allowed), and locale-specific plurals (zero/one/multiple) plus Germany-region dates, 12/24-hour times, intervals, durations, counts
- [ ] 5.2 `swiftlint lint --strict` green; `xcodebuild` build warning-free (app/test warnings are errors via `project.yml`)
- [ ] 5.3 `xcodebuild test -scheme TimeOfLife` green on a booted-sim-by-ID destination (one `xcodebuild` at a time per `docs/ios-test-loop.md`)
- [x] 5.4 Backend verify per S5 (runs at implementation even with no `backend/` changes): `gofmt -l .` empty, `go vet ./...`, `golangci-lint run`, `go test ./...` green from `backend/`
- [ ] 5.5 `openspec validate --all --strict` green; re-check relevant `Requirements/FURPS/*.md` rows (U4 locales)

## 6. Smoke QA (rendered fit gates release)

- [ ] 6.1 Smoke-test `de` (Germany region) on a compact iPhone and iPad at default and accessibility text sizes: no clipped action labels, overlapping controls, or blocked flows; VoiceOver labels verified; record the build, devices, locales, and results in the PR; check a `de-AT`/`de-CH`-region device falls back to `de`

## 7. Docs + contract updates

- [x] 7.1 Update U4 wording in `AGENTS.md` + `docs/project-context.md` (cumulative-allowlist rule: one registration per locale, this pilot adds `de` to the required five, additions never remove shipped locales); keep `AGENTS.md` short, point to `project-context.md`
- [x] 7.2 Verify OTP email-template language behavior for `de`; file a follow-up issue if server-side localization is needed (do not implement here); confirm #285 screenshot/listing scope stays separate and no binary evidence enters git
