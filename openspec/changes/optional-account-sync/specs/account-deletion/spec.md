## MODIFIED Requirements

### Requirement: Interrupted deletion and cleanup are recoverable
Before sending deletion the client SHALL durably retain account-scoped intent and status evidence. An ambiguous response SHALL retain recoverable state without claiming success or erasing data on assumption. Confirmed deletion SHALL durably schedule account-scoped cleanup that survives restart and credential removal. Local cleanup failure after server purge SHALL NOT restore the account or present it as signed in. The app SHALL offer cleanup retry from the unauthenticated flow without requiring re-authentication or blocking guest use. Conflicting sync work SHALL remain fenced until resolution. Cleanup SHALL NOT touch a guest dataset or its Live Activity.

#### Scenario: Response lost after commit
- **WHEN** the server commits deletion, its acknowledgment is lost, and the client obtains scoped deleted status
- **THEN** local cleanup completes without another login or deletion confirmation

#### Scenario: Restart during deletion
- **WHEN** the process terminates after sending deletion or during confirmed local cleanup
- **THEN** the next launch resumes the original UUID's resolution or cleanup without affecting any other account or guest dataset

#### Scenario: Local removal fails after purge
- **WHEN** server deletion is confirmed but removing the account's local file or session artifacts fails
- **THEN** the app returns to an unauthenticated state, keeps the minimal cleanup marker, offers retry, and does not block local-only use

#### Scenario: Offline before submission
- **WHEN** the user asks to permanently delete the account while offline
- **THEN** the app explains that a connection is required, substitutes no local-only deletion, and retains recoverable account data

### Requirement: Registration after deletion creates a fresh identity
After explicit account deletion the user SHALL be able to register again with the same email or Apple identity, receiving a new UUID and a fresh local file without resurrecting prior account content. If initiated from a guest dataset, Enable sync SHALL adopt only that current guest dataset. Apple signup SHALL NOT be accepted while old pending Apple revocation could invalidate the new authorization. Reauthorization after external Apple consent revocation without deletion SHALL return to the existing account under `apple-signin`.

#### Scenario: Same email after deletion
- **WHEN** email signup completes after deletion of the prior account
- **THEN** a new UUID is created and no old entries, notes, outbox, cursors, or timer drafts are restored

#### Scenario: Guest enables sync after deletion
- **WHEN** a guest enables sync and registers as a new account using a previously deleted account's identity
- **THEN** the current guest data is adopted as usual without repopulating the deleted account's data

#### Scenario: Same Apple identity after deletion
- **WHEN** old Apple revocation is complete and the user completes new Apple authorization
- **THEN** registration creates a fresh UUID rather than restoring the deleted account

#### Scenario: Old Apple revocation still pending
- **WHEN** Apple signup is attempted while a pending old revocation could revoke the new grant
- **THEN** the system completes that revocation first or returns a retryable outcome without accepting the new authorization
