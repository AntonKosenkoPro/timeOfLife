## ADDED Requirements

### Requirement: OTP requests use the app's display language

Lifio on iOS SHALL explicitly send one language tag identifying its active app localization as `Accept-Language` on `POST /api/v1/auth/otp/request`, using `en` if the app cannot resolve a localization. The same behavior SHALL apply to initial requests and resends, including through Enable Sync. The request body and authentication requirements SHALL remain unchanged; Lifio SHALL NOT explicitly add this OTP-email language hint to other endpoints.

#### Scenario: App language differs from device language

- **WHEN** Lifio is set to Brazilian Portuguese on a device whose system language is English and the user requests or resends an OTP
- **THEN** the OTP request contains `Accept-Language: pt-BR` and the same email-only JSON body

### Requirement: OTP emails use a supported language or English

The backend SHALL provide complete OTP email copy for every shipped Lifio app localization, including the subject and both the plain-text and HTML bodies. It SHALL case-insensitively match exact catalog tags from the optional `Accept-Language` header, taking the highest positive quality weight (default `1`, ties in header order). Wildcard and unsupported tags SHALL NOT select a translation. If the header is missing, malformed, or has no eligible match, the backend SHALL send the complete English message. The selected language SHALL NOT be persisted or change email validation, account enumeration protection, rate limits, OTP issuance or verification, or the App Review exception.

#### Scenario: Highest-ranked supported language is used

- **WHEN** an otherwise eligible OTP request carries `zh-Hant, pt-br;q=0.9, es-419;q=0.7, zh-Hans;q=0`
- **THEN** the normal request is accepted with `202` and the email subject and both bodies are in Brazilian Portuguese

#### Scenario: No match does not block delivery

- **WHEN** an otherwise eligible OTP request has no language header, a malformed header, or only unsupported or wildcard ranges
- **THEN** the normal request is accepted with `202` and the email subject and both bodies are in English

#### Scenario: Review requests still suppress ordinary mail

- **WHEN** the enabled App Review address requests an OTP with any language hint
- **THEN** it receives the same generic `202` and no ordinary OTP email is sent

### Requirement: Localized messages preserve the verification code

The system SHALL deliver the unchanged six ASCII digits in both body formats, with the code alone on its own plain-text line and visually distinct in HTML. Delivery SHALL preserve non-ASCII characters in the localized subject and both bodies.

#### Scenario: Localized email remains readable and the code is copyable

- **WHEN** a localized email is rendered for a generated code beginning with zero
- **THEN** the subject and both bodies preserve the translated characters, and the code retains its leading zero and all six digits, without added spaces or localized digits
