## Context

See proposal.md (Why). Current state: `L10n` enum + five `Localizable.strings` bundles (`en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`), `LocalizationTests` parity over five bundles, U4 rule at five locales, XcodeGen `project.yml` resources shipping five `.lproj` dirs to the app + `LifioLiveActivities` appex. The approved delta (specs/localization/spec.md) registers `de` alongside the required five under a cumulative allowlist, with a calibrated three-family review and an order-independent format-argument check. Constraints: LocalStore is the single mutation chokepoint (strings-only change, seeding path untouched except for new-dataset German names); no raw `Color` literals; no binaries in git.

## Goals / Non-Goals

**Goals:**

- Ship a `de` (Germany) bundle with CI parity across every registered locale and an auditable pilot review packet that later locales (#284, #286, #288–#292) reuse unchanged.
- Prove tight-surface fit for German compounds before merge (length-ratio analysis + rendered screenshots in `/tmp`, never committed).
- Keep `L10n` keys stable (only tests + bundles widen; new strings ride the registered-locale U4 rule).

**Non-Goals:**

- No other locale, no #285 screenshot/listing work, no backend OTP email localization, no String Catalog migration (stay on `Localizable.strings`; catalog switch remains a separate change).

## Decisions

### 1. `de.lproj` alongside the five, BCP-47 `de`, Germany region for QA

Why: one registration per locale in the cumulative allowlist; `de` needs no script/region subtag. QA pins the Germany region so 24-hour times, `de` plurals, and date formats photograph deterministically. Alternative (generic `de` with floating region) rejected: time-format assertions would be region-flaky.

### 2. Single declared `du`/`Sie` register in a reusable pilot glossary

Why: German ships twice the formality risk of the current five; declaring one register in the glossary (published as the pilot artifact for #241 reuse) makes reviewer verdicts mechanical. Alternatives considered: per-screen register (rejected — inconsistent voice across auth vs. Track); deferring the choice to the translator (rejected — unauditable).

### 3. Order-independent format-argument check per identity/type

Why: German word order legitimately reorders placeholders (`%@ hat %@ ...`); a positional string comparison would false-block. The check parses each key's format specifiers and compares the multiset of (identity, type) per key, allowing positional moves but rejecting added/dropped/changed types. This is the mechanical companion to the LLM verdict, not a substitute.

### 4. `Localizable.stringsdict` for German plurals; system formatters for dates/times

Why: `de` plural categories come from CLDR, not from translator intuition; a `stringsdict` encodes them once and the plural test (zero/one/multiple) pins them. Dates, 12/24-hour times, intervals, durations, and counts stay on system formatters under the Germany region — no hand-rolled grammar.

### 5. Three-family pilot pipeline with seeded calibration

Why: the #241 gate requires translator (family A) → blind back-translator (family B, separate packet, candidate + neutral context only) → independent judge (family C, default `openai/gpt-6.2-sol#high` iff independent of A/B). Calibration on a small Arabic + Japanese sample with planted blockers (wrong action, placeholder, plural, bidi ambiguity) proves the judge catches real failures before the full `de` pass costs tokens. A single-family pass is explicitly not a substitute (precedent: the zh/es/pt expansion recorded this deviation and transferred residual risk to author sign-off).

### 6. Seeding touches new datasets only

Why: `LocalStore` seeds starter categories per account/guest file on first open; German names apply to files created after this change. Changing app language never renames existing categories, rewrites user text, or alters timer/planner/sync — enforced by keeping the seeding gate (`already-seeded files never gain new names`) unchanged.

## Risks / Trade-offs

- [German compounds overflow Recents fixed-height area, History pinned headers, Insights footnote] → Mitigation: 1.3× flag routes to review; rendered fit at default + accessibility sizes on compact iPhone and iPad gates release; prefer accurate short labels or reflow over clipping.
- [Appex bundle misses `de`] → Mitigation: `xcodegen generate` + test asserting the appex bundle resolves every registered locale.
- [`de` device fallback surprises (e.g. `de-AT`/`de-CH` devices)] → Mitigation: explicit `de` registration + QA on an Austrian/Swiss-region device showing `de` fallback; documented in tasks.
- [Single-family availability forces a deviation] → Mitigation: record the deviation explicitly (which roles collapsed, what mechanical verification substituted) and transfer residual tone risk to author sign-off; never silently claim three-family review.
- [Scope creep into #285 decks or other locales] → Mitigation: tasks reference but do not implement them; deck-distinction requirement keeps product names vs persona fiction separate.

## Migration Plan

No migration: additive `de.lproj` + test widening. Rollback = revert the `de` dir + test diff; no on-disk format change (pre-release, no compat branches). Deploy behind normal PR checks (swiftlint, xcodebuild build+test, `openspec validate --all --strict`); no version impact. U4 wording in `AGENTS.md` + `docs/project-context.md` gains the cumulative-allowlist rule (one registration per locale, additions never remove shipped locales) at apply time.

## Open Questions

- None that change specs, approach, or tasks. OTP email-template language for `de` is verified (not implemented) during apply; a follow-up issue is filed only if server-side localization is needed.

## Research citations (shared Context7 bundle, fetched by parent; recorded here for audit)

- `/unicode-org/icu` — "CLDR locale-specific plural categories for units and counts, Arabic zero one two few many other, regional numbering systems and locale fallback on localized user interfaces" (ICU fallback/plural reference only; no ICU dependency).
- `/websites/developer_apple_design_human-interface-guidelines` — "Localization adapting text length, international date and number formats, Dynamic Type and accessibility; right-to-left layouts for Arabic".
- `/websites/developer_apple_swiftui` — "iOS 18 SDK (Xcode 16+) SwiftUI localization locale environment, formatting numbers dates and durations, testing with Dynamic Type and semantically mirroring RTL controls".
- `/websites/developer_apple_activitykit` — "iOS 18 SDK (Xcode 16+) Live Activities widget extension Lock Screen and Dynamic Island leading trailing layout, attributes and content state, system clock updates".
- External runtime libraries/services: N/A — LLM review runs out of band, not an app/relay integration. Cross-reference Apple testing docs and the CLDR plural chart for exact cases.

## Apply-time re-confirmation (2026-12-07, task 1.1/1.2 — no drift)

- `/unicode-org/icu` still resolves (library rank 3, benchmark 60.01;
  `/websites/unicode-org_github_io_icu*` now rank higher — same content
  family, no pin change needed). German CLDR cardinal rule re-confirmed:
  `one` (integer 1) + `other` (everything else incl. 0) — matches the
  `de` stringsdict shape (one/other, same as `en`).
- `/websites/developer_apple_design_human-interface-guidelines`,
  `/websites/developer_apple_swiftui`,
  `/websites/developer_apple_activitykit` all resolve as top hits — no
  drift, no proposal/design changes.
- External runtime libraries/services stay N/A (translation review is
  out of band; no app/relay integration).
