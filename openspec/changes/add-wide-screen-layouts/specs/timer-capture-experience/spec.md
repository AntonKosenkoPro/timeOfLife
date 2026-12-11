## MODIFIED Requirements

### Requirement: Track opens Today and shows its task count

Track SHALL offer a compact, accessible progress control that opens the Today planner in the Track navigation stack in the single-column presentation and takes the user to the existing Today pane in the two-pane presentation, without adding a tab. The control SHALL report done and total counts from the same Today projection, with an entry point even when the list is empty. Counts SHALL present actual values on first paint whenever the local account file already holds planner data — no 0/0 flash. The control SHALL render `checklist.unchecked` when nothing is done (including an empty list), `checklist` while partially done, and `checklist.checked` when every Today task is done (N/N with N > 0). It SHALL remain usable while timing and SHALL NOT shift the numeric readout or Start/Stop when counts or timer state change. Stop's label, visual role, and position SHALL remain unchanged for planner-linked timers; there SHALL be no separate Track completion control. The control SHALL render the `checklist` system symbol beside the done/total count.

#### Scenario: Progress changes on the existing Track screen
- **WHEN** a task is completed, reopened, or updated by sync
- **THEN** Track shows the updated Today count without moving the numeric readout or Start/Stop, and activating the count takes the user to the same checklist in the current presentation

#### Scenario: Counts are instant on warm data
- **WHEN** Track appears with a bound account file that already holds planner data
- **THEN** the control shows the actual done/total counts on first presentation with no 0/0 flash

#### Scenario: Linked Stop refreshes the count
- **WHEN** a linked Stop completes a task
- **THEN** the control updates to the new done/total counts without further navigation

#### Scenario: Icon follows completion
- **WHEN** Today holds no done tasks, some done tasks, or all tasks done (non-empty)
- **THEN** the control renders `checklist.unchecked`, `checklist`, or `checklist.checked` respectively

#### Scenario: Stop a planner-linked timer
- **WHEN** the user stops a linked timer from Track
- **THEN** the existing Stop control saves the entry and completes the linked task through the same local save, with ordinary Stop feedback

## ADDED Requirements

### Requirement: Wide Track shows the same timer and full Today planner together

Track SHALL place the existing timer and the full Today planner side by side when they can fit with readable content, reachable controls, and usable scrolling in the current window. The Today pane SHALL offer the existing checklist, composer, suggestions, task editor, and task actions. Both panes SHALL use the same running timer and existing Start/Stop semantics. If they cannot fit, Track SHALL offer the existing single-column timer and the pushed Today page. Switching presentations SHALL NOT start or stop a timer, create or change a task, or discard an editor or composer draft.

#### Scenario: Use both parts of Track in landscape
- **WHEN** the user opens Track on a full-size landscape iPad or the fully opened Duo in landscape at the default text size with the keyboard closed
- **THEN** the timer and the full Today checklist appear together, with Start/Stop and planner actions reachable within their panes

#### Scenario: Start from Today and stop from the timer pane
- **WHEN** the user starts a task from Today while both panes are visible and later presses Stop in the timer pane
- **THEN** the timer displays the same linked run without a navigation round trip, one committed entry is saved, and the linked task and count update in place

#### Scenario: Resize while using Today
- **WHEN** the two-pane view collapses while the user is working in Today
- **THEN** the existing Today page stays accessible with the editor or composer input and staged categories intact, and the timer retains its elapsed anchor
- **AND** expanding again shows the same Today context beside the timer without a duplicate Today page

#### Scenario: Resize while using the timer
- **WHEN** the two-pane view collapses while the user is using the timer and not working in Today
- **THEN** the timer remains visible in the single-column Track and Today remains reachable through the progress control
