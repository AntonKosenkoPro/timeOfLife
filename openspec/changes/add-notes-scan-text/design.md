## Context

See [proposal.md](proposal.md) for the placement reference and scope, and [the entry-editor delta](specs/entry-editor/spec.md) for behavior. `NotesEditorPage` currently owns a SwiftUI `TextEditor`, its page-local draft, and the counter. Forms take a copy back only on ✓; Track also observes confirmed text-input edits before ✓ so it can retain them if the run stops. This design is needed because iOS can send provisional text through the same input control while a scan is still in progress.

## Goals / Non-Goals

**Goals:** Launch the system input from the focused multiline editor, preserve native selection and editing, and keep provisional text out of the page's draft and Track's dirty-state calculation.

**Non-Goals:** A new scanner UI or OCR layer, a generic text-input rewrite, a new permission flow, a new save path, or changes to Stop/review, storage, and sync.

## Decisions

1. **Target the notes responder directly.** Use public UIKit `UIAction.captureTextFromCamera(responder:identifier:)` with the specific editable text input and check `canPerformAction(_:withSender:)` for `captureTextFromCamera(_:)` in the active context, including at activation. Gate the accessory on current focus, editability and system availability rather than a hard-coded device/language list. Own a small `UITextView` bridge local to the shared page so the action, selection, and input lifecycle belong to the same responder. Avoid private SwiftUI view introspection, global responder routing, and custom camera/recognition sessions.
2. **Attach one action to the keyboard area.** Use a leading icon-and-label button in a keyboard accessory, not another navigation item or a menu. Prefer the system action's localized title and image; use Theme for app-owned chrome and `L10n` with all twelve locales if any copy is app-owned. Keep one VoiceOver button, a usable hit target, and room for larger text. Leave the counter and X/✓ where they are. Preserve initial focus, keyboard dismissal, multiline scrolling, placeholder alignment, and system text interactions.
3. **Publish committed input only.** Let UIKit insert or replace at the selection. Treat marked text as provisional: do not publish it to the page draft, update Track's retained text, or overwrite the input/selection with a SwiftUI echo during composition. Reconcile the final committed text through the same binding as typing. Test that aborting or freezing the native session cannot publish a preview or a late result into a different page, run, or task. The page remains the source of the counter, the over-limit feedback, and write-back via existing callers.

## Risks / Trade-offs

- **A system action can be unavailable or become unavailable** → rely on the responder's availability check, omit the control rather than leaving a dead button, and verify on a supported iPhone plus an unavailable environment. The UIKit docs do not settle the first-use privacy experience for this path; observe it on device without adding an app camera session or speculative permission prompt.
- **SwiftUI reconciliation or a Stop transition can disrupt native input** → exercise cancel, selection replacement, Undo, keyboard/focus restoration, and stop-during-preview on device. Keep the existing Track freeze/write boundaries; confirm previously edited text still reaches the exact stopped entry only via its existing review flow when applicable.
- **Camera behavior cannot be validated by simulating recognized text alone** → use the test-first and physical-device gates in [tasks.md](tasks.md). Before implementation, record a failing shortcut acceptance check or an explicit automation exception with a manual red/green substitute; automate stable draft-state behavior where practical. No red evidence is claimed at proposal time. Prune temporary test scaffolding and run the prescribed final suites.

## Migration Plan

No migration or rollout coordination. Reverting the shared editor change restores the prior input UI without changing saved plain-text notes.

## References

- Context7 UIKit (`/websites/developer_apple_uikit`), iOS 18 SDK via Xcode 16+: “iOS 18 SDK via Xcode 16+: captureTextFromCamera(_:), UIAction.captureTextFromCamera(responder:identifier:), canPerformAction(_:withSender:), native Live Text interaction with UITextView current selection, hardware, permission and privacy requirements” and the topic query recorded in [proposal.md](proposal.md). [UIKit](https://developer.apple.com/documentation/uikit/uiresponder/capturetextfromcamera(_:)) documents the availability check and marked-text callbacks; [Apple's keyboard input session](https://developer.apple.com/videos/play/wwdc2021/10276/?time=307) demonstrates a dedicated launcher with system-localized presentation.
- Context7 Apple HIG (`/websites/developer_apple_design_human-interface-guidelines`): the keyboard toolbar and accessibility query in [proposal.md](proposal.md). Apply the placement and labeling guidance to the visible icon-plus-label control.
