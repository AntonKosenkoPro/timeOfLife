## ADDED Requirements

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
