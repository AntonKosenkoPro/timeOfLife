# History Entry List Specification

## Purpose

Lets users review their committed time entries as a read-only, day-grouped list in the History tab, showing activity identity, categories, timeframe, and duration.
## Requirements
### Requirement: History shows committed time entries
The History destination SHALL display committed `TimeEntry` records as a chronological list, newest first, grouped by the day each entry started on. The list SHALL NOT show running (uncommitted) timer sessions. An empty or whitespace-only search query SHALL preserve the existing unfiltered History presentation. A valid non-empty query SHALL narrow the displayed entries according to `history-search`, retaining the same grouping and ordering and omitting days without matches. This narrowing applies to list updates from creation, editing, deletion, sync, and undo; a changed entry appears only if it matches the current query.

#### Scenario: History with entries
- **WHEN** the user selects History with a blank query and at least one committed time entry exists
- **THEN** the app shows a list of time entries grouped by day, newest day first, with entries within each day ordered newest first

#### Scenario: History with no entries
- **WHEN** the user selects History with a blank query and no committed time entries exist
- **THEN** the app shows the existing empty state (`historyEmptyTitle` / `historyEmptySubtitle`) and no list

#### Scenario: Running timer is not in History
- **WHEN** a timer is running and the user selects History
- **THEN** the running session does not appear as a History entry until the timer is stopped and saved

#### Scenario: Return after saving on Track
- **WHEN** the user stops and saves a timer on Track and returns to History
- **THEN** the saved entry appears in its day group and contributes to the day total without requiring a manual refresh

#### Scenario: Save through an existing external-stop path
- **WHEN** an existing external-stop path saves the running timer while History remains visible, or finishes while the app is backgrounded and History becomes visible again
- **THEN** History shows the committed entry and recomputed day total without requiring a tab switch or manual refresh after it becomes visible

#### Scenario: Off-screen event does not consume staleness
- **WHEN** History is off-screen and an external-stop or foreground event fires, and a notification-less save lands afterwards
- **THEN** the off-screen event marks History stale without reloading, and the next appear still reloads so the later save appears in its day group

#### Scenario: Search narrows existing day groups
- **WHEN** a valid non-empty query matches committed entries from some days
- **THEN** only those entries appear, once each, in their original start-day groups and newest-first ordering
- **AND** days with no matches have no header

### Requirement: Each History row shows entry identity and timing
Each History row SHALL display the entry's own text (headline — the entry's identity; there is no activity identity), the entry's start–end timeframe and natural-language duration (right-aligned), the entry's own comma-separated category names (left-aligned caption), and the first category's SF Symbol icon (leading, spanning both text lines, top-aligned with the name's cap-height top, not the text frame top). The duration SHALL render in the device locale's natural language with locale-correct unit abbreviations and plurals (e.g. English `1h 20m`; Russian uses Russian abbreviations). Rows with no categories SHALL render a `questionmark` fallback icon. Rows and their accessibility labels SHALL NOT display producer/source labels; notes indication and existing category/timing geometry are unchanged.

#### Scenario: Row with categories
- **WHEN** an entry has one or more categories
- **THEN** the row shows the first category's icon (leading), the entry text (headline), all category names comma-separated (caption, left-aligned), the start–end timeframe (caption, right-aligned), and the duration (headline, right-aligned, top line)

#### Scenario: Row with no categories
- **WHEN** an entry has no categories
- **THEN** the row shows a `questionmark` fallback icon (leading), the entry text (headline), no category names, the start–end timeframe (caption, right-aligned), and the duration (headline, right-aligned, top line)

#### Scenario: Entry with no end time
- **WHEN** an entry has a start time but no end time (duration not yet computed)
- **THEN** the row shows the start time and an in-progress indicator in place of the end time and duration

#### Scenario: Duration follows the device locale
- **WHEN** the device locale is Russian and an entry lasted 1 hour 20 minutes
- **THEN** the row duration renders with Russian unit abbreviations (not `1h 20m`)

#### Scenario: Notes search adds context below the normal row
- **WHEN** notes are in scope and contain a matching text term
- **THEN** the row retains its identity, categories, timing, duration, and icon and adds the contextual excerpt beneath them
- **AND** tapping either highlighted text or the excerpt performs the existing whole-row action

#### Scenario: Retired provenance is not displayed
- **WHEN** an entry is shown after syncing a row that previously carried provider metadata
- **THEN** neither the row nor its VoiceOver label contains a source suffix or imported-entry designation

