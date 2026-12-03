# day-planner Specification

## Purpose

Lets users prioritize today's work, see what they have finished, and track time on a planned task without mixing the checklist into History.

## Requirements

### Requirement: Today is the only planner view

The planner SHALL show all unfinished tasks and tasks completed on the current local calendar date. Each completion SHALL retain the calendar date on which it was recorded by the device performing the action. Carry-forward SHALL be automatic, preserve task identity and order, and require no mutation or sync write. The planner SHALL refresh the visible day when it changes, including on foreground return. There SHALL be no other day view or carry-forward button.

#### Scenario: Return after missing multiple days
- **WHEN** the user returns several days later with unfinished tasks and tasks completed on earlier dates
- **THEN** every unfinished task appears once in its existing relative order, earlier completed tasks do not appear, and nothing is written just to show Today

#### Scenario: A completion stays in place for the rest of the day
- **WHEN** a task is completed and the current local calendar date is still its completion date
- **THEN** its checked row remains in place; when the date advances it no longer appears unless reopened

### Requirement: Planned tasks are an independently editable checklist

A task SHALL hold a trimmed, valid timer name, an optional ordered category set, and optional notes; all three are edited in the task editor sheet. Task notes SHALL observe the same 2000-trimmed-rune bound as entry notes. Tasks with identical names SHALL have separate identities. The user SHALL be able to rename, reorder, complete, reopen, and delete visible tasks offline. Tapping a non-completed task SHALL open the task editor sheet — the manual entry form with the Start and End cards omitted (same Name entry behavior, Categories, Notes, order, cards, validation, and save gate); there SHALL be no inline renaming in the row. Tapping a completed task SHALL NOT open the editor. The sheet SHALL show an `In progress` subheader when editing the running task and offer the red destructive Delete control at the bottom (same color and wording as the entry editing form, per HIG destructive style); delete SHALL be disabled for a running task, and tapping the disabled delete SHALL show an explicit red error message stating the running task cannot be deleted (short form), shake it, and play the reject haptic instead of deleting. The Name field SHALL be read-only for the running task; Categories and Notes stay editable. New tasks SHALL append after existing Today rows. Completing or reopening a task SHALL keep its position and SHALL NOT start, stop, create, or modify a timer or time entry; completing a task SHALL play the success haptic. Completing or reopening a task SHALL NOT change the row's height or move sibling rows. Completed tasks SHALL NOT open the editor; a completed task is edited only after reopening it. The running linked task SHALL NOT be deletable — no swipe-to-delete affordance. The list SHALL NOT use an Edit button or edit-mode deletion UI; reordering SHALL run through a dedicated reorder control with no delete affordances. Each row SHALL show the task's ordered categories as small icon+name chips under the task name and a notes indicator when its notes are non-empty; the running task's row SHALL show a localized `In progress` label in the accent color instead of a Start button.

#### Scenario: Two tasks use the same name
- **WHEN** the user adds two tasks with the same valid name, then edits or removes one
- **THEN** the other row is unaffected

#### Scenario: Reopen a task after logging time
- **WHEN** the user reopens a task that was completed by Stop
- **THEN** the task becomes unfinished at its existing position, and the saved entry is unchanged

#### Scenario: Deleting the running task explains itself
- **WHEN** the user taps the disabled delete on a running task
- **THEN** an explicit red error message stating the running task cannot be deleted appears, shakes, and plays the reject haptic; nothing is deleted

#### Scenario: Edit a task in the sheet
- **WHEN** the user renames a task and changes its categories and notes in the editor sheet and saves
- **THEN** the task updates in place with the new name, category set, and notes, and no saved entry changes

#### Scenario: Row shows categories and notes
- **WHEN** a task holds categories or non-empty notes
- **THEN** its row shows the ordered category icons and a notes indicator respectively, and VoiceOver announces both

#### Scenario: Running task reads In progress
- **WHEN** a task has an active linked timer
- **THEN** its row shows the localized `In progress` label and no Start button

#### Scenario: Toggle keeps the list still
- **WHEN** the user completes or reopens a task
- **THEN** the row keeps its exact height (the Start affordance slot is preserved in both states) and no other row moves

### Requirement: The composer supports repeated adds without dismissing the keyboard

