## ADDED Requirements

### Requirement: Greek locale resource coverage

The system SHALL ship Modern Greek (`el`, Greece region) resources for every existing `L10n` key in `el.lproj/Localizable.strings` plus `Localizable.stringsdict`, wired through XcodeGen into the app and the `LifioLiveActivities` extension. Selecting Greek via iOS settings SHALL render the full app-owned UI (Welcome/guest mode, sign-in and sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, accessibility labels, running and saved Live Activity copy) in Greek with no raw-key echo and no accidental English fallback. Unsupported-language fallback SHALL remain unchanged, and all previously shipped locales (`en`, `ru`, `zh-Hans`, `es-419`, `pt-BR`) SHALL stay intact. Shared supported-locale/U4 policy wording is owned by the German pilot (#287); this delta adds `el` coverage only and rebases onto the approved pilot delta without competing edits.

#### Scenario: Greek selection renders Greek UI

- **WHEN** the device language is set to Greek (Greece region) and the app launches
- **THEN** every app-owned screen and the Live Activity copy resolve from the `el` bundle with no raw keys and no English fallback strings

#### Scenario: Other locales retained after rebase

- **WHEN** this change rebases onto the pilot-updated `main`
- **THEN** `en`, `ru`, `zh-Hans`, `es-419`, `pt-BR` resources still resolve fully and no locale is dropped from XcodeGen lists

### Requirement: Greek locale-correct formatting

The system SHALL format app-owned dates, 12/24-hour times, intervals, durations, and counts for `el` through system locale-aware formatters (no custom format strings), with `Localizable.stringsdict` plural handling limited to CLDR Greek categories `one`/`other`. Greek copy SHALL use monotonic accents and Greek punctuation correctly (tonos, dialytika, `;` as erotimatiko, `·` ano teleia) with consistent action-verb choices and singular/plural result/duration copy. Format argument identity and type rules (positional reordering allowed, type changes rejected) follow the pilot-owned shared contract.

#### Scenario: Greek plurals use one and other only

- **WHEN** a count-driven string renders in `el` for singular versus plural values
- **THEN** the correct `one`/`other` variant is selected per CLDR Greek with no missing-category fallback

#### Scenario: Greek formatted values stay locale-correct

- **WHEN** dates, times, intervals, durations, or counts render in `el`
- **THEN** they use system formatter output for the Greek locale with unchanged format arguments and types

### Requirement: Greek accented-text entry and preserved data behavior

Typing, saving, reopening, and searching Greek text with accents SHALL work within the existing search and storage semantics, with correct wrapping and font rendering including at accessibility Dynamic Type sizes. New guest/account datasets SHALL seed localized starter categories in Greek; changing the app language SHALL NOT rename or reseed existing categories, rewrite user text, or alter timer, planner, or sync behavior.

#### Scenario: Accented Greek round-trips and searches

- **WHEN** the user types, saves, reopens, and searches Greek text containing accents
- **THEN** the text persists verbatim and search matches per existing semantics with correct wrapping and rendering

#### Scenario: Language switch preserves user data

- **WHEN** the app language is changed to or from Greek on a dataset with existing categories, entries, timer, planner, or sync state
- **THEN** no category is renamed or reseeded, no user text is rewritten, and timer/planner/sync behavior is unchanged

### Requirement: Greek review packet and runtime QA

The change SHALL deliver the #241 review packet (stable keys, source/candidate text, screen and purpose, glossary/register, placeholder notes and fixture values, screenshots for ambiguous/tight surfaces) plus a separate blind back-translation input, using three independent LLM families (translation, blind back-translation without source, independent judgment with the #241 calibration), per-key verdicts with reasons and fixes, and re-review of fixes with zero unresolved blockers; the result SHALL be called LLM-reviewed, not native-verified. Runtime QA SHALL smoke-test a compact iPhone and iPad at default and accessibility text sizes (no clipped action labels, overlapping controls, or blocked flows), VoiceOver labels, guest/sync enrollment, and running/saved Live Activity copy, recording build, devices, locales, and results in the PR. Screenshots/listings (#285) and OTP email localization are separate scope and are NOT implied.

#### Scenario: Review packet is complete and LLM-reviewed

- **WHEN** a reviewer opens the Greek packet and report
- **THEN** per-key source, candidate, blind back-translation, judge verdict, reason/fix, and re-review outcome are present, the three model family IDs are pinned, no blocker is unresolved, and the outcome is labeled LLM-reviewed rather than native-verified

#### Scenario: Runtime QA passes on phone and tablet

- **WHEN** the Greek UI runs on a compact iPhone and iPad at default and accessibility sizes with VoiceOver spot-checks
- **THEN** no clipped action labels, overlapping controls, or blocked flows occur and the recorded results are attached to the PR
