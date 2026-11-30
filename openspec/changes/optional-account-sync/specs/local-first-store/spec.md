## MODIFIED Requirements

### Requirement: Device is the source of truth
The system SHALL use the active App Group SQLite dataset as the local source of truth for entries, category assignments, categories, My Day tasks, and the running draft. All tracker features SHALL work against the bound guest or account dataset without connectivity. Welcome alone SHALL NOT open another account's data.

#### Scenario: App launches with no account
- **WHEN** the user chooses Continue without an account
- **THEN** the tracker opens against its own guest dataset without touching any dormant account

#### Scenario: Sync is unavailable
- **WHEN** a guest or signed-in user tracks, logs or edits time, manages categories, or plans a task without internet
- **THEN** the operation uses their active dataset and survives relaunch

### Requirement: Transactional outbox
The system SHALL atomically write a syncable account mutation and its pending outbox operation, subject to the durable deletion and undo rules. Guest storage SHALL NOT queue relay work, and running draft state SHALL NOT enter any outbox. Guest adoption SHALL write the imported state, destination outbox work and durable import receipt in the same account transaction.

#### Scenario: Create writes state and outbox atomically
- **WHEN** a syncable mutation or adoption commits in the account dataset
- **THEN** its local changes and corresponding outbox work persist together across relaunch, or neither persists on failure

#### Scenario: Delete is first-class in the outbox
- **WHEN** an account deletion of a tracker record commits locally into the outbox under the undo rules
- **THEN** the DELETE operation survives even though the record is gone

#### Scenario: Outbox survives relaunch
- **WHEN** the process terminates with pending account outbox rows
- **THEN** the rows persist and only the same account's next eligible sync can drain them

#### Scenario: Guest actions never become relay operations
- **WHEN** a guest creates, edits, deletes, or undoes local records before adoption
- **THEN** the guest dataset has no relay work and adoption stages only live records from the resulting state

### Requirement: Starter seeding is per-account-file
The system SHALL prepare each guest or account catalog once, without re-seeding deletions or altering dormant datasets. Adoption into a new, otherwise uninitialized catalog SHALL use the prepared guest catalog as its starting set. Existing account categories SHALL be considered before any initial local seeding for an adoption.

#### Scenario: Fresh guest catalog
- **WHEN** the user starts a new guest dataset
- **THEN** it contains starter categories once, and future opens do not re-seed categories that were deleted

#### Scenario: New account file is seeded
- **WHEN** a new account file is opened
- **THEN** its catalog is prepared once and visible on first paint, with no second starter set layered onto an adopted guest catalog

#### Scenario: Existing account file is not re-seeded
- **WHEN** the same account file reopens on re-login
- **THEN** the existing catalog is retained and later deletions are not undone by seeding

#### Scenario: Seeding is scoped to the opened account
- **WHEN** the app prepares the guest or account catalog
- **THEN** unrelated datasets are neither created nor modified

### Requirement: Database access is safe across process suspension
The app SHALL coordinate guest and account database access with process execution availability so no file or SQLite lock is retained during suspension. Unavailable work SHALL fail or defer without partial mutations, data loss, discarding drafts or queued work, or committing buffered deletions because of suspension.

#### Scenario: Suspension overlaps an active database operation
- **WHEN** a local operation or adoption is interrupted by suspension
- **THEN** it completes within granted time or releases its locks with no partial state or orphaned outbox work

#### Scenario: Work arrives after safe execution ends
- **WHEN** a read or mutation arrives after safe execution becomes unavailable
- **THEN** it acquires no database lock and leaves committed data and pending work intact until work can resume

#### Scenario: Foreground access resumes
- **WHEN** interrupted or deferred access returns to foreground
- **THEN** normal operations resume for the bound dataset and reconstruct saved data and drafts from durable state

#### Scenario: Account binding changes across suspension
- **WHEN** the user changes datasets or signs out while database access is suspended
- **THEN** resumption neither reopens a dormant account nor applies its delayed writes to a different account or guest dataset

#### Scenario: Existing background cleanup uses granted execution
- **WHEN** the system grants or expires a Live Activity cleanup execution window
- **THEN** database access stays within that window, no saved entry or invented duration is produced, buffered deletions are not committed, and no background sync is scheduled

## REMOVED Requirements

### Requirement: Anonymous data is discarded on first login
**Reason**: Discarding the current local-only dataset would lose valid guest records when the user enables sync.
**Migration**: Adopt the current guest dataset under `account-bound-store`; retired pre-release anonymous formats remain unsupported.