### Requirement: History rows indicate entries with notes
Each History row SHALL show a small blue notes icon when the entry's notes are non-empty and SHALL show no icon otherwise. Whitespace-only notes count as empty. The icon is purely presentational: it changes no tap, swipe, long-press, or navigation behavior, and the row's VoiceOver label folds in a localized "has notes" affordance when the icon is shown. This indicator SHALL remain present under search even when a matching notes excerpt is shown; it SHALL NOT by itself reveal note contents. A search excerpt SHALL follow `history-search` scope and match rules and its displayed plain text SHALL be included in the existing single-element row label.

#### Scenario: Row with notes shows the icon
- **WHEN** an entry has non-empty notes
- **THEN** its History row shows the small blue notes icon on line 2, immediately left of the timeframe

#### Scenario: Row without notes shows no icon
- **WHEN** an entry has empty notes
- **THEN** its History row renders exactly as today, with no icon and no layout shift beyond the icon's absence

#### Scenario: Whitespace-only notes count as empty
- **WHEN** an entry's notes contain only whitespace or newlines
- **THEN** its History row shows no notes icon

#### Scenario: Icon does not change row interaction
- **WHEN** the user taps a History row that shows the notes icon
- **THEN** the unified entry form opens for that entry, exactly as for rows without the icon

#### Scenario: VoiceOver announces notes presence
- **WHEN** VoiceOver reads a History row whose entry has non-empty notes
- **THEN** the row label includes the localized "has notes" affordance alongside the existing text, duration, categories, and timeframe
- **AND** includes the displayed excerpt only when scoped notes search reveals one, without reading the full hidden note

### Requirement: Day groups use relative-then-absolute labels with static total sublines
Day group headers SHALL use relative labels ("Today", "Yesterday") for the two most recent days and the regional-standard absolute date for older days. Each header SHALL show the day label on its first line and a total as a subheader second line, following the Calendar Agenda week-number pattern. For a blank query the total SHALL be the day's full tracked time ("8h 30m tracked": total formatted in the device locale's natural language with a localized "tracked" suffix). For a valid non-empty query the total SHALL count only matching entries and use a localized "matching" suffix instead. The total subline SHALL be visible in every header position — in-list and pinned alike, with no scroll-state gating. On compact width, the day label SHALL be left-aligned to the `EntryRow` icon column's leading edge (both at `Theme.spacingMedium`); regular width follows when the iPad reflow lands (deferred: iPhone-first scope). Day group headers SHALL render as bare two-line blocks with no background fill or material. Pinned headers do NOT occlude scrolled rows — row text may visibly cross beneath a pinned header on every OS (accepted bleed); the day label and total subline remain readable. Under Reduce Transparency / Increase Contrast nothing changes (there is no material to fall back from; the page background is opaque).

#### Scenario: Today's entries
- **WHEN** entries exist for the current calendar day with a blank query
- **THEN** their day group header reads "Today" (localized) with the day's full tracked time as its subline

#### Scenario: Yesterday's entries
- **WHEN** entries exist for the previous calendar day with a blank query
- **THEN** their day group header reads "Yesterday" (localized) with the day's full tracked time as its subline

#### Scenario: Older entries
- **WHEN** entries exist for a day before yesterday with a blank query
- **THEN** their day group header reads the absolute date formatted using the device's regional settings, with the day's full tracked time as its subline

#### Scenario: In-list headers show the full two lines
- **WHEN** a day group header sits in its in-list scroll position (not pinned at the top)
- **THEN** the header shows the day label on its first line together with the applicable tracked/matching total subline on its second line — in-list and pinned headers render identically

#### Scenario: Day with in-progress entries
- **WHEN** a day group contains an entry with no end time
- **THEN** the total counts only entries with a known `durationSeconds`; in-progress entries contribute zero to the total

#### Scenario: Total follows the device locale
- **WHEN** the device locale is Russian
- **THEN** the day total renders with Russian unit abbreviations followed by the applicable localized "tracked" or "matching" suffix

#### Scenario: Pinned header bleed is accepted
- **WHEN** the user scrolls a day group so its header pins at the top of the list
- **THEN** scrolled row text may remain visible crossing beneath the pinned header, while the day label and total subline stay readable

#### Scenario: Reduce Transparency changes nothing
- **WHEN** Reduce Transparency (or Increase Contrast requiring opacity) is enabled
- **THEN** day group headers render exactly as otherwise (bare text over the opaque page; no material involved)

