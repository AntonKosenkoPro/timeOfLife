## ADDED Requirements

### Requirement: Insights is available and accessible for the active dataset
The period switch, lens toggle, hero total and breakdown rows SHALL be available for either the guest or the authenticated account and reflect only that active dataset's committed entries. They SHALL expose stable accessibility labels and identifiers and support VoiceOver and Dynamic Type. Row labels SHALL name the category or activity and its localized duration.

#### Scenario: Guest opens Insights without a connection
- **WHEN** a guest has logged time and opens Insights offline
- **THEN** the breakdown uses their committed guest entries and does not request sign-in

#### Scenario: VoiceOver reads a row
- **WHEN** VoiceOver focuses a breakdown row
- **THEN** it announces the category or activity name and its localized duration

## REMOVED Requirements

### Requirement: Insights is signed-in-only and accessible
**Reason**: Computing the local breakdown does not require an account.
**Migration**: Use `Insights is available and accessible for the active dataset`.
