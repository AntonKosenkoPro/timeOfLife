## MODIFIED Requirements

### Requirement: Per-user database file
The system SHALL store each account in a distinct App Group database named `lifio_<userId>.db`. Guest records SHALL live in a separate guest dataset with no account credentials or active account marker. At most one dataset SHALL be presented and mutable by tracker surfaces at a time; the app SHALL NOT expose a dormant account or a staging destination to those surfaces.

#### Scenario: One active file per account
- **WHEN** the device holds account A, account B and a guest dataset while A is active
- **THEN** tracker operations use only A, with B and the guest dataset inaccessible to those operations

### Requirement: First login adopts or creates the account file
On successful authentication the app SHALL use the existing file for that account or create one if absent. It SHALL finish required cold-launch deletion finalization, starter preparation, and the initial local snapshot before exposing the account shell. Ordinary sign-in and cached restore without guest adoption SHALL NOT block the account shell on background sync. An Enable sync enrollment from a guest SHALL follow the one-way adoption rules. Retired anonymous and dev-install formats SHALL NOT be revived or imported.

#### Scenario: Fresh account seeds starter categories
- **WHEN** direct sign-in creates a fresh account file without guest adoption
- **THEN** that file starts with one prepared starter catalog and no legacy anonymous records

#### Scenario: Reinstall after erase re-seeds
- **WHEN** an erased account file is created again on sign-in
- **THEN** the app prepares that file's initial catalog once under the usual seeding or guest adoption rule

#### Scenario: Shell never mounts before seed
- **WHEN** a file first binds and its catalog still needs preparation
- **THEN** no tracker reads mount before the catalog is ready

#### Scenario: First sync stays background
- **WHEN** direct sign-in or cached restore prepares an account file without a pending guest adoption
- **THEN** the shell mounts with a complete local snapshot while relay convergence runs in the background

### Requirement: Re-login resumes the dormant file
The app SHALL reopen the existing account file on re-login, preserving pending mutations, incremental sync cursors, and dormant drafts. Re-login through Enable sync SHALL also adopt the current guest dataset without resetting existing account sync cursors.

#### Scenario: Outbox drains and cursors continue
- **WHEN** an account with pending operations and advanced cursors signs back in
- **THEN** the same file is used and those operations and cursors continue without a full re-pull solely because of re-login

### Requirement: Logout keeps all account files
The system SHALL preserve all account files on logout, including pending outbox work, undo state, cursors, and active or retained timer drafts. It SHALL clear account session state and return to Welcome with no dataset bound; a fresh guest dataset SHALL be created only when the user chooses Continue without an account. No record or draft belonging to an account SHALL be detached or copied into guest storage.

#### Scenario: Logout retains dormant dirty outbox
- **WHEN** the user signs out with entries, tasks, pending operations, or a running timer
- **THEN** Welcome is shown with no dataset bound and no guest dataset created; the account retains its data and the same account can resume it on re-login

#### Scenario: Explicit sign-out returns to Welcome
- **WHEN** the user signs out from Account
- **THEN** the app shows Welcome with sign-in choices and Continue without an account, no account history, tasks, or timer is visible, and the account file stays dormant and intact; Continue without an account starts a fresh guest dataset and re-login resumes the same account

## ADDED Requirements

### Requirement: Guest adoption is automatic and one-way
Successful Enable sync enrollment SHALL append the current guest dataset to the authenticated destination, whether the account is new or existing. It SHALL preserve committed time entries, all live categories including unused custom categories, and My Day tasks including past completions; it SHALL NOT overwrite unrelated destination records or deduplicate distinct entries or tasks by content. Imported tasks SHALL preserve their status, original civil completion date, notes, ordered tags, and their relative order, appended after existing account tasks without reordering them. Guest deletions SHALL NOT be applied to the account or relay.

The app SHALL keep the guest dataset usable while authentication and remote preparation are pending and SHALL retire it only once its adoption is durable. An interrupted enrollment SHALL be retryable without loss, duplicate imports, or transferring a guest dataset to two destinations. No normal account sync push SHALL send guest data before successful adoption.

#### Scenario: New or existing account adopts the guest data
- **WHEN** a guest enables sync and authenticates to either a new or an existing account
- **THEN** their records and task ordering are appended once, including completed tasks outside today's view, with no separate confirmation prompt

#### Scenario: Adoption stops partway
- **WHEN** authentication, network, storage or app execution interrupts enrollment before the durable handoff
- **THEN** imported data is not partially exposed and the user's guest history and running timer remain usable while enrollment can be retried

#### Scenario: Commit succeeds before guest cleanup
- **WHEN** enrollment is interrupted after the account commit but before guest retirement or upload
- **THEN** recovery completes the same handoff without recreating entries, tasks, categories, or a second running draft

### Requirement: Guest local-data erase is explicit and scoped
An explicit guest Delete local data action SHALL permanently erase ONLY the active guest dataset file — entries, tasks, categories, drafts, and pending local state — then retire the guest choice and bind nothing afterwards (the app returns to Welcome with no dataset bound). Dormant account files SHALL be untouched by a guest erase, and no guest file SHALL be touched by the account Delete local data; an account-bound (or unbound) store SHALL refuse the guest path and vice versa. Both erase paths SHALL refuse a dataset that is mid-adoption (enrollment preparing, or the dataset retired for handoff): the claim owns the file until the destination commits, so the erase throws, deletes nothing, and the handoff can complete or retry.

#### Scenario: Guest erase removes only the guest file
- **WHEN** a guest confirms Delete local data while account files exist on the device
- **THEN** the active guest file is gone, Welcome is shown with no dataset bound, and every account file stays intact and resumable

#### Scenario: Account erase leaves guest files alone
- **WHEN** the account Delete local data removes the active account file
- **THEN** no guest dataset file is created, modified, or deleted

#### Scenario: Erase during adoption is refused
- **WHEN** an erase is requested while the dataset is mid-adoption
- **THEN** the erase throws without deleting anything and the handoff proceeds or retries unchanged
