## MODIFIED Requirements

### Requirement: Revoked or exhausted session locks, never wipes
Confirmed revocation or exhaustion without independent deletion evidence SHALL lock the affected account and preserve all account files. The app SHALL offer re-authentication or Continue without an account at Welcome. Re-login SHALL resume the existing account file when an authentication slot is free. Interrupted refresh delivery, retryable service failures and temporary credential-storage failures SHALL NOT be treated as confirmed session loss. A generic 401, unknown refresh credential, expired session, or Apple consent revocation SHALL NOT authorize erasure. Only account-scoped deletion acknowledgment or valid scoped deletion-status confirmation SHALL authorize the separate cleanup defined by `account-deletion`; inconclusive checks SHALL preserve files.

#### Scenario: Locked to auth gate with files intact
- **WHEN** the app detects that an active session was revoked without account-deletion confirmation
- **THEN** its account remains inaccessible until re-authentication, with its data intact, and the guest path exposes none of that account's data

#### Scenario: Lost response does not force sign-in
- **WHEN** refresh rotation commits but its response is lost or truncated, normal networking returns, and the user retries sync
- **THEN** the session recovers without visiting Welcome and entries, draft, outbox, cursors and active account binding stay intact

#### Scenario: Confirmed account-deletion exception
- **WHEN** a locked device independently confirms deletion of its original account using valid account-scoped evidence
- **THEN** it schedules cleanup only for that UUID rather than treating authentication rejection itself as erasure permission
