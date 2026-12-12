# email-otp-auth Specification

## Purpose
Pins the canonical email-identifier rule for the passwordless email-OTP path: the exact server-side acceptance shape, its client-side mirror for instant feedback, and the lockout-free precondition for keeping the rule strict.
## Requirements
### Requirement: Canonical server email rule

The server SHALL accept an OTP-request email only when it satisfies all of: total length ≤ 254 characters; a parseable RFC 5322 address structure whose parsed address equals the input byte-for-byte; and an ASCII mailbox with a dotted domain carrying a 2+ letter top-level domain. In particular the server SHALL reject a local part with a leading dot, a trailing dot, or consecutive dots (e.g. `.a@example.com`, `a.@example.com`, `a..b@example.com`) with 400, while representative valid senders (including `+`-tagged and dotted local parts such as `user+tag@example.com` and `first.last@example.com`) continue to be accepted. The OTP path SHALL remain enumeration-closed: a well-formed request always returns 202 regardless of whether an account exists. The explicitly enabled review address defined by `demo-account-access` SHALL retain that same validation and 202 response while suppressing ordinary OTP issuance, delivery, and account creation. Outside that narrowly scoped exception, normal OTP generation, expiry, single-use consumption, delivery, and attempt handling SHALL remain unchanged.

#### Scenario: Dot-edge inputs rejected

- **WHEN** an OTP request carries `.a@example.com`, `a..b@example.com`, or `a.@example.com`
- **THEN** the server responds 400 and no OTP is issued or sent

#### Scenario: Valid senders unchanged

- **WHEN** an OTP request carries a representative valid sender such as `user@example.com`, `user+tag@example.com`, or `first.last@example.com` outside the enabled review exception
- **THEN** the request is accepted (202) and the OTP flow proceeds as before

#### Scenario: Overlong input rejected

- **WHEN** an OTP request carries an otherwise well-formed address longer than 254 characters
- **THEN** the server responds 400

#### Scenario: Review address uses the same public response

- **WHEN** a well-formed request carries the configured review address while review access is enabled, including when its expected account is missing or mismatched
- **THEN** the server returns the ordinary 202 response without sending an OTP, creating an identity, or revealing review-account state

### Requirement: Client mirrors the dot rules for instant feedback

The iOS email validator SHALL reject the same three dot-edge shapes — leading, trailing, and consecutive dots in the local part — so the user gets instant inline feedback instead of a post-submit server rejection. The server remains authoritative: any shape the client accepts but the server rejects SHALL still surface as the existing unified invalid-email message, whose text is unchanged.

#### Scenario: Dot-edge caught before submit

- **WHEN** the user types `.a@example.com`, `a.@example.com`, or `a..b@example.com` in the email field
- **THEN** the client marks the email invalid inline (unified message) without a network request

#### Scenario: Client and server agree on valid senders

- **WHEN** the user types a representative valid sender such as `user+tag@example.com`
- **THEN** the client accepts it and the server accepts it on submit

### Requirement: No pre-existing dot-edge accounts locked out

Keeping this strict rule SHALL be conditional on proof that no existing account holds a dot-edge address: a lookup over the users table for local parts with a leading dot, trailing dot, or consecutive dots SHALL return zero rows (recorded at implementation time; pre-release, so an empty table trivially satisfies this).

#### Scenario: Lockout check passes

- **WHEN** the users table is scanned for dot-edge local parts during implementation
- **THEN** zero matching addresses are found and the strict rule ships as specified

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

