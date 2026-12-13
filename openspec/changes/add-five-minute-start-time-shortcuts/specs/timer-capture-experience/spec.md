## MODIFIED Requirements

### Requirement: Running start time is editable via Started caption
While a timer is running, Track SHALL show a tappable `Started HH:MM` caption under the numeric timer (caption case, secondary color). Tapping it SHALL open the chosen start editor (one of: inline expanding hourAndMinute wheel, presets half-sheet, native compact popover — spike winner, default inline wheel). The editor SHALL offer only the start time (no End, no date UI); presets SHALL be bidirectional minute steppers grouped as `−30 −15 −5 | +5 +15 +30` that move the wheel from its current position without applying (cumulative taps accumulate; forward steps clamp at now). All six shortcuts SHALL share one equal pill width per row, readable and operable at narrow widths and large text sizes, including through VoiceOver; the new shortcuts SHALL have localized labels describing the amount and direction of the adjustment in all shipped locales. Tapping a preset SHALL move the wheel and play the selection haptic. The wheel SHALL be minute precision (floored, LogTime precedent) with an explicit Today | Yesterday day segment (no silent day folds). Confirming a new start SHALL rewrite only the running draft's `started_at`, restart the elapsed ticker from the new anchor, and recompute derived duration at Stop as `endedAt - newStart`. The gate SHALL be `newStart <= now`: future times SHALL be rejected (confirm disabled, no error text — LogTime gate grammar). Overlap with existing entries SHALL be allowed (manual-entry precedent). The caption slot SHALL be reserved in all Track states (empty in idle/ready/saving/saved) so the Start/Stop action never moves (D10). The caption SHALL show `Started yesterday HH:MM` (localized) when the draft start falls on a prior calendar day; the picker itself stays time-only. Strings SHALL be localized in `en` + `ru` via `L10n` (U4); colors SHALL use `Theme` semantics only.

#### Scenario: Open the start editor
- **WHEN** the user taps the `Started HH:MM` caption while running
- **THEN** the chosen editor opens (wheel expands in place / half-sheet presents / system popover anchors) without moving the Stop action

#### Scenario: Backdate via preset
- **WHEN** the user picks a `-15` preset for a run started 2 minutes ago and confirms
- **THEN** the draft `started_at` moves 15 minutes earlier, elapsed jumps by 15 minutes, and Stop saves the entry with the earlier start plus a single entry-create outbox row; if Stop also completes a linked task, that task's completion date does not follow the backdated start

#### Scenario: Preview and confirm a five-minute correction
- **WHEN** the wheel shows 17:50 and the user taps `−5` twice, then `+5` once, with all selected times in the past
- **THEN** the wheel shows 17:45 and the running start is unchanged until confirmation; dismissing without confirming leaves the running start unchanged
- **AND** if the user confirms instead, the running start becomes 17:45

#### Scenario: Preset pills share one equal width
- **WHEN** the start editor sheet opens at any supported width
- **THEN** every visible preset pill has the same width (one row of six, or two grouped rows of three with the same order)

#### Scenario: Preset tap plays the selection haptic
- **WHEN** the user taps any preset stepper
- **THEN** the wheel moves by that preset and the selection haptic plays

#### Scenario: Five-minute step past now
- **WHEN** the wheel shows 18:46 today, the sheet's reference time is 18:48:37 today, and the user taps `+5`
- **THEN** the wheel shows 18:48 today and confirmation is available

#### Scenario: Five-minute step across midnight
- **WHEN** the wheel shows 00:03 today and the user taps `−5`
- **THEN** the wheel shows 23:58 and the day segment switches to Yesterday, without applying the change

#### Scenario: Future start rejected
- **WHEN** the user wheels to a time later than now
- **THEN** confirm stays disabled and no draft write occurs

#### Scenario: Slot reserved across states
- **WHEN** Track is idle, ready, saving, or saved
- **THEN** the caption slot holds its height empty and the primary action keeps its exact frame

#### Scenario: Overnight run labels the day
- **WHEN** the running draft start falls on a prior calendar day
- **THEN** the caption reads the localized yesterday form and the picker still edits time-only

#### Scenario: Today segment rebuilds the pick on today's date
- **WHEN** the user switches the editor's day segment to Today while the wheel shows a yesterday time (e.g. an overnight run started yesterday 08:00)
- **THEN** confirming applies today at the wheel time when it is in the past, and stays disabled with no error text when the wheel time is still in the future
