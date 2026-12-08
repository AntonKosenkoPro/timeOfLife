# localization Specification

## Purpose
Lets Lifio speak the user's own language and culture at launch across the USA, China, Latin America, and Brazil while keeping every string verifiable without a native-speaker budget.
## Requirements
### Requirement: Five-locale string coverage

The system SHALL ship user-facing iOS strings in every registered locale, which SHALL include at least `en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`, and `de` (this pilot adds `de` to the required five). Every `L10n` key SHALL resolve to a non-empty, non-key-echo value in each registered locale's bundle. The shipped set is a cumulative allowlist with one registration per locale: locale additions extend the registration and a shipped locale SHALL never be removed. The `de` product profile is Germany region; its register choice (`du` or `Sie`) SHALL be declared once and applied consistently across the whole app and the `LifioLiveActivities` extension, including Welcome/guest mode, sign-in and sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, accessibility labels, and running and saved Live Activity copy.

#### Scenario: Parity check passes for all locales

- **WHEN** `LocalizationTests` runs against every registered bundle
- **THEN** every `L10n` case resolves in every bundle and the suite is green

#### Scenario: Missing key fails the build

- **WHEN** a locale lacks any `L10n` key or returns the raw key
- **THEN** CI reports failure and the change is not mergeable

#### Scenario: Shipped locale is never dropped

- **WHEN** a change removes a shipped locale from the allowlist, bundles, or tests
- **THEN** review/CI blocks the change until all shipped locales are restored

#### Scenario: Format arguments survive reordering per key

- **WHEN** a `de` value reorders a key's format arguments
- **THEN** the argument identity and type per position match the source (positional reordering allowed, identity/type changes rejected) and the order-independent check passes

#### Scenario: German plurals resolve per locale

- **WHEN** a count-bearing `de` string renders for zero, one, and multiple counts
- **THEN** the locale-specific plural rule (`Localizable.stringsdict`) selects the correct form and dates, 12/24-hour times, intervals, durations, and counts format per the Germany region

### Requirement: Culture-adapted content decks

The system SHALL culture-adapt entry-facing copy per market (starter-category names, persona entry texts, notes samples) to a typical city-man day in the USA, mainland China, Mexico City, and São Paulo respectively, preserving the shared timeline shape (durations, counts, edge cases) while rewriting surface strings. `en` and `ru` decks SHALL remain the reference; `zh-Hans`, `es-419`, `pt-BR` decks SHALL NOT reuse English entry texts verbatim. German product starter-category names ship in-app; screenshot persona decks (including any German persona fiction) are owned by #285 and are not a deliverable of this change.

#### Scenario: Chinese screenshots read native

- **WHEN** a reviewer opens the `zh-Hans` deck
- **THEN** entry texts, notes, and category names are Simplified Chinese realistic for Shanghai daily life, with no English entry texts mixed in

#### Scenario: LatAm variants are consistent

- **WHEN** a reviewer compares `es-419` and `pt-BR` decks
- **THEN** `es-419` uses Latin-American usage anchored on Mexico City and `pt-BR` uses Brazilian usage anchored on São Paulo (one variant per language, no `es-ES`/`pt-PT` mixing)

#### Scenario: Fresh datasets seed German names, existing datasets untouched

- **WHEN** a new guest or account dataset is created under the `de` product profile
- **THEN** it seeds the German starter-category names
- **WHEN** the app language changes on an already-seeded dataset
- **THEN** existing categories keep their names, no user text is rewritten, and timer, planner, and sync behavior are unaltered

#### Scenario: Product names vs screenshot decks stay distinct

- **WHEN** a reviewer compares the in-app `de` starter categories against the #285 screenshot persona deck
- **THEN** the in-app names are the shipped product strings and persona-deck fiction stays in #285 with no product-string drift in either direction

### Requirement: LLM three-family review with length gate

Each new locale SHALL ship with an adjudication report from three independent LLM families (translator → blind back-translator → reviewer), listing per-key confidence, formality choice (`tú/usted`, `你/您`, BR informality, `de` `du`/`Sie` register), and a risk list. The blind back-translation input SHALL be a separate packet carrying only the candidate plus neutral context, without the original source or prior rationale. The default reviewer SHALL be the independently calibrated `openai/gpt-6.2-sol#high` whenever it is independent of the other two roles; otherwise a calibrated replacement SHALL be recorded. The judge SHALL be calibrated on a small Arabic and Japanese sample with seeded blockers (wrong action, placeholder, plural, bidi ambiguity) and SHALL catch the planted blockers before the full pass. The report SHALL record per-key provenance (source, candidate, back-translation), risk, verdict (pass/revise/block), and re-review outcome for rewritten keys; fixtures SHALL be synthetic and the packet SHALL carry no other project content. The result SHALL be called LLM-reviewed, never native-verified. The 1.3× length flag (candidate longer than 1.3× its EN source) SHALL route a key to review, and release SHALL gate on semantic accuracy plus rendered fit at default and accessibility text sizes; any key rendering truncated in Recents, History pinned header, or the Insights footnote SHALL be must-fix with no LLM override. No unresolved blockers SHALL remain at merge.

#### Scenario: Long string is flagged for review

- **WHEN** a `de` key exceeds 1.3× EN length but renders fit in its tight surfaces
- **THEN** the key is flagged for review and passes once semantic accuracy and rendered fit are confirmed

#### Scenario: Long string is blocked

- **WHEN** a `de` key renders truncated in Recents, the History pinned header, or the Insights footnote, or carries an unresolved blocker
- **THEN** the locale is rejected until the string is rewritten, regardless of reviewer approval (length ratio alone never rejects: a >1.3× key with confirmed accuracy and fit passes per the flagged-for-review scenario)

#### Scenario: Adjudication is auditable

- **WHEN** the author opens the locale's report
- **THEN** source, candidate, back-translation, reviewer verdict, and length measurements are all present for every flagged key

#### Scenario: Uncalibrated judge cannot pass the locale

- **WHEN** the judge misses a seeded Arabic or Japanese blocker during calibration
- **THEN** the full pass does not start until the judge is replaced or recalibrated and the calibration is re-recorded

### Requirement: U4 five-locale rule for new strings

Every new user-facing string SHALL land in every registered locale's `Localizable.strings` file plus the `L10n` enum, with `LocalizationTests.allCases` coverage. The extension target (`LifioLiveActivities`) SHALL read the same registered bundles.

#### Scenario: New key in one locale only is rejected

- **WHEN** a PR adds a string while omitting any registered locale or the `L10n` case
- **THEN** review/CI blocks the PR until coverage is complete