The Today page SHALL use one inline composer fixed at the bottom of the screen with a single task list surface above it. The composer cluster SHALL match capsule-height metrics: a fully-rounded capsule field (iMessage), a neutral circular compose control matching the actual capsule height (min 44pt, `square.and.pencil` new-task editor semantics — never `plus`/submit), screen-consistent leading/trailing insets, and equal gaps between control, field, and screen edges — no oversized button, no boxy corners, no ragged indents, no undersized disc. The composer card SHALL carry a contrasting border so its purpose reads with and without typed text (no in-card leading affordance — the compose control left of the card is the entry affordance). While the keyboard is open, a single horizontally scrollable line of suggestion chips drawn from the full local history of distinct logged names (no pool cap; local committed entries only, no network) SHALL sit fixed above the composer with the composer directly above the keyboard; an empty draft shows up to the 5 newest names and a typed draft ranks exact case-insensitive matches first, then prefix matches newest-first, capped at 5; each chip shows its suggestion's first category icon, and tapping a chip fills the composer with its exact text and stages that suggestion's full category set for the created task. After a chip tap the line shows only the selected chip, rendered in the selected style (filled accent, matching the Track Recents selected presentation), until the user types again; the staged set persists until the draft clears or another chip is tapped. Submitting a valid draft SHALL play the system success haptic; tapping a chip SHALL play the selection haptic. Return on an empty draft SHALL dismiss the keyboard. A downward drag of the task LIST that reaches the keyboard SHALL dismiss it interactively (native `.scrollDismissesKeyboard(.interactively)` — tracking the finger, cancellable by reversing); upward scrolling SHALL keep the keyboard open — dismissal engages only at the keyboard's edge, never on upward scrolls. A discrete downward swipe starting on the composer FIELD SHALL also dismiss the keyboard (no finger-tracking — a fixed field cannot drive it; stands down under VoiceOver). Both paths coexist. The field SHALL track actual first-responder state (end-echo): no update pass SHALL re-acquire first responder after a genuine resign; there SHALL be no separate dismiss button. Choosing a chip SHALL create no task and start no timer. Submitting a valid draft (keyboard Return key or the composer's Add accessibility action — there SHALL be no separate visible Add button) SHALL append one task at the end of the list with an expanding insertion, clear the composer, keep the input focused with the keyboard open, and scroll the new row into view above the keyboard. Focusing the composer SHALL scroll the list to its bottom. A discrete downward swipe starting on the composer FIELD SHALL dismiss the keyboard (no finger-tracking; stands down under VoiceOver — the LIST path above stays interactive). A compose control left of the composer SHALL open the editor sheet in create mode with no delete affordance, seeded from the inline composer: Name from the current draft text, Categories from the currently staged ordered set when a chip is selected (a draft typed without tapping a chip stages nothing, so Categories seed empty — the staged set survives typing until the draft clears or another chip is tapped), Notes always blank. An empty draft SHALL open a blank form. Cancelling the sheet SHALL leave the inline draft and any staged set intact. Its VoiceOver label SHALL carry localized new-task meaning, distinct from the Add/submit label, and activating it SHALL never submit the typed draft. This supersedes blank-on-open: the create sheet is never blank while the composer holds text or a staged set. The composer, chips line, and compose control SHALL use system Liquid Glass styling per HIG where available, with a graceful non-glass fallback. When the draft matches no suggestion, the chips line SHALL show a localized no-match placeholder instead of an empty strip. The field SHALL never resign first responder across a submit — no dismiss/reopen cycle of any duration. The composer SHALL suppress the Return key's default resign at dispatch (custom submit handling that never resigns), rather than restoring focus afterwards. Invalid or failed submission SHALL NOT append a row or discard the draft. Row changes SHALL use non-disruptive feedback and respect Reduce Motion. The visible vertical gaps keyboard↔capsule, capsule↔chips, and chips-or-no-match-placeholder↔last list row SHALL read as one equal value. The compose control SHALL render as a neutral circular control matching the actual capsule height (min 44pt) with `square.and.pencil` new-task editor semantics and an adaptive foreground legible in both appearances (supersedes the §27 neutral-disc target). The composer clear SHALL render as a high-contrast adaptive glyph near the capsule trailing cap with an accessible hit target that clears without dismissing the keyboard or losing focus. Scrolling to a locally added task SHALL fire in sync with its insertion (no delayed second-pass scroll) while preserving focus and end order.

