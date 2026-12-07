## ADDED Requirements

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
