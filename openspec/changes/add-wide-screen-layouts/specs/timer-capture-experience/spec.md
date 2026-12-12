## MODIFIED Requirements

### Requirement: Track opens Today and shows its task count

Single-column Track SHALL offer an accessible toolbar progress control that opens Today in the Track navigation stack, without adding a tab. It SHALL remain usable while timing and when Today is empty. Beside the done/total count, the control SHALL render `checklist.unchecked` when nothing is done (including an empty list), `checklist` while partially done, and `checklist.checked` when every Today task is done (N/N with N > 0). When both panes are visible, the Today pane header SHALL show the accessible, read-only done/total count, and the toolbar progress control SHALL NOT be shown. Both presentations SHALL report counts from the same Today projection and show actual values on first paint whenever the bound local dataset already holds planner data — no 0/0 flash. Count or timer-state changes SHALL NOT shift the numeric readout or Start/Stop. Stop's label, visual role, and position SHALL remain unchanged for planner-linked timers; there SHALL be no separate Track completion control.

#### Scenario: Progress changes on the existing Track screen
- **WHEN** a task is completed, reopened, or updated by sync
- **THEN** the visible progress control or Today pane header shows the updated count without moving the numeric readout or Start/Stop

#### Scenario: Counts are instant on warm data
- **WHEN** Track appears with a bound local dataset that already holds planner data
- **THEN** the visible progress control or Today pane header shows the actual count on first presentation with no 0/0 flash

#### Scenario: Linked Stop refreshes the count
- **WHEN** a linked Stop completes a task
- **THEN** the visible progress control or Today pane header updates to the new count without further navigation

#### Scenario: Icon follows completion
- **WHEN** single-column Track is visible and Today holds no done tasks, some done tasks, or all tasks done (non-empty)
- **THEN** the control renders `checklist.unchecked`, `checklist`, or `checklist.checked` respectively

#### Scenario: Progress appears once in two-pane Track
- **WHEN** Track has room to show both panes
- **THEN** the Today header shows done/total and the toolbar does not show a progress control

#### Scenario: Stop a planner-linked timer
- **WHEN** the user stops a linked timer from Track
- **THEN** the existing Stop control saves the entry and completes the linked task through the same local save, with ordinary Stop feedback

## ADDED Requirements

### Requirement: Wide Track shows the same timer and full Today planner together

Track SHALL place the full Today planner on the left and the existing timer on the right when they can fit side by side with readable content, reachable controls, and usable scrolling in the current window. The Today pane SHALL offer the existing checklist, composer, suggestions, task editor, and task actions. Both panes SHALL use the same running timer and existing Start/Stop semantics. If they cannot fit, Track SHALL offer the existing single-column timer and the pushed Today page. Switching presentations SHALL NOT start or stop a timer, create or change a task, or discard an editor or composer draft.

#### Scenario: Use both parts of Track in landscape
- **WHEN** the user opens Track on a full-size landscape iPad or the fully opened Duo in landscape at the default text size with the keyboard closed
- **THEN** the full Today checklist appears on the left and the timer on the right, with Start/Stop and planner actions reachable within their panes

#### Scenario: Start from Today and stop from the timer pane
- **WHEN** the user starts a task from Today while both panes are visible and later presses Stop in the timer pane
- **THEN** the timer displays the same linked run without a navigation round trip, one committed entry is saved, and the linked task and count update in place

#### Scenario: Resize while using Today
- **WHEN** the two-pane view collapses while the user is working in Today
- **THEN** the existing Today page stays accessible with the editor or composer input and staged categories intact, and the timer retains its elapsed anchor
- **AND** expanding again shows the same Today context beside the timer without a duplicate Today page

#### Scenario: Resize while using the timer
- **WHEN** the two-pane view collapses while the user is using the timer and not working in Today
- **THEN** the timer remains visible in single-column Track and the toolbar progress control returns as the entry point to Today
