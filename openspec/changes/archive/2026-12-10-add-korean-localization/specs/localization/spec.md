## ADDED Requirements

### Requirement: Korean string coverage

The system SHALL ship user-facing iOS strings in the `ko` locale alongside the existing locales. Every `L10n` key SHALL resolve to a non-empty, non-key-echo value in the `ko` bundle, with no accidental English fallback for translated keys. The extension target (`LifioLiveActivities`) SHALL read the same `ko` bundle. Language selection happens through iOS Settings, and unsupported-language fallback behavior SHALL remain unchanged.

#### Scenario: Parity check passes for Korean

- **WHEN** `LocalizationTests` runs against the `ko` bundle
- **THEN** every `L10n` case resolves in the `ko` bundle and the suite is green

#### Scenario: Missing or echoed Korean key fails the build

- **WHEN** the `ko` locale lacks any `L10n` key or returns the raw key
- **THEN** CI reports failure and the change is not mergeable

### Requirement: Korean screen and state coverage

The system SHALL provide Korean copy for all app-owned screens and states: Welcome/guest mode, sign-in and sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, and accessibility labels, including running and saved Live Activity copy.

#### Scenario: Full walkthrough in Korean shows no fallback

- **WHEN** a reviewer walks every listed screen and state with the device language set to Korean (South Korea region)
- **THEN** no surface shows English fallback or raw keys, and accessibility labels read as Korean

### Requirement: Korean LLM review packet

Each Korean locale shipment SHALL include an adjudication report from three different LLM families (translator → blind back-translator → reviewer), produced with the candidate and neutral context in a separate session without the original source or prior rationale. The report SHALL list per-key verdicts (pass/revise/block) with reasons and proposed fixes for flagged keys, the re-review outcome for fixes, the exact model IDs/variants used, and length measurements. No unresolved blockers SHALL remain, and the result SHALL be called LLM-reviewed, never native-verified.

#### Scenario: Blocked Korean key is fixed and re-reviewed

- **WHEN** the reviewer flags a Korean key as blocked with a reason and proposed fix
- **THEN** the fix is applied and re-reviewed to pass before shipment, with both rounds recorded in the report

### Requirement: Korean automated format and plural coverage

Automated coverage SHALL verify `ko` bundle and key parity, icon accessibility names, format argument identity/type (valid positional reordering allowed; invalid placeholders rejected), and locale-specific plurals via `Localizable.stringsdict`. Dates, 12/24-hour times as appropriate for the South Korea region, intervals, durations, and counts SHALL render correctly in `ko`.

#### Scenario: Reordered Korean placeholder passes, mistyped placeholder fails

- **WHEN** a Korean string reorders placeholders positionally with identical argument identity/type
- **THEN** format validation passes, while a changed identity/type or dropped argument fails CI

#### Scenario: Korean plural and time rendering verified

- **WHEN** plural, date, time, interval, duration, and count surfaces render in `ko`
- **THEN** each uses the Korean plural rule and region-appropriate 12/24-hour display with no crashes or raw format tokens

### Requirement: Korean seeding invariance

New guest/account datasets seeded while the app language is Korean SHALL use localized `ko` starter categories. Changing the app language SHALL NOT rename or reseed existing categories, rewrite user text, or alter timer, planner, or sync behavior, and stored data SHALL remain unchanged.

#### Scenario: Language switch leaves existing data untouched

- **WHEN** a user with existing categories and entries switches the app language to or from Korean
- **THEN** existing category names, entry texts, timer state, and synced data are byte-identical to before the switch

### Requirement: Korean smoke matrix

The Korean locale SHALL be smoke-tested on a compact iPhone and an iPad at default and accessibility text sizes with no clipped action labels, overlapping controls, or blocked flows. VoiceOver labels SHALL be checked, and the build, devices, locales, and results SHALL be recorded in the PR.

#### Scenario: Accessibility-size smoke passes

- **WHEN** the Korean UI is exercised at the largest supported text size on both device classes
- **THEN** all action labels remain fully visible and every flow completes without overlap or blockage

### Requirement: Korean language-specific checks

Korean copy SHALL use one consistent politeness level across labels, instructional copy, and errors. Counters, spacing, and unit text SHALL be reviewed for correctness. Hangul keyboard composition, commit, and deletion SHALL work in Track, My Day, and History search with correct wrapping and region-appropriate 12/24-hour display.

#### Scenario: Hangul input round-trips in entry surfaces

- **WHEN** a user types, commits, and deletes Hangul jamo into syllable blocks in Track, My Day, and History search
- **THEN** composition commits correctly, deletion removes one jamo or block as the keyboard dictates, and text wraps without clipping

#### Scenario: Politeness and counters are consistent

- **WHEN** a reviewer compares labels, instructions, errors, counters, and unit text across the Korean UI
- **THEN** a single politeness level is used throughout and counters/spacing/units follow Korean conventions

### Requirement: Pilot dependency and rebase gate

This change SHALL NOT redefine the shared locale policy (supported-locale list, U4 wording, format identity/type rule, three-family model pinning, judge calibration, 1.3x length flag) — that contract is owned by the German pilot (#287). The 1.3x rule is a review flag only, not a release gate. Apply and release of the Korean locale SHALL occur only against fresh `origin/main` carrying the pilot's approved delta (never a pilot feature branch), rebased so all other locales are retained, with no competing modification of the shared baseline requirements.

#### Scenario: Korean change rebases onto the landed pilot contract

- **WHEN** the pilot delta lands on `origin/main` and this change rebases onto it
- **THEN** the `ko` requirements compose with the pilot's shared policy with no conflicts and no other locale dropped
