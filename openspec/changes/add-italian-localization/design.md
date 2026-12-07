## Context

See proposal.md (Why). Current state: `L10n` enum + five `Localizable.strings` bundles (`en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`) plus per-locale `Localizable.stringsdict`, `LocalizationTests` parity across five bundles, U4 rule covering the five locales, XcodeGen `project.yml` resources shipping five `.lproj` dirs to the app + `LifioLiveActivities` appex. The `expand-localizations` change established the mechanism (keys frozen, `LocalizedStringKey` fallback, parity tests, three-family LLM adjudication + 1.3× length flag). The German pilot (#287) owns the shared policy updates (supported-locale/U4 wording, format identity/type, judge calibration, 1.3× flag delta). This change adds one locale (`it`) on top of that mechanism: non-shipping locale-specific prep runs in parallel after proposal approval, while shared wiring/shipment rebases on `origin/main` containing the landed German shared policy. Constraints: LocalStore chokepoint untouched (strings only), no new deps, Theme-only views, portrait iPhone-first, tight surfaces (Recents fixed-height area, History pinned header, Insights one-line footnote, entry editor rows).

## Goals / Non-Goals

**Goals:**

- Ship the `it` bundle + `it` plural rules with CI parity and a reviewer-auditable three-family adjudication report.
- Keep keys stable (`L10n` cases unchanged; only bundles + tests widen to include `it`).
- Prove tight-surface rendering for Italian (typically longer than EN) before merge: length-ratio analysis (1.3× over EN is a review flag, not a fail) + rendered screenshots in `/tmp`, never committed per the no-binaries rule; actual clipping, overlaps, or blocked flows fail.
- Run non-shipping locale-specific prep in parallel after proposal approval; shared wiring/shipment rebases on `origin/main` containing the landed German shared policy (never on the pilot feature branch), and rebases again before integration retaining all sibling locales. Make zero competing edits to shared policy.

**Non-Goals:**

- No screenshot sets, marketing art, Store-listing copy, OTP email localization (separate: #285 / server-side / pilot-owned scope).
- No String Catalog migration (stay on `Localizable.strings` + `stringsdict`; catalog switch is a separate change).
- No shared-policy edits (U4 wording, 1.3× rule, format identity/type): pilot-owned.
- No seeding or sync behavior changes: stored data is untouched.

## Decisions

### 1. Stay on `Localizable.strings` + per-locale `stringsdict`, don't migrate

Why: five locales + `L10n` + parity tests already work in this format; adding `it` is one more `.lproj` dir following the exact prior-art pattern. Alternatives considered: Xcode String Catalogs (better plural/variation UI per SwiftUI `/websites/developer_apple_swiftui` localization guidance) — deferred as its own change; this change adds a locale in the current format.

### 2. BCP-47 `it`, Italy anchor

Why: Foundation `/websites/developer_apple_foundation` "Locale language identifier BCP-47 it Italy" — identifiers are BCP-47 and `it` + Italy region is the QA target (24-hour time, dd/MM/yyyy via system formatters). One Italy-anchored variant avoids `it-CH` splits in v1. Alternative (generic fallback reliance) rejected: explicit identifier photographs deterministically, same as prior locales.

### 3. `LocalizedStringKey` + formatters stay as-is; no key renames, no format changes

Why: renaming keys would churn all call sites + tests for zero behavior gain; changing format arguments would break cross-locale parity. Italian durations/counts/dates render through the existing Foundation formatters (per SwiftUI `/websites/developer_apple_swiftui` formatting guidance and the shared bundle's ICU/CLDR reference for plural categories); only positional reordering inside `it` strings is allowed, never identity/type changes (pilot rule). Translators get context from the review packet's screen/purpose/placeholder notes.

### 4. Three-family LLM adjudication reusing the pilot glossary and gates

Why: same no-native-verifier constraint as prior locales. Translator (family A) → blind back-translator (family B, separate session, candidate + neutral context only) → independent judge (family C, first choice `openai/gpt-6.2-sol#high` if independent of A/B, per #241 calibration rule). The judge must catch planted blockers on the pilot-calibrated sample before the full pass; if unavailable, calibrate a replacement rather than silently reusing the author model. Report records pinned model IDs/variants, per-key verdicts (pass/revise/block), reasons, fixes, and re-review outcome; result is labeled LLM-reviewed, never native-verified. The 1.3×-over-EN length signal is a review flag, not a must-fix: release is gated on semantic accuracy and actual rendered fit, and only actual clipping, overlaps, blocked flows, or unresolved judge blockers fail. This change assumes the pilot-approved flag rule via the landed policy, never redefines it.

### 5. Parity tests widen to include `it`; keys frozen

`LocalizationTests`: every `L10n.allCases` resolves non-empty non-key-echo in `it`, format argument identity/type matches across locales (valid positional reordering allowed), `it` plural categories resolve via `stringsdict`, accessibility/icon keys covered, appex bundle resolves `it`. No `L10n` case additions in this change. HIG `/websites/developer_apple_design_human-interface-guidelines` "Localization adapting text length, Dynamic Type and accessibility" constrains layout verification: compact iPhone + iPad at default and accessibility sizes, stacked-layout fallback where crowding appears.

### 6. Seeding reads locale once; language switch never reseeds

Starter categories seed per account file on first open using the locale active at seed time (existing mechanism, unchanged). New `it`-first guest/account datasets seed Italian starter names. Switching language later renames nothing, reseeds nothing, rewrites no user text, and touches no timer/planner/sync path — verified by test + QA scenario, not by new code.

### 7. Parallel prep; shipment rebases on `origin/main` with landed policy

No rebase on the pilot feature branch (`opsx/add-german-localization`) at any point. Non-shipping locale-specific prep (`it` translation, adjudication, tests run in this worktree) proceeds in parallel after proposal approval. Shared wiring/shipment (the `project.yml` + baseline-adjacent contract state) rebases on `origin/main` containing the landed German shared policy, and rebases again before integration, retaining all sibling locales. If the pilot policy has not landed at shipment time, this change waits — it does not fork the shared rules and does not carry them itself.

## Risks / Trade-offs

- [Italian runs longer than EN in tight surfaces (Recents, pinned header, Insights footnote, entry editor)] → Mitigation: length-ratio analysis (1.3× over EN flags keys for review, never auto-fails) + rendered screenshots in `/tmp` with the truncation checklist; only actual clipping, overlaps, or blocked flows block merge.
- [Register drift (tu/Lei/infinitive) across 239+ keys] → Mitigation: adjudication report forces one explicit declared choice; judge rejects on inconsistency.
- [Wrong `stringsdict` plural categories for Italian] → Mitigation: CLDR reference in the shared bundle (Italian `one`/`other`); dedicated plural-resolution tests per count fixture.
- [Appex bundle misses `it`] → Mitigation: `xcodegen generate` + explicit test asserting the appex bundle resolves `it`.
- [`it-CH` / `it-IT` device fallback surprises] → Mitigation: explicit `it` identifier + QA on an `it-CH`-region device documenting fallback; recorded in the PR.
- [Scope creep into screenshots/listings/OTP email/shared policy] → Mitigation: #285 and the pilot own that work; this change's tasks reference but don't implement them.

## Migration Plan

No migration: additive `it.lproj` dir + test widening + `project.yml` resource entry. Rollback = revert the `it` dir + test diff; no on-disk format change (pre-release, no compat branches). Deploy: land behind normal PR checks (swiftlint, xcodebuild build+test, `openspec validate --all --strict`); version bump unaffected. Shipment rebases on `origin/main` containing the landed German shared policy and rebases again before integration, retaining all sibling locales.

## Open Questions

- OTP email template language for `it`: verify current template behavior during implementation; file a follow-up if server-side localization is needed (do not implement here).
- `zh-Hant` tracking/deferral is the parent's scope (#241), not this change's.
