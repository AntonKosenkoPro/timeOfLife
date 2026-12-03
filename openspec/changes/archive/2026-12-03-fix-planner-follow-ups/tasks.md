## 1. Reproduce and research

- [x] 1.1 Complete the Context7 research bundle and record the sources in the design.
- [x] 1.2 Record baseline composer layout, keyboard dismissal, blocked-message lifetime, and the navigation replay.

## 2. Implement

- [x] 2.1 Constrain the composer to one horizontally scrollable line and recognize downward dismissal without disturbing text editing.
- [x] 2.2 Fade the two planner errors after five seconds, restarting the timeout on another rejection.
- [x] 2.3 Preserve user tab selection by consuming pending deep-link requests once.
- [x] 2.4 Update the relevant design, project context, and FURPS behavior.

## 3. Verify

- [x] 3.1 Rerun the baseline regressions against the fix.
- [x] 3.2 Run iOS and backend checks and strict OpenSpec validation.

### Baseline evidence

On `2505e633`, the iOS 18.6 Hold tests measured the composer widening from
225 pt to 709 pt with long input. A 48 pt slow downward drag left the keyboard
visible (the longer legacy test drag dismissed it). Both blocked-action
messages were still visible six seconds after rejection. A Combine probe using
the app's navigation publisher fired a cold-open Track request again when the
subscriber remounted after the user switched to History.

### Fixed-tree evidence

The same iOS 18.6 Hold checks passed for long-text geometry, short and
long downward drags, and disappearance of both error messages. The
navigation probe retained History after subscribing again, and a fresh warm
link still selected Track exactly once.

The full iOS 27.2 suite passed (1,355 tests), including re-arming and
early-clear coverage. SwiftLint, Go formatting/build/vet/lint/tests, and
strict OpenSpec validation passed.

The iOS 27.2 Hold run passed long and slow-swipe composer checks, a cold
launch followed by switching to History, and empty-Return dismissal. The
long-draft screenshot shows the final word and caret inside the capsule.

## 4. Task name validation and blocked-Start copy

- [x] 4.1 Show a correction message when the trimmed name exceeds the shared timer-name limit, retaining the draft and preserving focus. Verify the rejected submission makes no change and a valid submission still saves.
- [x] 4.2 Shorten the blocked-Start inline error to `Stop the timer first.` and localize it. Verify the message fits on one line at Small text size and the active timer stays in place.
- [x] 4.3 Align Design (`Design/SCREENS/TodayPlanner.md`), FURPS (`Requirements/FURPS/Timetracking.md` U3), and `docs/project-context.md` with 4.1–4.2, then run strict OpenSpec validation.

The pre-fix view-model probe confirmed that an over-limit submission
silently left the draft in place. The iOS 27.2 Hold test at Small text
size confirmed the 60-character message after both keyboard Return
and a compose-button tap. Rejection retained the draft and keyboard
without appending a row; clearing the draft dismissed the message and
submitting a corrected name appended the task.

The iOS 18.6 Hold test at Small text size showed `Stop the timer first.`
on one line, with the original task still in progress. The error
disappeared while the planner stayed open.

The final iOS 27.2 suite passed (1,362 tests), along with SwiftLint,
backend checks, and strict OpenSpec validation. The signed iPhone
Release build passed signature verification.
