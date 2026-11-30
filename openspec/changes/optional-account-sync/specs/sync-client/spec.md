## MODIFIED Requirements

### Requirement: Sync is optional and gated on sign-in
The system SHALL require a valid authenticated session and the matching bound account for normal sync. A guest SHALL NOT send tracker requests, drain an outbox, or run pulls. During explicit Enable sync, authenticated destination preparation SHALL use only that account; normal pushes SHALL wait until adoption commits. Sign-out SHALL deactivate sync and preserve the account's dormant outbox.

#### Scenario: Unsigned user
- **WHEN** a guest tracks time, manages categories, or uses My Day online or offline
- **THEN** their data stays on-device and no sync operation runs

#### Scenario: Sign-in activates sync
- **WHEN** direct sign-in binds an account or guest enrollment finishes its durable handoff
- **THEN** normal sync activates only for that account and responds to existing triggers

#### Scenario: Sign-out deactivates sync
- **WHEN** the user signs out
- **THEN** sync stops; pending work stays with the dormant account and resumes only under that account

### Requirement: First-sync is pull-first
The first account sync SHALL pull and merge the relay's current state under existing conflict rules before draining the outbox. Guest enrollment SHALL obtain the destination catalog and applicable account changes before adoption, with no upload of guest records before adoption commits. Re-login SHALL retain existing cursors rather than reset them for enrollment; the category snapshot SHALL still be current. This preflight SHALL NOT block ongoing guest tracking or make direct account launch depend on network sync.

#### Scenario: First-sync with empty relay
- **WHEN** a freshly authenticated account has no relay data
- **THEN** the empty pull permits the account outbox to drain after binding and any required adoption

#### Scenario: First-sync with existing relay data
- **WHEN** a guest enables sync for an existing account, including one never opened on this device
- **THEN** account categories are known before collision resolution and account records converge before guest records are uploaded, without resetting existing progress

## ADDED Requirements

### Requirement: Running timer state is never relayed
The iOS sync client SHALL send only completed time-entry mutations; it SHALL NOT send a draft, unfinished entry, timer status, elapsed state or running-draft task link, including when sync is enabled mid-run. An independently syncable My Day task can be open and SHALL carry no running state. A draft becomes eligible for entry creation only through the normal committed Stop operation.

#### Scenario: No time-entry upload while timing
- **WHEN** a guest or signed-in user starts, edits, transfers, or restores a running timer
- **THEN** no relay operation publishes the draft or an open-ended entry, regardless of connectivity

#### Scenario: Completed entry uploads
- **WHEN** a user stops a run and the finished entry is committed in or adopted into an account
- **THEN** normal sync can send the single completed record with both start and end times
