## MODIFIED Requirements

### Requirement: History rows offer read-only copy actions
Touching and holding a saved History entry row SHALL open a native context menu containing only the localized copy actions for that entry, in unfiltered History and in search results. When the entry's notes contain non-whitespace text, the preview alongside the menu SHALL show the pressed entry's summary followed by its saved note, starting at the beginning of the note rather than at a search match. The preview SHALL preserve line breaks in the displayed text, show the full note when it fits, and end with an ellipsis when it does not. When notes are empty or whitespace-only, the default row preview SHALL remain unchanged. The notes preview SHALL NOT change regular History rows, including their existing notes indicators, search-match excerpts, and tap behavior.

**Copy name** SHALL copy the entry's exact stored name as plain text to the system clipboard. **Copy notes** SHALL appear only when notes contain non-whitespace text and SHALL copy the entire stored notes as plain text, preserving whitespace and line breaks rather than copying the displayed excerpt or preview. Opening or dismissing the menu SHALL NOT write to the clipboard. Copying SHALL work offline and SHALL NOT edit an entry, navigate, clear the search, or enqueue app sync or undo work. VoiceOver users SHALL be able to invoke the same available commands from the existing single accessibility element for the row without changing its label.

#### Scenario: Preview a short note without adding it to the list
- **GIVEN** two rows in unfiltered History have the same name and different short notes
- **WHEN** the user touches and holds either row
- **THEN** the preview shows that row's summary and its own full note, including any line breaks
- **AND** neither regular row shows its note text

#### Scenario: Preview a long note from a search result
- **GIVEN** a History search result shows an excerpt around a match later in a long note
- **WHEN** the user touches and holds that result
- **THEN** the preview shows the beginning of the saved note below the entry summary and indicates omitted trailing text with an ellipsis
- **AND** the copy actions remain available and the underlying search excerpt is unchanged

#### Scenario: Copy the name of the pressed row
- **WHEN** the user touches and holds a saved History row and chooses **Copy name**
- **THEN** the clipboard contains that row's exact saved name, including its original casing, with no categories, dates, or duration appended
- **AND** the user remains in the same list with its current query unchanged

#### Scenario: Copy full notes from a search result
- **WHEN** the user chooses **Copy notes** on a History search result that shows a shortened excerpt of a multiline note
- **THEN** the clipboard contains the full stored note, including line breaks and any text outside the excerpt or preview

#### Scenario: Hide the notes action for a blank note
- **WHEN** the user opens the context menu on an entry whose notes are empty or contain only whitespace
- **THEN** the menu offers **Copy name** and does not offer **Copy notes**
- **AND** the default row preview has no notes section or placeholder

#### Scenario: Dismiss without copying
- **WHEN** the user opens the menu and dismisses it without choosing a command
- **THEN** the clipboard remains unchanged and the editor does not open

#### Scenario: Copy with VoiceOver
- **WHEN** a VoiceOver user focuses a History row and invokes one of its available copy commands
- **THEN** the same stored field is copied as when the corresponding context menu command is selected
- **AND** the existing row label does not reveal the full hidden note
