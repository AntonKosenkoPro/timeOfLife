## ADDED Requirements

### Requirement: Italian string coverage

The system SHALL ship user-facing iOS strings in the `it` locale (Italy anchor) alongside the existing locales. Every `L10n` key SHALL resolve to a non-empty, non-key-echo value in the `it` bundle. The `it` locale is selected through iOS settings; unsupported-language fallback behavior SHALL remain unchanged, and no English text or raw key SHALL appear when `it` is active.

#### Scenario: Parity check passes for Italian

- **WHEN** `LocalizationTests` runs against the bundles including `it`
- **THEN** every `L10n` case resolves in the `it` bundle and the suite is green

#### Scenario: Missing Italian key fails the build

- **WHEN** the `it` locale lacks any `L10n` key or returns the raw key
- **THEN** CI reports failure and the change is not mergeable

#### Scenario: Fallback is preserved for other languages

- **WHEN** the device language is not among the shipped locales
- **THEN** the app falls back exactly as before and the `it` addition changes nothing about that path

### Requirement: Italian tone, action verbs, and grammar

Italian copy SHALL use one declared register (formality choice recorded in the review packet) consistently across all keys, natural singular/plural forms for results, durations, and counts via the `it` `Localizable.stringsdict`, and system-locale date/time rendering (Italy conventions, 24-hour). Short actions SHALL use consistent action verbs. Relative days and start/end timestamps SHALL fit the entry editor and History rows without clipping at default and accessibility text sizes.

#### Scenario: Consistent tone and verbs

- **WHEN** a reviewer reads the `it` strings across Track, History, Insights, and Profile
- **THEN** register and short-action verbs are consistent, with the declared choice traceable in the adjudication report

#### Scenario: Correct singular and plural counts

- **WHEN** the app renders a result, duration, or count in `it` (e.g. one vs several matches, minutes, hours)
- **THEN** the singular form is used for one and the plural form otherwise, driven by the `it` plural rules

#### Scenario: Entry editor and History fit

- **WHEN** `it` copy renders in the entry editor and History at default and accessibility text sizes
- **THEN** no action label is clipped and no overlapping control blocks the flow

### Requirement: Full-surface coverage with unchanged stored data

The `it` locale SHALL cover all app-owned screens and states — Welcome/guest mode, sign-in and sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, and accessibility labels — plus running and saved Live Activity copy. New `it`-first guest/account datasets SHALL seed localized starter categories. Changing the app language SHALL NOT rename or reseed existing categories, rewrite user text, or alter timer, planner, or sync behavior.

#### Scenario: Guest and sync states read Italian

- **WHEN** the app runs in `it` through Welcome/guest mode and sync enrollment
- **THEN** all user-facing copy in those states is Italian, with no English fallback

#### Scenario: Live Activity copy is Italian

- **WHEN** a Live Activity runs and is later saved while the app language is `it`
- **THEN** both running and saved Live Activity copy render in Italian

#### Scenario: Language switch preserves data

- **WHEN** the user switches the app language to or from `it`
- **THEN** existing categories keep their names, user text is untouched, and timer, planner, and sync behave exactly as before

### Requirement: Review packet and runtime QA gates

The `it` locale SHALL ship with an adjudication report from three distinct LLM families (translator, blind back-translator in a separate session without the source, independent judge) recording pinned model IDs/variants, per-key verdicts (pass/revise/block) with reasons and proposed fixes for flagged keys, and the re-review outcome; no unresolved blockers SHALL remain. The locale verdict SHALL be labeled LLM-reviewed, never native-verified. Runtime QA SHALL smoke-test a compact iPhone and iPad at default and accessibility text sizes (no clipped actions, no blocked flows, VoiceOver labels verified), with build, devices, locales, and results recorded in the PR.

#### Scenario: Adjudication is auditable

- **WHEN** the author opens the `it` report
- **THEN** source, candidate, back-translation, judge verdict, and length measurements are present for every flagged key, with model families pinned

#### Scenario: Runtime smoke is recorded

- **WHEN** the implementer finishes the `it` smoke matrix
- **THEN** the PR records the build, compact-iPhone and iPad devices, `it` (+ fallback) locales, text sizes, VoiceOver results, and any truncation found and fixed

> Pilot dependency: the shared locale-count/policy updates (supported-locale list, U4 wording, format argument identity/type rules, three-family + judge-calibration protocol, 1.3× length-flag rule) are owned by the German pilot (#287) and reach this change via rebase. This delta adds `it`-only requirements and makes no competing edits to those shared rules.
