## Purpose

Keep localized App Store copy accurate for the selected release and preserve the exact owner-approved submission text in the repository.

## ADDED Requirements

### Requirement: Preserve existing listing copy while adding localizations

The submission package SHALL map each included app language to a verified App Store localization. For this rollout, it MUST preserve the Promotional Text and Description for English, Russian, Simplified Chinese, Spanish (Mexico), and Portuguese (Brazil) verbatim. It SHALL localize those approved English fields for German, Greek, French, Italian, Japanese, Korean, and Dutch without changing their meaning. Each new listing SHALL be checked for all other required App Store fields, including localized Keywords, before being called submission-ready.

#### Scenario: An existing localization is prepared for the update
- **WHEN** an existing listing's Promotional Text and Description are carried into the package
- **THEN** the texts match the verified existing App Store values exactly, including their line breaks, with no silent corrections or retranslation

#### Scenario: A new localization is missing a required field
- **WHEN** the approved copy is translated but a required field or the exact store-locale mapping is unverified
- **THEN** the localization is not marked submission-ready and the missing item is identified

### Requirement: Release notes describe the selected App Store build

Every included store localization SHALL have localized What's New copy for the same selected App Store version and build. The copy MUST describe only verified user-visible changes relative to the live release, and new-language claims MUST reflect the selected binary. Copy SHALL satisfy App Store Connect's field formats and limits.

#### Scenario: A planned change misses the release cut
- **WHEN** a claim refers to a feature not in the selected build or a language not in its binary
- **THEN** that claim is omitted across affected locales before approval

### Requirement: Store exact owner-approved listing text

The repository SHALL retain the exact approved public copy in versioned UTF-8 text files, identified by App Store version, store locale, and field. A release manifest SHALL identify the selected build and source commit, locale mapping, and owner approval reference for the exact text. Unapproved drafts MUST NOT be presented as approved; text approval MUST NOT be represented as screenshot approval, upload, or publication.

#### Scenario: An operator retrieves copy for submission
- **WHEN** the operator selects an approved release, locale, and field
- **THEN** the file can be copied into App Store Connect verbatim, and its approval reference identifies the exact revision
