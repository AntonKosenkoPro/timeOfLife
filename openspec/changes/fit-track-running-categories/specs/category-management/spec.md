## ADDED Requirements

### Requirement: Category selection preserves optional ordered assignments
The unified entry form and both running-timer category presentations SHALL make the full available category catalog reachable and allow zero, one, or multiple categories with order preserved. Where the host provides a creation action, the wrapping selector SHALL offer a trailing creation chip: a dashed-outline action chip with `plus` glyph and localized creation label, never a category icon, checkmark, or ordinal. The complete inline running selector SHALL hug its content when it fits, with 1 pt top and bottom clearance for chip borders. When it does not fit, Track SHALL present the summary and full-picker action specified by `timer-capture-experience`. Entry-form selector layout SHALL remain unchanged.

Toggling categories SHALL NOT move, restyle, or select the creation chip. Saving SHALL persist the entry's ordered category set. There is no activity entity or Activity editor. Recents chips SHALL display only the icon of the first category of each exact text's newest entry and SHALL NOT display category names. Whenever two or more categories are selected, each selected chip SHALL display its 1-based position in selection order (tap order; deselect-then-reselect appends at the end); deselecting any chip SHALL renumber remaining selections to the dense sequence 1…n. Ordinal presentation SHALL cap at 99. Ordinal changes (select, deselect, renumber, checkmark↔ordinal swap) SHALL animate with a fade. Selecting or deselecting chips SHALL NOT change chip geometry; the ordinal glyph SHALL fit the existing fixed symbol slot so rows do not repack.

#### Scenario: Assign multiple categories
- **WHEN** the user selects two or more categories for an entry and saves
- **THEN** the entry is associated with every selected category in the chosen order

#### Scenario: Selection order is visible on chips
- **WHEN** the user selects a second category (tap order C then A)
- **THEN** the first-tapped chip shows 1 and the second-tapped chip shows 2, and the previously single-selected chip swaps its checkmark for its ordinal with a fade

#### Scenario: Deselecting renumbers remaining chips
- **WHEN** the user deselects a selected chip while two or more others stay selected
- **THEN** the remaining selected chips renumber to the dense sequence 1…n preserving their relative tap order, with a fade

#### Scenario: Returning to one selection restores the checkmark
- **WHEN** deselecting leaves exactly one category selected
- **THEN** the remaining chip swaps its ordinal back to the checkmark with a fade

#### Scenario: Remove one assignment
- **WHEN** the user deselects one category while leaving others selected and saves
- **THEN** only the deselected association is removed

#### Scenario: Clear all assignments
- **WHEN** the user deselects every category and saves
- **THEN** the entry remains valid with no categories

#### Scenario: Selection does not move surrounding layout
- **WHEN** the user selects or deselects categories (including reaching a two-digit ordinal count)
- **THEN** chip positions, row wrapping, and everything above the selector stay pixel-identical apart from the glyph/fill change itself

#### Scenario: Assignment save fails
- **WHEN** the entry and its selected category set cannot be committed together
- **THEN** neither the entry fields nor its persisted category set changes and the draft remains available for retry

#### Scenario: Capture inherits but never requires
- **WHEN** the user starts a timer or opens the entry form
- **THEN** no category is required and inherited categories remain fully editable

#### Scenario: Categoryless entry chip has no icon
- **WHEN** a Recents chip's newest entry has no categories
- **THEN** the chip renders with the exact text and no icon

#### Scenario: Creation chip is always last and distinct
- **WHEN** a wrapping selector renders with a creation action
- **THEN** a single creation chip appears after all category chips with action styling (dashed outline, plus glyph, localized label) that never participates in selection, and selecting or deselecting categories never moves, restyles, or selects it

#### Scenario: Small catalogs stay compact
- **WHEN** the complete running selector including creation fits inline
- **THEN** it sizes to its content without reserving empty chip rows, and the chip borders are fully visible

#### Scenario: No creation action means select-only
- **WHEN** a selector host provides no creation action
- **THEN** no creation chip renders and the selector remains select-only

## MODIFIED Requirements

### Requirement: Inline category creation from entry contexts
The entry form (CREATE and EDIT modes) and the running timer's category selector SHALL offer category creation through the trailing **Add category** chip. When Track shows the summary instead of inline chips, the same creation action SHALL be available in the full picker. Activating it SHALL push the full category editor (name field plus icon grid, identical validation and duplicate rules as Profile creation) onto the host navigation stack — the CREATE sheet's internal stack, the History stack for pushed entry forms, or the Track stack — and SHALL NEVER present a second sheet over the CREATE sheet. Saving a valid category SHALL pop back to the originating surface, reload its options, and append the new category id to the originating selection in tap order, provided the originating draft still owns the selection. The creation action SHALL be reachable only from an entry form or the held running-timer context; in idle, ready, saving, and saved states Track shows Recents and does not offer running-category creation. A duplicate name SHALL keep the editor open with the localized duplicate-name error and editor draft intact, identical to Profile creation. The action SHALL expose a stable accessibility identifier distinct from category-chip identifiers, a localized VoiceOver label naming the action without the Button trait word, and a minimum 44 pt tap target. All copy SHALL be localized in every shipped locale.

#### Scenario: Create from the entry form
- **WHEN** the user activates the creation chip in the entry form's categories row, enters a unique valid name with an icon, and saves
- **THEN** the editor pops back to the entry form whose draft is otherwise intact, and the new category appears selected in the selector

#### Scenario: Create while the timer runs
- **WHEN** the user activates the creation action on Track or in the full picker, enters a unique valid name with an icon, and saves while the same draft is active
- **THEN** the editor pops back to its origin, the new category is appended to the running selection, and the persisted draft snapshot updates

#### Scenario: Creation chip unreachable while idle
- **WHEN** no running draft is presented (idle, ready, saving, or saved states)
- **THEN** the below-button slot shows Recents and the running category controls are neither interactive nor exposed to VoiceOver

#### Scenario: Duplicate name from an entry context
- **WHEN** the user attempts to save a name that differs from an existing category only by case or surrounding whitespace
- **THEN** no category is created, the editor stays open with the draft intact, and a localized duplicate-name error permits correction

#### Scenario: Cancel keeps both drafts
- **WHEN** the user goes back from the pushed editor without saving
- **THEN** the catalog is unchanged and the originating entry or timer draft is exactly as before

#### Scenario: VoiceOver identifies the creation chip
- **WHEN** VoiceOver focuses the creation action
- **THEN** it announces the localized creation action as a button, distinct from any category chip

## REMOVED Requirements

### Requirement: Entries support optional multiple category assignments
**Reason**: The old requirement bundled ordered selection with the retired four-row running Track viewport, internal scrolling, and scroll-edge dividers.

**Migration**: `Category selection preserves optional ordered assignments` retains the shared selection and entry guarantees. `timer-capture-experience` defines the complete inline selector and full-picker overflow behavior. Existing catalog and selection data are unchanged.
