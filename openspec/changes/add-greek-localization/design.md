## Context

See proposal.md Why. Current state: already-shipped locales (`en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`) with `L10n`-keyed bundles wired via XcodeGen into the app + `LifioLiveActivities`; `LocalizationTests` enforces parity. Greek adds the `el` bundle under the same mechanism. The German pilot (#287) owns the shared policy. Shared wiring and shipment rebase onto `origin/main` with that policy landed; the review packet and Greek copy can be prepared after proposal approval. Pin: iOS 18 SDK via Xcode 16+.

## Goals / Non-Goals

**Goals:**

- Ship `el` with full key parity, correct `one`/`other` plurals, and system-formatter dates/times/intervals/durations/counts.
- Prove no data-behavior change (seeding only for new datasets; accented text round-trips under existing semantics).
- Deliver an auditable LLM-reviewed packet + compact-iPhone/iPad runtime QA at default and accessibility sizes.

**Non-Goals:**

- No shared-policy edits (German pilot owns them); no baseline-spec rewrites beyond the `el` ADDED delta.
- No screenshots/listings (#285), OTP email localization, website copy, data migrations, or new dependencies.

## Decisions

- **Bundle placement + XcodeGen wiring**: new `TimeOfLife/Localization/el.lproj/` (`Localizable.strings` + `Localizable.stringsdict`) listed in `project.yml` resources for both app and appex targets, then `xcodegen generate`. Rationale: identical to the already-shipped locales, so fallback and extension behavior inherit. Alternative (`.xcstrings` catalog) rejected: would churn all locales and tooling.
- **Plurals via stringsdict `one`/`other` only**: Greek cardinal rules use those two variants. Rationale: [CLDR's Greek rules](https://www.unicode.org/cldr/charts/48/supplemental/language_plural_rules.html) and the shared ICU reference support testing both branches.
- **System formatters only**: dates/times via `DateFormatter` style or `FormatStyle.dateTime.locale(...)`, numbers/durations via locale-aware formatting; no hard-coded Greek patterns. Rationale: [Foundation date formatting](https://developer.apple.com/documentation/foundation/dateformatter) and the shared SwiftUI guidance; honor the user's region and time-display preferences.
- **Accent-preserving storage, unchanged search**: user text stored verbatim; Greek input exercised against existing search operators (plain, `in:`, phrases, `has:`) without new folding rules. Rationale: avoids data-behavior drift; matches spec's "existing semantics" clause.
- **Review reuse, not reinvention**: glossary/register, packet shape, fixture conventions, and judge calibration come from the pilot; Greek supplies only locale-specific entries (accents/punctuation, verb choices, `one`/`other` copy). Three independent families, blind back-translation in a separate session, per-key verdicts, re-review. Rationale: satisfies #241 gates without competing policy edits.
- **QA matrix**: compact iPhone + iPad × default + accessibility Dynamic Type × Greek (Greece) × guest + account; Live Activity running + saved copy; VoiceOver labels; tight surfaces (Recents, History pinned headers, Insights footnote, auth/destructive actions) checked for the 1.3× flag and actual fit. Rationale: per shared HIG "adapting text length, Dynamic Type and accessibility" and ActivityKit "leading trailing layout" guidance.

## Risks / Trade-offs

- [Risk] Long Greek words clip tight surfaces → Mitigation: prefer accurate short labels/reflow per checklist; the 1.3× flag routes to reviewer/fit inspection (ratio alone never requires a rewrite) and runtime smoke plus zero unresolved blockers gates release.
- [Risk] Accent/punctuation errors (monotonic vs polytonic, `;`/`·` misuse) → Mitigation: glossary rule + judge pass focused on accents/punctuation; back-translation catches semantic drift.
- [Risk] Pilot shared contract lands later/differently → Mitigation: apply/release gated on approved pilot delta; rebase before apply and re-run parity tests.
- [Risk] Live Activity layout surprises at accessibility sizes → Mitigation: verify running + saved states on both devices per ActivityKit leading/trailing guidance; system clock surfaces stay real (no pinning).
- [Risk] Judge unavailable or shares a family with author → Mitigation: calibrate a replacement per #241 rather than silently reusing the author model; record exact model IDs/variants.

## Migration Plan

1. Rebase onto `origin/main` with the approved pilot delta; confirm other locales still resolve.
2. Land `el` resources + XcodeGen lists + test extensions in one change; no migration (new files only).
3. Rollback: remove `el` from `project.yml` + delete `el.lproj` (no data to migrate back).

## Open Questions

(none — locale-specific unknowns such as final verb/register picks are resolved inside the review packet's per-key verdicts, which do not change specs, approach, or task breakdown.)
