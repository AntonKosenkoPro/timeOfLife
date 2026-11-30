## MODIFIED Requirements

### Requirement: Normal account permissions sessions and deletion
A review-code login SHALL issue normal access, refresh, and account-status credentials under existing device identity, refresh TTL/recovery, logout, ownership and account-lifecycle rules. It SHALL NOT bypass authentication for account features, ordinary authorization, account-file binding, account deletion or revocation fences, and SHALL authorize only the configured account. Guest mode SHALL be the same local-only feature for reviewers and all other users. Reviewers SHALL be able to edit and permanently delete their account through the ordinary flow. Deletion SHALL atomically remove persisted review-attempt records with its operational data, with no inherited review exception on later same-email registration. Review authentication racing deletion SHALL NOT resurrect or authorize a deleted UUID.

#### Scenario: Two reviewer devices remain independent
- **WHEN** two devices sign in to the same review account and one signs out
- **THEN** normal per-device logout applies and the other session remains valid

#### Scenario: Reviewer deletes the account
- **WHEN** the authenticated reviewer confirms permanent account deletion
- **THEN** the ordinary purge removes account content, credentials and attempt records, and the configured review code cannot recreate or access it

#### Scenario: Deleted email is registered again
- **WHEN** ordinary email registration creates a new UUID using the same address
- **THEN** the previous review code does not authorize it without explicit operator reconfiguration

#### Scenario: Reviewer continues without an account
- **WHEN** a reviewer chooses the guest path
- **THEN** the ordinary local-only features work with no review credentials and no access to the review account's data
