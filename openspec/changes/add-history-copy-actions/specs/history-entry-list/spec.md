## ADDED Requirements

### Requirement: History rows offer read-only copy actions
Touching and holding a saved History entry row SHALL open a native context menu containing only the localized copy actions for that entry, in unfiltered History and in search results. **Copy name** SHALL copy the entry's exact stored name as plain text to the system clipboard. **Copy notes** SHALL appear only when notes contain non-whitespace text and SHALL copy the entire stored notes as plain text, preserving whitespace and line breaks rather than copying the displayed excerpt. Opening or dismissing the menu SHALL NOT write to the clipboard. Copying SHALL work offline and SHALL NOT edit an entry, navigate, clear the search, or enqueue app sync or undo work. VoiceOver users SHALL be able to invoke the same available commands from the existing single accessibility element for the row without changing its label.

#### Scenario: Copy the name of the pressed row
- **WHEN** the user touches and holds a saved History row and chooses **Copy name**
- **THEN** the clipboard contains that row's exact saved name, including its original casing, with no categories, dates, or duration appended
- **AND** the user remains in the same list with its current query unchanged

#### Scenario: Copy full notes from a search result
- **WHEN** the user chooses **Copy notes** on a History search result that shows a shortened excerpt of a multiline note
- **THEN** the clipboard contains the full stored note, including line breaks and any text outside the excerpt

#### Scenario: Hide the notes action for a blank note
- **WHEN** the user opens the context menu on an entry whose notes are empty or contain only whitespace
- **THEN** the menu offers **Copy name** and does not offer **Copy notes**

#### Scenario: Dismiss without copying
- **WHEN** the user opens the menu and dismisses it without choosing a command
- **THEN** the clipboard remains unchanged and the editor does not open

#### Scenario: Copy with VoiceOver
- **WHEN** a VoiceOver user focuses a History row and invokes one of its available copy commands
- **THEN** the same stored field is copied as when the corresponding context menu command is selected
- **AND** the existing row label does not reveal the full hidden note

## MODIFIED Requirements

### Requirement: Tapping a History entry row opens the entry form
The History list SHALL respond to a tap on any saved entry row by opening the unified entry form in EDIT mode on the History navigation stack (see entry-editor capability). Every saved entry SHALL be editable, regardless of its creation surface or retired provenance. History SHALL NOT offer swipe actions or dedicated row-level edit/delete actions. The copy-only context menu is separate from the tap action.

#### Scenario: Tap opens the form
- **WHEN** the user taps a History entry row
- **THEN** the unified entry form opens in EDIT mode with the entry's values prefilled and the normal validity-gated confirm action

#### Scenario: Live Activity saved entry is editable
- **WHEN** the user taps an entry saved through the app after a Live Activity Stop link
- **THEN** the same editable form opens with no imported/read-only mode

#### Scenario: No other row actions
- **WHEN** the user swipes horizontally on a History entry row
- **THEN** no row action is offered

## REMOVED Requirements

### Requirement: History offers no edit, delete, swipe, or long-press actions
**Reason**: The blanket long-press prohibition conflicts with the new copy-only menu and duplicates the tap, swipe, and mutation rules.
**Migration**: No data or user migration. The surviving tap, swipe, and mutation rules are kept under “Tapping a History entry row opens the entry form.”
