## Context

See proposal.md (Why) for motivation. Current state: a set of registered locales under `ios/TimeOfLife/TimeOfLife/Localization/<locale>.lproj/`, keyed by the `L10n` enum (`String+Localized.swift`) and pinned by `LocalizationTests` (key-resolution and catalog-icon suites). The pilot change (German #287) owns the shared locale policy (supported-locale/U4 rule text, formatter identity/type, three-model-family calibration, 1.3× flag workflow); this change consumes that contract once landed and adds only the `nl` requirements. Official references: shared verified Context7 bundle via parent #241 (no rerun) — `/unicode-org/icu` (CLDR plural categories, numbering systems, locale fallback), HIG localization (text length, date/number formats, Dynamic Type), SwiftUI iOS 18 SDK (localization, locale, formatting, testing), ActivityKit iOS 18 SDK (Live Activities layouts, attributes, system clock). No new runtime library/service; LLM review is out of band.

## Goals / Non-Goals

**Goals:**

- Add `nl.lproj` (strings + plural `stringsdict`) covering 100% of `L10n` keys plus catalog icon names, readable from both app and `LifioLiveActivities` targets, alongside all currently registered locales.
- Netherlands voice (`je` default, `u` only for explicitly formal source) and `nl-NL` formatting via pilot-specified formatter identity/type.
- Fresh `nl` guest/account starter names with a hard guarantee: language switch never renames, reseeds, or migrates.
- Auditable independent LLM three-family packet/report (German 1.3× flag semantics) plus runtime QA record as the acceptance evidence.

**Non-Goals:**

- No shared-policy invention here: supported-locale list mechanics, U4 wording, formatter types, and calibration stay with the pilot; this change rebases onto `origin/main` once the policy lands.
- No stored-data, backend, OpenAPI, OTP-email, or screenshot-pipeline changes; no persona/deck deliverables (#285 owns those); no Flemish variant.

## Decisions

- **ADDED-only delta on `localization` (no MODIFIED of existing requirements, no hardcoded totals).** Rationale: existing locale requirements stay verbatim and no test/doc pins a locale count, so the pilot and sibling locales evolve without merge conflicts; the `nl` requirements are purely additive. Alternative (MODIFIED with fixed totals) rejected per QA — fragile against parallel landings.
- **Gate shared wiring/shipment on `origin/main` containing the landed pilot policy; never rebase onto the pilot feature branch.** Rationale: only landed `origin/main` is a stable contract base; a feature-branch rebase risks phantom dependencies. Locale-specific preparation (bundle, voice pass, packet) may proceed in parallel once this proposal is approved. Alternative (rebase onto pilot branch) rejected.
- **German 1.3× review flag, not a rejection gate.** Rationale: Dutch compounds legitimately run long; ratio alone blocking would force unnatural abbreviations, while real harm (truncation, unresolved blockers) still fails. Alternative (ratio-as-rejection) rejected per pilot calibration.
- **Plural `stringsdict` for count-sensitive `nl` strings.** Rationale: CLDR `nl` plural categories must select variants at runtime; hardcoded singular/plural branches would mishandle edge counts. Alternative (ad-hoc branching) rejected.
- **System formatters of pilot-specified identity/type for dates/time/count/duration; no hardcoded `nl` patterns.** Rationale: CLDR-driven correctness across iOS versions and zero pattern maintenance; identity/type single-sourced from the pilot. Alternative (custom patterns) rejected — drifts from `nl-NL` conventions.
- **Single `nl` (Netherlands) bundle, no `nl-BE`.** Rationale: scope in #290 is nl/Netherlands Dutch; one variant keeps parity tests and starter names deterministic. Alternative (both variants) rejected — doubles adjudication with no issue demand.
- **LLM-reviewed (three independent families per #241) + runtime QA incl. VoiceOver and genuine Live Activity evidence, no native-verifier gate.** Rationale: matches issue acceptance and the verifiable-without-native-budget precedent; genuine (not simulated) Live Activity pixels prove extension rendering. Alternative (require native sign-off) rejected — blocks release on staffing.
- **Fresh starter names only; language switch is content-neutral.** Rationale: renaming or reseeding on switch would destroy user data trust; starter names apply to newly created guest/account content only. Alternative (translate-on-switch) rejected — data loss risk.

## Risks / Trade-offs

- [Risk] Pilot contract lands with different formatter/type or U4 mechanics → Dutch shared wiring needs rework. Mitigation: no shared wiring or shipment before the landed policy is on `origin/main`; locale-specific prep stays branch-local and rebase-clean.
- [Risk] Dutch compounds overflow tight surfaces (Recents, pinned header, Insights footnote). Mitigation: 1.3× flag triages review; truncation (not ratio) fails — flagged keys rewritten, never overridden by LLM approval.
- [Risk] `je`/`u` inconsistency across keys from parallel translation. Mitigation: single voice pass with per-key formality column in the report; reviewer family arbitrates.
- [Risk] Sibling locale proposals touch the same shared locale list. Mitigation: no hardcoded totals; mechanical list merge at rebase onto `origin/main`; each locale keeps its own delta file.
- [Risk] Accessibility-size overflow on iPad/compact iPhone or VoiceOver misreads. Mitigation: runtime QA matrix covers largest accessibility sizes on both idioms plus VoiceOver pass; failures are blockers.
- [Risk] Simulated Live Activity evidence hides real rendering bugs. Mitigation: require genuine Live Activity pixels (device/simulator live session), not widget previews.

## Migration Plan

No migration: additive bundle only, and language switch performs no rename, reseed, or data change. Rollback is deleting `nl.lproj` + its locale-list entry; stored data and other locales are unaffected.

## Open Questions

None — shared Context7 bundle recorded in proposal/design; formatter identity/type pins and model-family identities resolve from the landed pilot policy on `origin/main` at follow-up.
