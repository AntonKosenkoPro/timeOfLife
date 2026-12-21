## Context

See `proposal.md` — Why for motivation. Current state: five locales (`en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`) wired in `project.yml` (app resources ~line 70, extension ~line 315), `L10n` + `LocalizationTests` parity, per-locale `stringsdict` plurals. `AuthValidator.validateOtpCode` uses `$0.isNumber` (true for Arabic-Indic decimals) while Go `validateCode` (`backend/internal/handlers/auth.go:403`) accepts ASCII `0`–`9` only — an Arabic-Indic code passes the client and fails the server. `LiveActivityService` already carries a payload-locale request mechanism (line 82) that the extension renders from. German #287 (scaffold-only at propose time) owns the shared locale-list/U4 policy rewrite; this change adds files and ADDED requirements only, then gates on `origin/main` carrying its landed policy.

## Goals / Non-Goals

**Goals:**

- `ar` renders correctly on every app-owned surface, the extension, and genuine Live Activity states with zero raw-key/accidental-English fallback.
- RTL correctness comes from semantic layout (leading/trailing, automatic symbol mirroring), with surgical fixes only where code uses physical geometry.
- The OTP path accepts Arabic-Indic input without touching the wire contract or backend.

**Non-Goals:**

- Rewriting the supported-locale list or U4 rule text (owned by #287; consumed here via rebase).
- OTP email translation, email-address policy, localized History query syntax (per #291 boundary).
- New runtime dependencies — LLM review is out-of-band process (shared bundle §Evidence: no new runtime library/service).

## Decisions

- **Locale wiring: new files + two `project.yml` lists, no structural change.** Add `TimeOfLife/Localization/ar.lproj/` (`Localizable.strings`, `Localizable.stringsdict`) to both the app and extension resource lists, then `xcodegen generate`. Alternative (separate extension strings table) rejected: baseline requires the extension to read the same bundles, and the existing payload-locale mechanism already selects by `.lproj` name — extending it to `ar` is a value, not a redesign.
- **RTL via platform semantics; fix only physical-geometry sites.** SwiftUI mirrors `leading/trailing`, stacks, navigation, and semantic SF Symbols automatically (shared SwiftUI bundle: semantically mirroring RTL controls). Audit findings baked in as work: confirm `chevron.right` sites (`TrackContent:335`, `CategoryRow:24`, `LogTimeView:329`, `PlannerTaskEditorSheet:219`) carry no mirroring override (SF `chevron.right` flips by default; a fixed rotation or `flipsForRightToLeftLayoutDirection(false)` would be a bug); make `PlannerTaskRow:165` `offset(x:)` layout-direction-aware so swipe edges and drag follow RTL; audit `NotesEditorPage` insets for left/right vs leading/trailing. `InsightsView:173` bars stay leading-anchored — they mirror with layout direction, which matches HIG chart-mirroring guidance; verify visually rather than pinning.
- **OTP normalization as a boundary function, not validator surgery.** Add a pure `normalizeOtpDigits` mapping (U+0660–U+0669, U+06F0–U+06F9 → ASCII) applied to manual entry, paste, and autofill *before* `validateOtpCode`/submit, so the six-digit invariant and the ASCII-only wire hold by construction. Alternative (relaxing server validation) rejected: `openapi.yaml` pins `^[0-9]{6}$` and #291 forbids protocol change. Note `$0.isNumber` stays as the client shape check — it already accepts the input; normalization makes it submittable.
- **Numerals/calendar/time follow the system, timers stay legible in both styles.** Use system formatters (`Locale.current`/`autoupdatingCurrent`, as `DurationFormatting`/`TimeFormatter` already do) with no forced digit style; verify elapsed timers, History totals, and Insights under both Arabic-Indic and Western digit preferences plus a non-Gregorian calendar. No stored formatting, no bidi controls in persisted strings — bidi correctness is a render-time property (UAX #9 via the OS text stack).
- **Arabic plurals as data, not branches.** The History match-count `stringsdict` carries all six CLDR forms (`zero`/`one`/`two`/`few`/`many`/`other`); other Arabic cardinal messages carry the CLDR-applicable categories each key requires. Format-argument identity/type is preserved throughout; positional reordering explicitly allowed for Arabic VSO-friendly phrasing. Coverage asserts the match count at 0/1/2/3/11/100 × both numeral styles through the existing `LocalizationTests` mechanism extended to `ar`.
- **Review order: seeded calibration before the full pass.** Run the #241 judge calibration on the planted-blocker Arabic sample first (wrong action, placeholder, plural, bidi ambiguity must all be caught); only then translate the full key set. MSA register/glossary choices live in the translator/judge packet, not in code — they cannot change specs or tasks, so they stay out of this doc.

## Risks / Trade-offs

- [Length expansion on tight surfaces] → Arabic runs longer than English on action labels and the Insights footnote; mitigation is reflow-first plus accurate short labels, reusing German-compound experience from the pilot. The >1.3× flag is review-only per the landed shared policy (no hard length gate).
- [German-policy gating] → #287 lands its shared policy on `origin/main` first and this change gates shipment on that main; no rebase onto a feature branch, ever. Mitigation is structural: this delta touches only ADDED requirements and new files, so following the landed policy is mechanical.
- [Pseudolanguage ≠ real Arabic] → the RTL pseudolanguage proves mirroring, not readability; mitigation is the mandated sequence (pseudo first, then real Arabic on Saudi/Egypt settings plus Arabic-on-English-system) with genuine-device Live Activity faces.
- [Autofill/paste bypassing the field formatter] → SMS autofill and paste can inject non-ASCII outside keystroke handling; mitigation is normalizing at submit-time too, not only on keystroke, with a test per entry path.

## Migration Plan

No data migration and no backend deploy. Gate order: implementation and shipment wait for `origin/main` carrying the landed #287 shared policy; then implement, `openspec validate --all --strict`, linters + both suites green, archive. Rollback is a revert: `ar` resources and ADDED requirements are purely additive, and no stored format changes ship.