#### Scenario: Search totals are not full-day totals
- **WHEN** a query matches 30 minutes within a day containing 8 hours of entries
- **THEN** its header shows the original day label and 30 minutes with the localized "matching" suffix
- **AND** clearing the query restores the 8-hour total with the localized "tracked" suffix

### Requirement: Pinned header stays legible over dense content on iPad
On regular-width (iPad) panes the pinned day group header SHALL keep the day label and the total subline simultaneously legible over scrolling entry rows in light and dark appearances, with no opaque seam or material against the navigation bar and no label/subline overlap at any supported Dynamic Type size.

#### Scenario: iPad landscape pinned header
- **WHEN** the user scrolls History on an iPad landscape pane so a day header pins
- **THEN** the day label and the total subline are both readable with rows visible beneath, and no opaque band separates the header from the navigation bar

#### Scenario: Large Dynamic Type keeps label and subline apart
- **WHEN** the device uses an accessibility-large Dynamic Type size
- **THEN** the day label and the total subline do not overlap or clip

### Requirement: History rows offer read-only copy actions
Touching and holding a saved History entry row SHALL open a native context menu containing only the localized copy actions for that entry, in unfiltered History and in search results. When the entry's notes contain non-whitespace text, the preview alongside the menu SHALL show the pressed entry's summary followed by its saved note, starting at the beginning of the note rather than at a search match. The preview SHALL preserve line breaks in the displayed text, show the full note when it fits, and end with an ellipsis when it does not. When notes are empty or whitespace-only, the default row preview SHALL remain unchanged. The notes preview SHALL NOT change regular History rows, including their existing notes indicators, search-match excerpts, and tap behavior.

**Copy name** SHALL copy the entry's exact stored name as plain text to the system clipboard. **Copy notes** SHALL appear only when notes contain non-whitespace text and SHALL copy the entire stored notes as plain text, preserving whitespace and line breaks rather than copying the displayed excerpt or preview. **Copy name** SHALL carry a document icon and **Copy notes** a notes icon. Opening or dismissing the menu SHALL NOT write to the clipboard. Copying SHALL work offline and SHALL NOT edit an entry, navigate, clear the search, or enqueue app sync or undo work. VoiceOver users SHALL be able to invoke the same available commands from the existing single accessibility element for the row without changing its label.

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

#### Scenario: Copy items carry icons
- **WHEN** the user opens the context menu on a saved History row
- **THEN** **Copy name** shows a document icon and **Copy notes** (when offered) shows a notes icon

