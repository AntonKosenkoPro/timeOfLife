## ADDED Requirements

### Requirement: The inline task draft scrolls on one line

The Today composer SHALL keep a single editable line at the selected Dynamic Type size. Text that exceeds the field width SHALL scroll horizontally inside the field so the insertion point remains visible, without widening or heightening the composer.

#### Scenario: Long draft
- **WHEN** typing, pasting, or selecting a suggestion fills the field beyond its width
- **THEN** the overflow is reachable horizontally and the composer keeps its single-line layout

### Requirement: Blocked-action messages expire

The blocked-Start and running-task-delete messages SHALL dismiss with a fade five seconds after the most recent rejected attempt, unless the relevant error clears earlier.

#### Scenario: A blocked action is attempted again
- **WHEN** the user retries a blocked Start or running-task delete while its error is visible
- **THEN** the renewed message remains visible for five seconds from the latest attempt and then fades without changing the task, timer, or navigation

### Requirement: An overly long task name shows a visible submit error

Submitting a Today inline-composer draft whose trimmed name exceeds the shared timer-name limit SHALL show an inline error with the limit and SHALL retain the draft without creating a task, starting a timer, or changing navigation or focus. The compose button SHALL show the same error instead of opening the sheet when the draft is over the limit. The error SHALL clear when the draft is corrected or cleared.

#### Scenario: Submit an overly long task name
- **WHEN** the user submits a Today draft whose trimmed name exceeds the shared timer-name limit
- **THEN** a visible error appears, the draft is retained for editing, and no task is created, no timer starts, and navigation and focus are unchanged

#### Scenario: Open the create sheet with an overly long draft
- **WHEN** the user taps the compose button with a draft whose trimmed name exceeds the limit
- **THEN** the same inline error appears without opening the sheet or changing the draft

## MODIFIED Requirements

### Requirement: An open task starts the existing timer

Activating Start on an open task SHALL start that exact task in one tap when no timer is active and return to Track after a successful start. Starting a task SHALL copy its name, categories, and notes into the running draft; a task without categories SHALL fall back to the existing exact-text Recents inheritance for categories. While the run is active, category and notes edits SHALL converge live in both directions between the running draft and the linked task in the same chokepoint transaction; the locked timer name SHALL NOT change. Returning to Track after a successful start SHALL present the running timer immediately, with no further navigation required. The existing Track name and exact-text category inheritance rules SHALL apply. While a run is active, saving, or awaiting a Stop retry, the planner SHALL remain usable except for starting another task. A task rename SHALL NOT change the locked timer name. The blocked-Start inline error SHALL read `Stop the timer first.` (with localized equivalents in all five locales).

#### Scenario: Track retag reaches the planner
- **WHEN** the user toggles categories while the linked timer runs
- **THEN** the planner task shows the same categories in place without navigation

#### Scenario: Planner edit reaches the running timer
- **WHEN** the user saves category or notes changes on the running task in the editor sheet
- **THEN** the running draft carries the same values with the ticker and locked name untouched, and Track refreshes in place without navigation

#### Scenario: Convergence is visible without navigating
- **WHEN** categories or notes change on either side while both Today and Track are loaded
- **THEN** each visible screen reflects the change in place without navigating away and back

#### Scenario: Track shows the running timer at once
- **WHEN** the user starts an open task from the planner and returns to Track
- **THEN** Track presents the running state for the started task immediately, with no extra navigation required

#### Scenario: Start without replacing a timer
- **WHEN** a task Start is tapped while another run is active
- **THEN** no timer starts; the row shows the short inline red error `Stop the timer first.`, shakes, and plays the reject haptic

#### Scenario: Start one of two identically named tasks
- **WHEN** an idle user starts one of two tasks with the same name and later successfully stops the timer
- **THEN** the ordinary timer saves its entry and only the explicitly selected task becomes done