#### Scenario: Add consecutive tasks
- **WHEN** the user adds a valid task with Return and then types and submits the next name
- **THEN** each submitted task appears at the end in submission order, the composer keeps input focus without resigning, and the keyboard stays still throughout — no dismiss/reopen cycle of any duration

#### Scenario: New task expands in at the end
- **WHEN** the user submits a valid draft
- **THEN** the new row expands from zero to full height at the end of the list and scrolls into view above the keyboard; under Reduce Motion the insertion uses a non-expanding transition instead

#### Scenario: Focus survives the save round-trip
- **WHEN** the user submits a valid draft
- **THEN** the draft clears and the same field stays focused through the store write and snapshot reload without ever resigning first responder; no list, suggestion, or empty-state change steals focus, and a resign/reopen flicker of any duration fails this requirement. The resign is prevented at dispatch — the field never leaves first responder — never repaired by refocusing.

#### Scenario: Downward pull dismisses interactively
- **WHEN** the user drags downward until the drag reaches the keyboard
- **THEN** the keyboard tracks the finger offscreen, reversing the drag cancels the dismissal, drafts/chips/selection are untouched, and nothing submits

#### Scenario: Upward scroll keeps the keyboard
- **WHEN** the user scrolls upward through the task list with the keyboard open
- **THEN** the keyboard stays open and browsing never dismisses it

#### Scenario: Resign sticks
- **WHEN** the keyboard resigns by any path (empty Return, drag, system)
- **THEN** it stays dismissed until the user refocuses the composer; no store write, reload, or layout pass re-acquires first responder

#### Scenario: Chips filter as you type
- **WHEN** the user types with the keyboard open
- **THEN** the fixed chips line above the composer shows up to 5 suggestions — exact case-insensitive matches first, then prefix matches newest-first — and an empty draft shows up to the 5 newest distinct logged names

#### Scenario: Fill from a chip
- **WHEN** the user taps a chip
- **THEN** its exact text fills the composer and its full category set is staged; the line shows only the selected chip in the selected presentation until typing resumes; no task is created, and no timer starts

#### Scenario: Submit carries staged categories
- **WHEN** the user submits a draft filled from a chip
- **THEN** the created task carries the staged full category set

#### Scenario: No matches show a placeholder
- **WHEN** the typed draft matches no suggestion
- **THEN** the chips line shows the localized no-match placeholder instead of an empty strip

#### Scenario: Gaps read even
- **WHEN** the keyboard is open with chips shown, then with the no-match placeholder instead
- **THEN** the visible gaps keyboard↔capsule, capsule↔chips, and chips-or-placeholder↔last row are equal in both states

#### Scenario: Neutral compose control, visible clear
- **WHEN** the user looks at the composer cluster in either appearance
- **THEN** the compose control reads as a neutral circular `square.and.pencil` control (no accent fill, no `plus` — `plus` promises submitting the draft) with a 44pt target, and the clear glyph near the capsule trailing cap is high-contrast and clears without dismissing the keyboard or losing focus

#### Scenario: Scroll lands with the insertion
- **WHEN** the user submits a valid draft or saves the create sheet
- **THEN** the new end row scrolls into view in the same pass as its expanding insertion (no delayed second scroll), with focus and end order preserved

#### Scenario: Compose control seeds the sheet, never submits
- **WHEN** the user activates the compose control with a typed draft present (with or without a selected chip)
- **THEN** the New task sheet opens with the current draft name and blank Notes. It keeps the ordered categories from the last suggestion selected, even if the name was subsequently edited; typing without a suggestion supplies no categories. Opening creates nothing. A successful Save creates the task and clears the inline draft and its staged categories.

#### Scenario: Compose control with empty draft opens blank, cancel keeps the draft
- **WHEN** the user activates the compose control with an empty draft, or cancels the seeded create sheet
- **THEN** the sheet opens blank (empty draft) or closes leaving the inline draft and any staged set intact; nothing submits in either path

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
