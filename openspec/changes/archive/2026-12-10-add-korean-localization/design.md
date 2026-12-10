## Context

See proposal.md (Why) for motivation. Current state: the app ships five locales (`en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`; ~316 `L10n` keys with parity enforced by `LocalizationTests`), resources live under `ios/TimeOfLife/TimeOfLife/Localization/<locale>.lproj/` (`Localizable.strings` + `Localizable.stringsdict`) and ship in the app plus the `LifioLiveActivities` appex via XcodeGen (`project.yml`). The shared locale machinery — supported-locale/U4 policy, format identity/type rule, three-LLM-family review protocol with judge calibration, and the 1.3x length flag (review flag only, not a release gate) — is owned by the German pilot (#287); the parent epic (#241) tracks rollout order, and screenshots (#285) plus OTP-email localization are separate scope. This design covers only how the `ko` delta plugs into that frame.

Research citations (shared parent bundle, pin iOS 18 SDK via Xcode 16+, not rerun here): `/unicode-org/icu` (CLDR plural categories, numbering systems, locale fallback) constrains the stringsdict/plural approach; `/websites/developer_apple_design_human-interface-guidelines` (text-length adaptation, international date/number formats, Dynamic Type) constrains the smoke matrix; `/websites/developer_apple_swiftui` (locale environment, formatting numbers/dates/durations, Dynamic Type testing) constrains formatter usage; `/websites/developer_apple_activitykit` (extension layout, attributes/content state) constrains Live Activity copy coverage. No new runtime library/service.

## Goals / Non-Goals

**Goals:**

- Add `ko` (South Korea region) end-to-end: resources, tests, seed decks, review packet, and smoke evidence, gated on the pilot contract.
- Keep the delta additive: no changes to existing locales' strings, no stored-data or behavior changes.

**Non-Goals:**

- No shared-policy design here (review protocol mechanics, CI gate implementation, U4 rewording) — consumed from the pilot.
- No screenshot pipeline, Store-listing, OTP-email, or website work.

## Decisions

- **ADDED-only delta under `localization`.** The existing five-locale requirements are untouched and no exact locale count is asserted here; all eight `ko` requirements are new ADDED blocks. Alternative (MODIFIED rewrite of the five-locale requirement into a ko-inclusive exact-count requirement) was rejected: it would collide with every sibling locale change rebasing in parallel, while ADDED composes cleanly and the pilot owns the eventual baseline merge.
- **Consume, don't fork, the pilot contract.** Model-family pinning, blind back-translation procedure, per-key verdict format, format identity/type validation, and the 1.3x flag are referenced from #287's approved delta, not restated. If the pilot is not yet landed at apply time, apply waits — no local copy of the policy.
- **`ko.lproj` mirrors the existing locale layout** (`Localizable.strings` + `Localizable.stringsdict`), wired through `project.yml` resources and `xcodegen generate` so app and appex read the same bundle. Rejected: String Catalogs migration — out of scope and would touch all locales.
- **Seed decks are Seoul-anchored culture adaptation**, following the established per-market pattern (same timeline shape, locally rewritten entry texts/notes/category names), applied to new datasets only; existing data is never renamed or reseeded (seeding invariance requirement).
- **Korean rendering relies on system formatters** (`Locale(identifier: "ko_KR")`-driven dates/times/intervals, region-appropriate 12/24-hour) plus manual Hangul IME verification (composition/commit/deletion, wrapping) on device — Hangul shaping is an OS behavior, so the design gates on observed device results, not custom text logic.
- **Register choice is decided at translation time.** The spec requires consistency, not a specific level; translator proposes, judge adjudicates, packet records the choice.

## Risks / Trade-offs

- [Pilot lands late or changes shape] → Mitigation: hard apply/release gate on the approved pilot delta; rebase before apply and re-run affected gates.
- [Korean strings expand and clip in tight surfaces] → Mitigation: 1.3x length flag from the pilot contract routes over-long keys to review (flag only, never a release gate); release is gated on semantic accuracy and actual fit at supported text sizes, confirmed by the compact-iPhone/accessibility-size smoke matrix.
- [Politeness/counter errors slip through without a native speaker] → Mitigation: explicit language-specific requirement + judge adjudication; result labeled LLM-reviewed, never native-verified.
- [Parallel locale changes conflict in shared files] → Mitigation: change touches only `ko`-scoped resources plus additive test entries; rebase retains other locales; shared files (`project.yml`, U4 wording) converge through the pilot.

## Migration Plan

Additive only: new `ko.lproj`, additive test/CI entries, new seed deck. No data migration, no backend deploy, no API change. Rollback is deleting the `ko` resources and reverting the wiring — existing locales and user data are unaffected.

## Open Questions

- Formal vs. informal register for Korean instructional copy: deferred to translation with judge adjudication (spec constrains consistency only, so this does not change requirements or tasks).
