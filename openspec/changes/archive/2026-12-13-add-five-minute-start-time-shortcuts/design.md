## Context

`RunningStartEditor.swift` builds `StartPresetRow` from two ordered offset lists in `RunningStartTimeResolver`. The sheet already stages taps, floors to the minute, clamps against the clock captured when the sheet opened, and updates the day segment before handing one confirmed value to `TrackViewModel`. Adding two pills makes the existing row wider; the fallback layout and the new spoken labels need explicit decisions.

## Goals / Non-Goals

**Goals:** Reuse the current sheet, preset handler, and Done path. Fit six accessible controls without crowding the picker.

**Non-Goals:** No new clock, date-arithmetic path, view-model behavior, database code, or Live Activity behavior. Do not redesign the editor or alter labels on the existing four buttons.

## Decisions

1. **Use the existing preset path.** Add `5` at the inner edge of each offset list. Keep the existing calendar, frozen reference clock, minute flooring, and single Done callback. Immediate apply or a separate `±5` action would bypass the preview and duplicate the existing gates.
2. **Use one row when it fits, two grouped rows when it does not.** Keep the divider between signs in the single row. In the fallback, keep the minus group above the plus group, preserving tap and VoiceOver order. Use fit-based layout (e.g. SwiftUI `ViewThatFits`), retain the 48-point minimum height and at least 44-point target width, and leave the wheel and confirm control reachable via the sheet’s existing detents. Do not shrink targets, truncate the signed amounts, or hide shortcuts behind horizontal scrolling.
3. **Localize explicit direction for the new buttons.** Keep compact visible `−5` and `+5` labels and add `L10n` labels equivalent to “Move start 5 minutes earlier/later” in all 12 shipped locales. Unlike “5 minutes ago,” the action label does not suggest a fixed offset from now. Keep the existing button style and `Theme` tokens.
4. **Equal pill widths via expanding frames.** Give every preset label `maxWidth: .infinity` so pills in a row divide the width equally (six in the single row, three-plus-three in the fallback — both rows then match). Fit measurement still uses content size, so the `ViewThatFits` switch and the existing detents behave as before; targets stay at 48pt height and at least 44pt width.
5. **Selection haptic on preset tap.** Call the existing `Haptics.selection()` wrapper from the shared preset action (the same moment as recents-chip and Start selection taps). No new generator code and no Reduce Motion gating — haptics are the non-motion channel and fire regardless, matching the existing planner/track precedent.

Research: the exact ctx7 queries and iOS 18 SDK floor are recorded in [proposal.md](proposal.md#research). Apple HIG's Pickers, VoiceOver, and Typography guidance supports keeping the wheel, naming the actions, and avoiding truncation; Apple's SwiftUI custom-layout guide demonstrates choosing a fitting arrangement.

## Risks / Trade-offs

- **A second row consumes vertical space.** Verify narrow width and accessibility text sizes with the existing medium/large detents; all six buttons, the wheel, and Done must remain reachable without clipping.
- **A correct offset list does not prove that the rendered buttons are tappable or preview-only.** Before implementation, record a failing check that opens the real sheet and expects the two controls; replay it after the change and exercise cumulative taps, clamp, midnight, dismissal, and confirmation. No red evidence exists at proposal stage. Remove any temporary omission-only probes before final verification.

## Migration Plan

No migration. Revert the UI and localization changes together if needed; the timer draft format is unchanged.
