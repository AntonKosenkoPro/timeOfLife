## ADDED Requirements

### Requirement: Arabic locale coverage in app and extension

The system SHALL ship user-facing iOS strings in Arabic (`ar`, Modern Standard Arabic) in addition to the existing locales, in both the app target and the `LifioLiveActivities` extension target. Every `L10n` key SHALL resolve to a non-empty, non-key-echo Arabic value; unsupported-language fallback behavior SHALL remain unchanged and no surface SHALL show accidental English or raw-key fallback when the device language is Arabic. Verification SHALL cover Saudi Arabia and Egypt regional settings and app-language Arabic on an English-system device.

#### Scenario: Arabic parity check passes

- **WHEN** `LocalizationTests` runs with the `ar` bundle present
- **THEN** every `L10n` case resolves in `ar` and the suite is green

#### Scenario: Arabic selected through iOS settings

- **WHEN** the user selects Arabic as the device or per-app language
- **THEN** all app-owned screens (Welcome/guest mode, sign-in and sync enrollment, Track, My Day, History/search, Insights, Categories, Profile, editors, empty/error states, accessibility labels) and running/saved Live Activity copy render in Arabic with no raw keys

### Requirement: Right-to-left layout behavior

The system SHALL mirror directionally-sensitive layout under an RTL language while keeping directionally-fixed content intact: navigation/back, tab and toolbar order, disclosure chevrons, swipe edges, planner drag/reorder, Recents/category chips, and Insights bar direction SHALL follow layout direction using semantic leading/trailing (no double-mirroring). Brand marks, clock glyphs, and logical item order SHALL NOT mirror. The Xcode RTL pseudolanguage SHALL pass before real-Arabic verification.

#### Scenario: Pseudolanguage pass precedes Arabic

- **WHEN** the app runs under the Xcode RTL pseudolanguage
- **THEN** navigation, tabs, toolbars, chevrons, swipe edges, planner reorder, chips, and Insights bars mirror with no clipped labels, overlapping controls, or blocked flows

#### Scenario: Fixed content does not mirror

- **WHEN** the app runs in Arabic
- **THEN** brand marks, clock/timer glyphs, and logical item order render identically to LTR while directional chrome mirrors

### Requirement: Bidirectional mixed content without stored controls

Mixed Arabic/Latin names, notes, punctuation, email addresses, elapsed timers, and history query examples (e.g. `duration:>30m`) SHALL render in a readable order following system bidi rules. History query operators and numeric syntax SHALL remain unchanged for v1. The system SHALL NOT write bidi control characters or localized formatting into stored user data.

#### Scenario: Mixed entry text stays readable

- **WHEN** an entry mixes Arabic text with a Latin name, email address, or elapsed timer
- **THEN** each run renders in its natural direction with punctuation attached to the correct run

#### Scenario: Stored data carries no bidi controls

- **WHEN** Arabic or mixed-direction text is saved to entries, categories, notes, or planner tasks
- **THEN** the stored string contains no explicit bidi control characters and identical input under an LTR language produces byte-identical storage

### Requirement: OTP Arabic-Indic digit normalization at the iOS boundary

The system SHALL accept Arabic-Indic decimal digits (U+0660–U+0669 and U+06F0–U+06F9) in the OTP field and normalize them to ASCII `0`–`9` at the iOS boundary before validation and submission, so the wire payload is always exactly six ASCII digits. Manual entry, paste, and autofill SHALL all normalize; an invalid code after normalization SHALL show the standard OTP error. The OTP wire contract and backend validation SHALL NOT change.

#### Scenario: Arabic-Indic entry submits as ASCII

- **WHEN** the user enters six Arabic-Indic digits manually, by paste, or by autofill
- **THEN** validation and the verify request use the six ASCII equivalents

#### Scenario: Invalid code still rejected

- **WHEN** the normalized code is not six ASCII digits or the server rejects it
- **THEN** the standard OTP error appears and no non-ASCII payload is ever sent

### Requirement: Arabic plurals, numerals, calendar, and time

The Arabic History match-count `stringsdict` SHALL provide all six CLDR categories (`zero`, `one`, `two`, `few`, `many`, `other`), verified at 0/1/2/3/11/100 under both numeral styles. Other Arabic cardinal messages SHALL provide the CLDR-applicable categories as each key requires. Format-argument identity and type SHALL be preserved per key with valid positional reordering allowed. Displayed digits, calendar (including non-Gregorian), and 12/24-hour time SHALL follow system preferences; VoiceOver SHALL read counts and timers in the correct order.

#### Scenario: Match-count plurals resolve

- **WHEN** the History match count renders for 0, 1, 2, 3, 11, and 100 in Arabic under either numeral style
- **THEN** each uses its correct CLDR category (`zero`/`one`/`two`/`few`/`many`/`other` respectively) with no fallback to `other` where a specific form exists

#### Scenario: Formats survive reordering

- **WHEN** an Arabic string reorders placeholders relative to English
- **THEN** argument identity and type are preserved and automated coverage passes

### Requirement: Shared three-family review gates for Arabic

Arabic SHALL pass the #241 shared review gates: translation, blind back-translation (separate session, candidate plus neutral context only, no source or prior rationale), and independent judgment by three distinct LLM families with pinned model IDs/variants; the judge SHALL first catch planted blockers (wrong action, placeholder, plural, bidi ambiguity) on a seeded Arabic calibration sample. The packet SHALL record stable keys, source/candidate text, screen and purpose, glossary/register, placeholder notes and fixture values, screenshots for ambiguous/tight surfaces (synthetic data only), per-key verdicts (pass/revise/block) with reasons and fixes, and the re-review outcome. The 1.3× rule SHALL flag values over 1.3× English for review only, never as a hard length gate; release is gated on semantic accuracy plus actual fit at supported text sizes, per the landed shared German policy this change follows. The result SHALL be called LLM-reviewed, never native-verified, with no unresolved blockers.

#### Scenario: Calibration catches planted blockers

- **WHEN** the judge reviews the seeded calibration sample
- **THEN** every planted blocker (wrong action, placeholder, plural, bidi ambiguity) is caught before the full pass begins

#### Scenario: Packet is auditable

- **WHEN** the author opens the Arabic review packet
- **THEN** model IDs, per-key verdicts with reasons and fixes, and the re-review outcome are all present with no unresolved blockers

### Requirement: Language change never rewrites user data

New guest/account datasets SHALL seed localized starter categories including Arabic. Changing the app language SHALL NOT rename or reseed existing categories, rewrite user text, or alter timer, planner, or sync behavior. History grammar and entry semantics SHALL remain unchanged.

#### Scenario: Existing categories survive language switch

- **WHEN** the user switches the app language to or from Arabic with existing data
- **THEN** category names, entry text, notes, timer state, planner state, and sync state are byte-identical before and after

#### Scenario: Fresh dataset seeds Arabic starters

- **WHEN** a new guest or account dataset is created under Arabic
- **THEN** starter categories appear with Arabic names while the shared timeline shape (durations, counts, edge cases) is preserved