### Requirement: History rows offer context-menu delete with confirmation
Touching and holding a saved History entry row SHALL offer a destructive **Delete** alongside the copy actions, in unfiltered History and in search results. **Delete** SHALL carry a trash icon with destructive red styling and SHALL be offered for every saved entry. Activating it SHALL present a confirmation alert reusing the entry-form delete semantics (title "Delete this entry?" with a message naming the entry's text); confirming SHALL remove the entry from all lists immediately, enter the durable undo buffer with no outbox row yet, and keep the deletion restorable through the DEFAULT system Undo confirmation until restart or a successful relay push, with cold launch committing it. Dismissing the alert SHALL leave the entry and any draft unchanged. Deleting SHALL work offline and SHALL NOT navigate, clear the search, or open the entry form. VoiceOver users SHALL be able to invoke **Delete** from the same single accessibility element for the row.

#### Scenario: Confirmed delete removes the entry
- **WHEN** the user chooses **Delete** on a saved History row and confirms the alert
- **THEN** the entry disappears from its day group (removing the group when empty) and the deletion stays restorable through the system Undo confirmation

#### Scenario: Delete confirmation cancels cleanly
- **WHEN** the user dismisses the delete confirmation without confirming
- **THEN** the entry and any draft remain unchanged and no undo is registered

#### Scenario: Delete carries a destructive trash icon
- **WHEN** the user opens the context menu on a saved History row
- **THEN** **Delete** shows a trash icon with destructive red styling

#### Scenario: Delete with VoiceOver
- **WHEN** a VoiceOver user focuses a History row and invokes **Delete**, then confirms the alert
- **THEN** the same removal and undo behavior applies as when confirming from the context menu

### Requirement: History offers manual entry creation
The History destination SHALL offer a `[+]` action in the navigation bar that opens the Log Time sheet (`manual-entry`). The `[+]` action SHALL remain reachable at all scroll positions, alongside the inline "History" title and Profile button. Saving from the sheet SHALL refresh the list and include the new entry in its day group when the query is blank or the entry matches the active valid query. Saving SHALL NOT clear the query or force a non-matching entry into the result list.

#### Scenario: Open the Log Time sheet
- **WHEN** the user activates the `[+]` action in the History navigation bar
- **THEN** the Log Time sheet opens with default times and empty name, categories, and notes

#### Scenario: Action stays reachable
- **WHEN** the user scrolls the History list down and back up
- **THEN** the `[+]` action remains visible alongside the title and Profile button

#### Scenario: Saved entry appears
- **WHEN** the user saves a manual entry from the sheet opened via `[+]` with a blank query
- **THEN** the sheet dismisses and the entry appears in its day group in the list

#### Scenario: Search remains active after saving
- **WHEN** the user saves an entry that does not match the active query
- **THEN** the sheet dismisses and the query remains unchanged without displaying the new entry
- **AND** clearing the query reveals it in normal History

### Requirement: History reflects entry edits and deletes
Edits saved in the entry form SHALL appear in the History list with updated values in the correct day group when the user returns to it. Entries deleted via the entry form SHALL disappear from the History list (removing the day group when it becomes empty, recomputing the day total) via the existing invalidate/reload chain.

#### Scenario: Edited entry shows new values
- **WHEN** the user edits an entry's interval and returns to History
- **THEN** the entry shows the new timeframe and duration in its day group

#### Scenario: Deleted entry disappears
- **WHEN** the user confirms deletion of an entry and returns to History
- **THEN** the entry is gone and its day group is removed when empty

### Requirement: Tapping a History entry row opens the entry form
The History list SHALL respond to a tap on any saved entry row by opening the unified entry form in EDIT mode on the History navigation stack (see entry-editor capability). Every saved entry SHALL be editable, regardless of its creation surface or retired provenance. History SHALL NOT offer swipe actions or dedicated row-level edit actions; entry deletion is offered through the entry form and the row context menu (see above). The copy + delete context menu is separate from the tap action.

#### Scenario: Tap opens the form
- **WHEN** the user taps a History entry row
- **THEN** the unified entry form opens in EDIT mode with the entry's values prefilled and the normal validity-gated confirm action

#### Scenario: Live Activity saved entry is editable
- **WHEN** the user taps an entry saved through the app after a Live Activity Stop link
- **THEN** the same editable form opens with no imported/read-only mode

#### Scenario: No other row actions
- **WHEN** the user swipes horizontally on a History entry row
- **THEN** no row action is offered

### Requirement: History pull-to-refresh triggers sync only
The populated History list SHALL offer a native pull-to-refresh gesture that runs a sync cycle only: it SHALL NOT perform an explicit local reload (the existing cycle-exit invalidate/reload remains the sole reload path). The empty state SHALL offer no pull gesture in this change. The native spinner SHALL tick exactly as long as the awaited cycle (fresh or joined) lasts.

#### Scenario: Pull with entries while signed in and online
- **WHEN** the user pulls on the populated History list while signed in and online with no cycle in flight
- **THEN** a sync cycle runs, the spinner ticks until it resolves, and the list reloads via the existing cycle-exit path

#### Scenario: Pull joins an in-flight cycle
- **WHEN** the user pulls while a cycle started by any other trigger is in flight
- **THEN** no second cycle starts; the spinner awaits the in-flight cycle's result

#### Scenario: Empty History has no pull
- **WHEN** History shows the empty state (no committed entries)
- **THEN** no pull-to-refresh gesture is offered

### Requirement: Offline pull shows an offline banner
A pull while signed in but offline SHALL NOT start a sync cycle. It SHALL present an inline notice below the navigation bar stating the device is offline (no action link), with 5-second auto-dismiss, re-pull reset, and dismiss-on-leave behavior. A connectivity loss mid-cycle (online at pull, offline during drain) SHALL surface as a cycle error dialog, not the offline banner.

#### Scenario: Offline pull
- **WHEN** the user pulls while signed in with no connectivity
- **THEN** no cycle starts and the offline banner appears in the banner slot

#### Scenario: Mid-cycle connectivity loss
- **WHEN** connectivity drops after a pull-started cycle began
- **THEN** the failure surfaces via the pull error dialog, not the offline banner

### Requirement: Pull-initiated sync failure shows an error dialog
A sync cycle awaited by a pull that ends in error SHALL present a modal dialog with a localized title, the captured secret-free error message as body, and a single OK button that dismisses it. Background cycle failures with no pull in flight SHALL NOT present the dialog (Profile status still reflects them).

#### Scenario: Failed pull shows dialog
- **WHEN** a pull-awaited cycle (fresh or joined) fails
- **THEN** the error dialog appears with the captured message and an OK button

#### Scenario: Background failure shows no dialog
- **WHEN** a foreground/connectivity cycle fails while History is visible with no pull in flight
- **THEN** no dialog appears over History

### Requirement: History reflects synced changes without re-entry
The History destination SHALL reload its day groups when a sync cycle completes while History is visible, including a manual Sync now triggered from the Profile sheet opened over History. Pulled entries, category changes, and tombstone deletions SHALL appear without requiring the user to leave and re-enter the tab.

#### Scenario: Sync now from Profile over History
- **WHEN** the user opens Profile from the History tab, taps Sync now, the cycle pulls cross-device changes, and dismisses Profile
- **THEN** the History list shows the pulled entries and deletions in their day groups without any tab switch

#### Scenario: Automatic sync while History is visible
- **WHEN** a foreground or connectivity-restored sync cycle merges relay changes while History is on screen
- **THEN** the History list reloads to reflect the merged state once the cycle completes

#### Scenario: Failed sync keeps current list
- **WHEN** a sync cycle fails with an offline or transport error having applied no merges
- **THEN** the History list keeps its current content and reports no spurious empty state

### Requirement: History offers entry shake-to-undo through the system Undo confirmation

The History destination SHALL offer restore of a confirmed entry deletion through the DEFAULT system Undo confirmation only: shaking the device surfaces the system Undo prompt, and confirming restores exactly one entry — the most recent entry-owned buffered deletion. The registration SHALL be cleared-then-single (one shake+confirm restores at most one deletion) and SHALL cover entry-owned snapshots only: when the newest buffer row belongs to another surface (e.g. a category deletion), History SHALL offer nothing. While the row's `DELETE` push is in flight, undo SHALL be refused with the existing persistence error. No UndoToast SHALL be shown. Confirming an entry delete in the entry form SHALL still dismiss the form; the entry disappears from History via the existing invalidate/reload chain until restored.

#### Scenario: Shake on History after entry delete restores the entry

- **WHEN** the user confirms an entry deletion, returns to History, shakes the device, and confirms the system Undo prompt
- **THEN** the entry is restored with its text, values, and ordered categories back into its day group, and nothing is synced

#### Scenario: Category-newest buffer offers nothing on History

- **WHEN** the newest buffered deletion is category-owned and the user shakes on History
- **THEN** no Undo action is offered and nothing is restored

#### Scenario: Entry-newest buffer offers nothing on Manage Categories

- **WHEN** the newest buffered deletion is entry-owned and the user shakes on Manage Categories
- **THEN** no category Undo action is offered and nothing is restored

#### Scenario: In-flight push refuses History undo

- **WHEN** the user shakes on History and confirms while the buffered entry deletion's `DELETE` push is in flight
- **THEN** the undo is refused with the existing persistence error and the list is unchanged

#### Scenario: No toast on History undo path

- **WHEN** the user confirms an entry deletion
- **THEN** no UndoToast is shown on the entry form or on History; restore is offered only through the system Undo confirmation

### Requirement: Final row clears the tab bar
On iOS 26 and later, the History list SHALL extend its scroll content beneath the bottom tab bar so rows blur behind the glass mid-scroll. On iOS 18 the tab bar SHALL render opaque so no scrolled content shows through it. On every OS the bottom content inset SHALL keep the final row fully reachable above the tab bar.

#### Scenario: Rows blur beneath the tab bar (iOS 26+)
- **WHEN** the user scrolls History so content crosses the tab-bar line on iOS 26 or later
- **THEN** rows pass visibly blurred beneath the bar with no hard cut at its top edge

#### Scenario: Default tab bar on iOS 18
- **WHEN** the user scrolls History on iOS 18
- **THEN** no scrolled content is visible through the bar (opaque bar)

#### Scenario: Final row reachable while timing
- **WHEN** the user scrolls to the final History row, whether or not a timer is running
- **THEN** the last entry row scrolls fully above the tab-bar chrome with no row permanently obscured

### Requirement: History nav bar stays visible
The History destination SHALL keep the navigation bar (inline "History" title and Profile button) permanently visible while History is on screen, regardless of list scroll position. The Profile button is reachable at all times on History.

#### Scenario: Nav bar visible while timing
- **WHEN** a timer is running and the user selects History
- **THEN** the inline "History" title and Profile button remain visible

#### Scenario: Navigation bar always visible
- **WHEN** the user scrolls the History list down and back up
- **THEN** the inline "History" title and Profile button remain visible at every scroll position

