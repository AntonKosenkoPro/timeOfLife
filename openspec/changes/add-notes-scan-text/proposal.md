## Why

When someone wants to copy printed text into a Lifio note, retyping it or looking for a system edit-menu action adds friction. A visible shortcut makes the built-in iOS Scan Text action discoverable without introducing a second editor or scanner.

## What Changes

- Add a leading scan icon and localized Scan Text label in a slim bar directly above the on-screen keyboard in the shared Notes editor. Leave the existing counter and X/✓ in the navigation area.
- Open the native iOS Live Text input directly, without an intermediate menu. On Insert, add plain text at the cursor or replace the selection in the current draft. Canceling the scan leaves the draft unchanged.
- Hide the shortcut when the system action is unavailable or notes input is disabled. Normal typing, pasting, the existing 2,000-scalar limit, and save/discard behavior remain unchanged.
- Non-goals: no custom OCR or camera UI, document scans, attachments, `@` action, or scanning from non-notes fields.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `entry-editor`: Add a Scan Text shortcut to the shared Notes editor. Log Time, History entry editing, Today task create/edit, and Track running notes and post-stop review inherit the same input action; their persistence and navigation contracts do not change.

## Impact

- iOS only. Scope implementation to the shared `NotesEditorPage` input and accessory. No new dependency, backend, OpenAPI, storage, sync, or Live Activity surface change.
- Update the shared editor contract in `Design/COMPONENTS.md`, the relevant screen descriptions/checklists, and `docs/manual-testing.md`. Reconcile applicable FURPS usability, notes, and Track/Live Activity rows. Reuse Apple's localized action label and image if suitable; any app-owned copy must use `L10n` and ship in all twelve locales.
- Research bundle (iOS 18 SDK via Xcode 16+): Context7 UIKit (`/websites/developer_apple_uikit`) — topic: “Live Text as camera keyboard input: how a dedicated notes launcher exposes localized Scan Text, preview and explicit Insert, rather than document scanning”; API: “iOS 18 SDK via Xcode 16+: captureTextFromCamera(_:), UIAction.captureTextFromCamera(responder:identifier:), canPerformAction(_:withSender:), native Live Text interaction with UITextView current selection, hardware, permission and privacy requirements”. Context7 Apple HIG (`/websites/developer_apple_design_human-interface-guidelines`) — “iOS text editor toolbar placement for an icon-only Scan Text action, accessibility labels and touch target for toolbar buttons”; apply the placement and accessibility guidance to the icon-plus-label control from the reference. The external-library best-practice query is not applicable: this uses only the system UIKit action. [Apple's keyboard input session](https://developer.apple.com/videos/play/wwdc2021/10276/?time=307) confirms the dedicated-launcher use case.
