## ADDED Requirements

### Requirement: Scan Text shortcut in the shared Notes editor

The shared Notes editor SHALL offer a leading scan icon and a localized, VoiceOver-accessible Scan Text label in a bar directly above the on-screen keyboard while notes input is focused, editable, and the system action is available. The same shortcut SHALL be available in Log Time, History entry editing, Today task create/edit, and Track running notes and post-stop review. The shortcut SHALL open the native iOS Scan Text interface directly. The existing navigation controls and notes counter SHALL remain in the navigation area.

#### Scenario: Open the scanner with one tap
- **GIVEN** the Notes field is focused with the on-screen keyboard visible and iOS offers Scan Text for that field
- **WHEN** the user taps the labeled shortcut
- **THEN** iOS opens its Scan Text input for the current note without any intermediate menu

#### Scenario: Insert recognized plain text into the draft
- **GIVEN** the user has placed the cursor or selected part of the current draft
- **WHEN** the user confirms Insert in the native scanner
- **THEN** the recognized plain text is inserted at the cursor or replaces only the selected text, the counter updates, and the Notes editor remains open without saving

#### Scenario: Dismiss a scan without inserting
- **GIVEN** the native scanner is previewing recognized text
- **WHEN** the user dismisses it without choosing Insert
- **THEN** the notes draft and count are unchanged by the scan and there is no new unsaved edit attributable to it

#### Scenario: Saving still uses the existing notes controls
- **GIVEN** text has been inserted from a scan into the current draft
- **WHEN** the user confirms or discards the Notes editor
- **THEN** the same write-back or discard behavior applies as if that text had been typed

#### Scenario: Scanning past the limit does not bypass validation
- **WHEN** inserting scanned text takes the draft past 2,000 Unicode scalars and the user tries to confirm the Notes editor
- **THEN** the existing over-limit feedback prevents saving without truncating the draft or closing the editor

#### Scenario: Scan Text is unavailable
- **WHEN** iOS does not offer Scan Text for the current Notes field or notes input is disabled
- **THEN** the shortcut is not shown and the editor keeps its existing behavior for that state

#### Scenario: Track stops during a scan preview
- **GIVEN** the running Notes editor has not inserted the currently previewed scan
- **WHEN** the timer stops while the preview is active
- **THEN** the preview neither changes the saved entry's notes nor creates a post-stop review by itself, and any earlier unconfirmed notes edits remain eligible for the existing review flow
