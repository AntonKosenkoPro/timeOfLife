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

### Requirement: Japanese resource coverage

The system SHALL ship a `ja` locale in which every `L10n` key and every `catalogIcon.*` accessibility name resolves to a non-empty, non-key-echo value. The `ja` stringsdict SHALL cover `history.search.summary` per CLDR Japanese cardinal rules (`other` only — no `one`/`few`/`many` forms, no English singular/plural wording imposed). Format arguments SHALL keep en's identity and type; positional reordering (`%1$@`-style) is allowed.

#### Scenario: Parity suite passes with ja included

- **WHEN** `LocalizationTests` runs against all shipped bundles including `ja`
- **THEN** every `L10n` case and every catalog-icon name resolves in `ja`, and the suite is green

#### Scenario: Specifier drift in ja is blocked

- **WHEN** a `ja` value drops, duplicates, or retypes a format specifier relative to `en` (beyond valid positional reordering)
- **THEN** CI fails and the change is not mergeable

#### Scenario: Japanese plurals use other only

- **WHEN** the search-summary plural renders under the `ja` locale for 1 and for N matches
- **THEN** both use the CLDR-correct Japanese `other` form with native counter phrasing

### Requirement: Consistent register, counters, and date syntax

Labels, instructions, and errors in `ja` SHALL use one consistent register (です・ます調 unless the adjudication report records and justifies an alternative). Counters and unit phrasing SHALL follow Japanese counter usage without imposing English singular/plural wording. Dates SHALL render in Japanese ordering (年月日) and times in the 12/24-hour form appropriate to the Japan region, produced by device-locale formatters — no custom ordering code.

#### Scenario: Register is consistent

- **WHEN** a reviewer reads `ja` labels, instructions, and error copy across Track, editors, and Profile
- **THEN** the register is uniform and the adjudication report records the choice

#### Scenario: Dates read native in Japan region

- **WHEN** the device region is Japan and the language is Japanese
- **THEN** History day labels, entry timeframes, and relative-then-absolute dates follow Japanese ordering and conventions

### Requirement: Kana-to-kanji IME composition and Japanese line breaks

Kana-to-kanji IME composition and commit SHALL work in the Track name field, the My Day composer, and History search without losing or prematurely filtering uncommitted text. Japanese line breaks (kinsoku) SHALL hold in narrow labels — Recents chips, History pinned headers, the Insights footnote — at default and accessibility text sizes, with no clipped action labels, overlapping controls, or blocked flows.

#### Scenario: IME commit works in capture fields

- **WHEN** the user composes kana-to-kanji input in Track, My Day, or History search and commits the conversion
- **THEN** the committed text lands intact and search filters on the committed text

#### Scenario: Narrow Japanese labels do not clip

- **WHEN** `ja` renders on a compact iPhone and iPad at default and accessibility text sizes
- **THEN** no action label is clipped, no controls overlap, and VoiceOver labels resolve in Japanese

### Requirement: Whole-app ja coverage including guest, sync, and extension

The system SHALL render `ja` — with no English or raw-key fallback — across Welcome/guest mode, sign-in and sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty and error states, and accessibility labels. Running and saved Live Activity copy SHALL read from the same `ja` bundles in the `LifioLiveActivities` appex. Selecting an unsupported language SHALL still fall back cleanly with no raw keys.

#### Scenario: Guest and sync enrollment read Japanese

- **WHEN** a Japanese-language user opens Welcome, continues without an account, and later opens Enable sync
- **THEN** every string on those surfaces is Japanese, and no shipped locale regresses

#### Scenario: Live Activity copy is Japanese

- **WHEN** a timer runs or is saved while the device language is Japanese
- **THEN** the Live Activity Lock Screen and Dynamic Island copy is Japanese

#### Scenario: Unsupported-language fallback stays clean

- **WHEN** the device language is not among the shipped locales
- **THEN** the app falls back per iOS rules with no raw keys and no accidental mixture in `ja` surfaces

### Requirement: Localized seeding without touching existing data

Guest and account datasets created while the device language is Japanese SHALL seed the eight starter categories with the Japanese names. Changing the app language SHALL NOT rename or reseed existing categories, rewrite user text, or alter timer, planner, or sync behavior. No data or schema changes ship in this change.

#### Scenario: New Japanese dataset seeds Japanese starters

- **WHEN** a new guest or account dataset is created under a Japanese device language
- **THEN** its starter categories carry the Japanese names

#### Scenario: Language switch leaves user data alone

- **WHEN** the user switches the app language after data exists
- **THEN** existing categories keep their names, user text is byte-identical, and timer/planner/sync behavior is unchanged

### Requirement: LLM review packet with calibrated judge

The `ja` locale SHALL ship with a review packet and blind back-translation input per the #241 shared gates: three distinct LLM families (translation, blind back-translation without source, independent judgment — first-choice judge `openai/gpt-6.2-sol#high` when independent of the other two roles), calibrated on a small Japanese sample with planted blockers before the full pass, with per-key verdicts (pass/revise/block), reasons and proposed fixes for flagged keys, and re-review of fixes. The result SHALL be called LLM-reviewed, never native-verified. Backend OTP-email copy and App Store screenshots/listings are separate scope (#285) and SHALL NOT be implied by this requirement.

#### Scenario: Review packet is auditable

- **WHEN** the author opens the `ja` packet
- **THEN** stable keys, source/candidate text, screen and purpose, glossary/register, placeholder notes with fixture values, per-key verdicts, model IDs/variants, judge calibration evidence, and the re-review outcome are all present

#### Scenario: Unresolved blocker stops the locale

- **WHEN** any key carries an unresolved block verdict
- **THEN** the `ja` locale is not mergeable, and no claim of native verification is made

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

