## Context

Today uses a UIKit field to handle Return without resigning while a task saves. Its SwiftUI capsule and keyboard gestures must preserve that behavior. The shell's deep-link counters replay their most recent values so requests that arrive before the first shell subscription can be handled.

## Goals / Non-Goals

- Preserve the draft, selection, and staged categories on keyboard dismissal; preserve in-flight text input and caret behavior while editing.
- Scope timed dismissal to the two blocked-action messages. Keep the existing rejection haptics and early-clear rules.
- Keep cold-open links deliverable without making them a standing instruction to select Track. Do not persist the last selected tab.

## Decisions

- Explicitly constrain the UIKit input to the proposed width and one intrinsic line. Recognize a field-originating downward pan at the end of the drag using dominant direction and distance, allowing system text gestures to recognize simultaneously. The list continues to own interactive keyboard dismissal; the composer does not move with the finger.
- Give each blocked-action message its own cancellable five-second lifetime. A new rejection restarts that lifetime. Fade only the disappearing inline message.
- Show the shared timer-name limit above the composer when an overlong draft is submitted or the compose button is tapped. Keep the error visible until the draft is corrected or cleared. Shorten the blocked-Start copy to “Stop the timer first.” while keeping the message local to the row.
- Acknowledge requests separately from publishing them. `@Published` delivers in `willSet`, so resetting the same property synchronously from its subscriber can be overwritten by the original write. Handle the published event ID once, including events published before subscription.

## Risks / Trade-offs

- A gesture may compete with selection or IME input → retain system interaction, stand down for VoiceOver and marked text, and verify with the software keyboard visible.
- Ordinary cold launch and launch via a Live Activity link have different inputs → verify tab behavior separately and use a subscription replay regression for link routing.

## Research

- iOS 18+ via Xcode 16+: Context7 `/websites/developer_apple_swiftui` — “single-line TextField horizontal scrolling and size constraints; dismiss software keyboard with FocusState or scrollDismissesKeyboard; view task cancellation and withAnimation when showing transient feedback.”
- `/websites/developer_apple_design_human-interface-guidelines` — “Text fields single line editing and keyboard dismissal; nonintrusive feedback; tab bar selection preserving user navigation.”
- `/websites/developer_apple_uikit` — “iOS 18+ text input horizontal overflow: UITextView textContainer maximumNumberOfLines widthTracksTextView and scrollRangeToVisible to keep the caret visible.” Apple’s UIKit gesture guidance documents simultaneous recognition using a gesture delegate.
- External setup/best-practice query is inapplicable: the control and gesture use the Apple SDK, with no external library or service added.
- Follow-up validation feedback: Context7 `/websites/developer_apple_design_human-interface-guidelines` — “Text fields validation feedback near the field describe how to correct text input” and “Concise error messages plain language actionable text for mobile interfaces” (timely nearby actionable feedback); Context7 `/websites/developer_apple_swiftui` — “SwiftUI iOS 18 SDK via Xcode 16+ inline validation conditional Text, accessible dynamic type, native text field submission” (validate before submission, conditional field-adjacent Text). External services/libraries N/A (existing local planner validation/UI).
