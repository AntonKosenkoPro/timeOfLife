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

### Requirement: French locale resource shipment

The system SHALL ship France-French (`fr`) user-facing iOS strings in the app bundle and the `LifioLiveActivities` extension bundle, wired through `project.yml` resources (via `xcodegen generate`). Selecting French in iOS settings SHALL render `fr` copy; an unsupported language selection SHALL fall back per system behavior, and the `fr` locale SHALL contain no raw-key echo or accidental English fallback.

#### Scenario: French selected in iOS settings

- **WHEN** the device language is set to French (`fr`, France region)
- **THEN** all app-owned surfaces and Live Activity copy render from the `fr` bundle

#### Scenario: No key echo or English leak in French

- **WHEN** `LocalizationTests` resolves every `L10n` key against the `fr` bundle
- **THEN** every key returns a non-empty French value that is neither the raw key nor the English source

### Requirement: French copy coverage across app-owned surfaces

The system SHALL provide French copy for all app-owned screens and states on current main: Welcome/guest mode, email-OTP sign-in, Enable-sync enrollment, Track, My Day planner, History including search, Insights, Categories, Profile, editors, empty and error states, and accessibility labels, including running and saved Live Activity copy. Existing shipped locales SHALL remain intact.

#### Scenario: Full walkthrough in French

- **WHEN** a France-region user walks Welcome, guest mode, sign-in, sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, and editors including empty and error states
- **THEN** no surface shows English copy, raw keys, or missing accessibility labels

#### Scenario: Live Activity copy in French

- **WHEN** a timer runs and is later saved while the device language is French
- **THEN** both the running and the saved Live Activity copy render in French

### Requirement: France-French language and formatting conventions

The system SHALL use France French (`fr-FR` conventions; `fr-CA` is out of scope) with one consistent form of address, correct French punctuation including non-breaking spaces before double punctuation and correct apostrophes that wrap cleanly on narrow screens, and a single shared translation for product terms across auth and tracking surfaces. Relative dates, durations, intervals, times (12/24-hour as appropriate for the locale), and pluralized counts SHALL follow France-French wording backed by system formatters and the `fr` `Localizable.stringsdict`.

#### Scenario: Punctuation renders correctly on narrow screens

- **WHEN** French copy containing double punctuation (`:`, `;`, `!`, `?`, `« »`) and apostrophes renders on a compact iPhone width
- **THEN** non-breaking spaces hold, apostrophes use the French form, and no orphaned punctuation or broken wrapping appears

#### Scenario: Relative dates and durations read as France French

- **WHEN** day labels, totals, intervals, durations, and counts render in French
- **THEN** wording matches France-French conventions (relative-then-absolute day labels, natural-language durations, pluralized counts via `stringsdict`) with no English unit or placeholder residue

### Requirement: French LLM three-family review record

Each French string set SHALL ship with the #241 review packet: translation by one LLM family, blind back-translation by a second family in a separate session (candidate plus neutral context only, never the source or prior rationale), and adjudication by a third independent family as judge, with exact model IDs/variants pinned and recorded. The packet SHALL hand over stable keys, source/candidate text, screen and purpose, glossary/register notes, placeholder notes with fixture values, and screenshots for ambiguous or tight surfaces (synthetic data only), plus per-key verdicts (pass/revise/block) with reasons, proposed fixes for flagged keys, and the re-review outcome. No unresolved blockers SHALL remain; the result SHALL be reported as LLM-reviewed, never as native-verified. Judge calibration follows the shared #241 procedure owned alongside the common contract.

#### Scenario: Flagged key is fixed and re-reviewed

- **WHEN** the judge flags a French key with a revise or block verdict
- **THEN** the fix is recorded with its reason and passes re-review before the locale ships

#### Scenario: Review claims stay within LLM-reviewed

- **WHEN** the French review packet is complete
- **THEN** it records per-key verdicts and re-review outcomes with no unresolved blockers and claims LLM-reviewed status only

### Requirement: French automated coverage

Automated tests SHALL cover the `fr` bundle for key parity, icon accessibility names, format-argument identity and type, and locale-specific plurals. Format-argument positional reordering in French SHALL be accepted exactly as permitted by the shared placeholder rule (owned by the parallel common-contract change); invalid identity or type mismatches SHALL fail. Dates, 12/24-hour times, intervals, durations, and counts SHALL be verified for the France region.

#### Scenario: French parity and format checks pass

- **WHEN** the localization test suite runs including the `fr` bundle
- **THEN** every `L10n` key resolves, accessibility names resolve, format arguments match by identity and type under the shared placeholder rule, and plural rules hold

#### Scenario: Broken French format fails fast

- **WHEN** a French string breaks argument identity/type or plural handling
- **THEN** CI or the test suite reports failure before release

### Requirement: French starter-category seeding without disturbing existing data

New guest and account datasets created while the app language is French SHALL seed starter categories with French names. Changing the app language SHALL NOT rename or reseed existing categories, rewrite user text, or alter timer, planner, or sync behavior.

#### Scenario: New French dataset seeds French categories

- **WHEN** a new guest or account dataset is created with the app language set to French
- **THEN** starter categories carry their French names

#### Scenario: Language switch preserves user data and behavior

- **WHEN** the user switches the app language to or from French
- **THEN** existing categories keep their names, user text is untouched, and timer, planner, and sync behavior are unchanged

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

