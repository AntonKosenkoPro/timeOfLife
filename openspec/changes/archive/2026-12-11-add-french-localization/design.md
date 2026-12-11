## Context

See proposal.md (Why / What Changes). Current state on base `9f978e8f`: the `localization` baseline ships exactly five locales (`en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`) with parity-enforced `LocalizationTests`, and `project.yml` wires those five `Localizable.strings` files into both the app target and the `LifioLiveActivities` extension target (extension reads shared strings from its own bundle at runtime; keep entries in the single sources list per the in-file warning). The shared baseline transition — supported-locale rule wording, order-independent placeholder policy, three-family/calibrated-judge rule, and the length-gate replacement (ratio only a flag after the pilot delta) — is owned by the parallel German change (#287). This change adds only the France-French (`fr`) delta on top of that common contract. Preparation and non-shipping locale-specific verification may proceed in parallel once this proposal is approved; shared wiring/shipment waits for the German policy to land, then rebases onto `origin/main` (never onto the German feature branch) preserving all registered locales, and adopts its rules as-is.

Shared verified Context7 bundle (fetched once by parent #241, reference only — not rerun here):

- `/unicode-org/icu` — `CLDR locale-specific plural categories for units and counts, Arabic zero one two few many other, regional numbering systems and locale fallback on localized user interfaces`
- `/websites/developer_apple_design_human-interface-guidelines` — `Localization adapting text length, international date and number formats, Dynamic Type and accessibility; right-to-left layouts for Arabic`
- `/websites/developer_apple_swiftui` — `iOS 18 SDK (Xcode 16+) SwiftUI localization locale environment, formatting numbers dates and durations, testing with Dynamic Type and semantically mirroring RTL controls`
- `/websites/developer_apple_activitykit` — `iOS 18 SDK (Xcode 16+) Live Activities widget extension Lock Screen and Dynamic Island leading trailing layout, attributes and content state, system clock updates`

Pin: iOS 18 SDK via Xcode 16+. No new runtime library/service (LLM review is out-of-band), so no setup/best-practice query applies. French is LTR, so the RTL-specific portions of the bundle apply to sibling locales, not to `fr` implementation.

## Goals / Non-Goals

**Goals:**

- Deliver a complete, verified `fr` locale (France French) for app + extension with zero English/raw-key leakage and France-correct formatting.
- Produce an auditable #241 review packet for `fr` (three families, per-key verdicts, re-review) claiming LLM-reviewed only.
- Land without conflicting with the German-owned common contract: rebase onto `origin/main` after its landing (never the German feature branch), preserve all registered locales, adopt its placeholder/judge/length-flag rules verbatim.

**Non-Goals:**

- No changes to the shared contract wording, placeholder policy, judge calibration, or length gate (German #287 owns those). No `AGENTS.md` U4 wording edits here.
- No screenshots/listings (#285), backend OTP email localization, website translation, `fr-CA`, or any behavior/schema change (see proposal.md Impact).

## Decisions

- **Delta placement: ADDED requirements under existing `localization` capability** (`specs/localization/spec.md`), no Purpose section. Rationale: follows the `2026-10-27-expand-localizations-zh-es-pt` precedent (same delta path); a new capability path would fork the locale contract per language. Alternative (one capability per locale, e.g. `localization/french`) rejected — it would fragment parity rules across one file per locale.
- **No MODIFIED/REMOVED requirements.** Rationale: already-shipped locales' behavior is untouched; the only wording transitions are German-owned. This guarantees a clean rebase: whatever the common contract becomes, this delta still applies additively.
- **`fr.lproj` mirrors the existing five-locale layout** (`Localizable.strings` + `Localizable.stringsdict`), added to both target resource lists in `project.yml` followed by `xcodegen generate` (never hand-edit `.pbxproj`). Rationale: extension failure modes are documented in `project.yml` comments (duplicate `resources:` block silently dropped; second `sources:` key replaces the list) — mirroring the exact pattern of the existing entries avoids both.
- **Single form of address + shared product-term glossary decided before translation**, recorded in the review packet. Rationale: #286 acceptance explicitly requires consistency (one translation for shared auth/tracking terms); deciding upfront prevents per-key drift that the judge would then flag piecemeal.
- **French punctuation encoded with real non-breaking spaces (U+00A0 before `: ; ! ?`, narrow no-break where the style guide demands) and French apostrophes (U+2019)**, verified by rendering on a compact width, not by byte inspection alone. Rationale: acceptance names wrapping on narrow screens; invisible characters are easy to get right in bytes and wrong on screen.
- **Formatting via system formatters + `stringsdict` plurals for `fr`** (French plural categories per CLDR via the shared ICU reference), verified for relative dates, durations, intervals, 12/24-hour times, and counts. Rationale: direct Apple + CLDR guidance over hand-rolled strings; keeps `fr` correct across France-region settings.
- **Seeding reuses the existing per-dataset seeding path** with French names only for datasets created under French; no migration touches existing files. Rationale: satisfies the seeding requirement with zero data-plane risk.

## Risks / Trade-offs

- [Risk] German-owned common contract lands with placeholder/judge/length rules this delta did not anticipate → Mitigation: rebase before apply and before release; this delta references the shared rule instead of restating it, so adoption is mechanical; run the full localization suite after each rebase.
- [Risk] French strings overflow tight surfaces (Recents chips, History pinned header, Insights footnote) → Mitigation: smoke-test at default + accessibility sizes on compact iPhone and iPad per spec; rewrite offending copy. The length ratio is only a flag after the pilot delta (per the German-owned replacement) — release gates on semantic accuracy and actual fit at supported text sizes, never on the ratio; record results in the PR.
- [Risk] Non-breaking spaces / apostrophes look right in source but break wrapping on device → Mitigation: verify by rendered screenshots on narrow screens (synthetic data), not by source inspection.
- [Risk] Parallel locale branches touch the same `project.yml` resource lists → Mitigation: each branch appends only its own `.lproj` entries; conflicts resolve by keeping all locales (union, never deletion — preserve every registered locale at rebase, not just the original five); final rebase order determined by parent.
- [Risk] LLM judge shares a family with translator or back-translator → Mitigation: three *distinct* families required (spec); pin and record exact model IDs/variants; calibrate per #241 before the full pass.

## Migration Plan

1. Wait for the German shared policy (#287) to land on `origin/main`; then rebase this branch onto `origin/main` (never onto the German feature branch), preserving all registered locales, and adopt its placeholder/judge/length-flag rules verbatim. Preparation and non-shipping verification (translation, review packet, local test runs) may proceed in parallel after proposal approval — only shared wiring/shipment is gated on this rebase.
2. Land `fr.lproj` resources + `project.yml` wiring + test coverage in one PR (fixes #286); reconcile `Requirements/FURPS` rows and U4 documentation wording at implementation (registered locale set, no exact-count policy); no migration, no rollback beyond revert (new files only, no existing behavior touched).
3. Rollback: revert the PR — already-shipped locales and all datasets are unaffected.

## Open Questions

(none — address form, punctuation rules, and QA matrix are fixed by #286 acceptance; shared-contract details defer to the German-owned change by explicit dependency, not by open question.)
