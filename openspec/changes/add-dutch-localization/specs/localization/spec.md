## ADDED Requirements

### Requirement: Netherlands Dutch string-bundle coverage

The system SHALL ship user-facing iOS strings in Netherlands Dutch (`nl`) alongside all currently registered locales, with every `L10n` key resolving to a non-empty, non-key-echo value in the `nl` bundle. The extension target (`LifioLiveActivities`) SHALL read the same `nl` bundle. Stored data formats SHALL remain unchanged.

#### Scenario: Parity check passes for nl

- **WHEN** `LocalizationTests` runs against all registered bundles including `nl`
- **THEN** every `L10n` case resolves in the `nl` bundle and the suite is green

#### Scenario: Missing nl key fails the build

- **WHEN** the `nl` locale lacks any `L10n` key or returns the raw key
- **THEN** CI reports failure and the change is not mergeable

#### Scenario: Sibling locales preserved

- **WHEN** the `nl` bundle is added
- **THEN** all other registered locale bundles remain byte-identical (except mechanical shared-list updates) and their suites stay green, with no hardcoded locale totals in tests or docs

### Requirement: Netherlands Dutch voice and formatting

The `nl` strings SHALL use Netherlands Dutch (`nl-NL`): informal `je` as the default second-person form, switching to `u` only where the source string is explicitly formal; Dutch compound-label conventions for multi-word labels; and `nl-NL` dates, times, counts, and durations rendered exclusively through system formatters of the pilot-specified identity/type (no hardcoded date/time/number patterns). Flemish (`nl-BE`) variants SHALL NOT be used. Count-sensitive strings SHALL use a plural `stringsdict` covering the `nl` plural categories.

#### Scenario: Informal address by default

- **WHEN** a reviewer reads any `nl` string addressing the user
- **THEN** it uses `je` unless the English source is explicitly formal, in which case it uses `u`, and the choice is recorded per key in the adjudication report

#### Scenario: Formatted values follow nl-NL conventions

- **WHEN** the app renders a date, time, count, or duration under the `nl` locale
- **THEN** the output follows `nl-NL` conventions produced by the pilot-specified system formatter identity/type (e.g. 24-hour time, Dutch month/day names, comma decimals), and plural counts select the correct `stringsdict` variant

### Requirement: Guest and account starter names with no rename or reseed

The system SHALL ship fresh `nl` guest/account starter names for newly created guest and account content. Switching the app language to or from `nl` SHALL NOT rename existing categories, reseed starter content, or modify stored data in any way.

#### Scenario: Fresh account gets Dutch starter names

- **WHEN** a new guest session or account is created under the `nl` locale
- **THEN** its starter names are natural Netherlands Dutch, with no English source text mixed in and no Flemish-specific usage

#### Scenario: Language switch leaves content untouched

- **WHEN** the user switches language to or from `nl`
- **THEN** existing category names, entries, notes, and all stored data remain exactly as before — no renames, no reseeds, no migrations

### Requirement: Dutch adjudication packet and runtime QA

The `nl` locale SHALL ship with an independent adjudication packet and report from three different LLM families per #241 (translator → blind back-translator → reviewer), listing per-key confidence, the je/u choice, and a risk list. The German 1.3× review flag applies: a key exceeding 1.3× its EN source length is flagged for review but ratio alone SHALL NOT reject the locale; truncation in Recents, History pinned header, or the Insights footnote, or any unresolved blocker, SHALL fail acceptance. Runtime QA SHALL cover the full app and extension including guest and sync surfaces under the `nl` locale, across app locale/fallback behavior, iPad and compact-iPhone accessibility sizes, VoiceOver, and genuine Live Activity evidence. Issue acceptance follows the packet/report plus runtime QA record; translation quality is LLM-reviewed, not native-verified.

#### Scenario: Long Dutch string is flagged, not auto-rejected

- **WHEN** an `nl` key exceeds 1.3× EN length but renders untruncated with no unresolved blockers
- **THEN** the flag is recorded and reviewed, and the locale is NOT rejected on ratio alone

#### Scenario: Truncation or unresolved blockers fail acceptance

- **WHEN** an `nl` key truncates in a tight surface or any adjudication blocker is unresolved
- **THEN** the locale is rejected until the string is rewritten or the blocker is resolved, regardless of reviewer approval

#### Scenario: Adjudication is auditable

- **WHEN** the author opens the `nl` report
- **THEN** source, candidate, back-translation, reviewer verdict, and length measurements are all present for every flagged key

#### Scenario: Follow-up gate on landed pilot policy

- **WHEN** the German shared policy (#287) has not yet landed on `origin/main`
- **THEN** this change SHALL NOT perform shared wiring or ship; it rebases onto `origin/main` containing the landed policy (never onto the pilot feature branch), while locale-specific preparation may proceed in parallel once this proposal is approved
