## 1. Research and test-first gate

- [x] 1.1 Re-confirm the recorded Context7 topic and API queries (UIKit, iOS 18 SDK via Xcode 16+) and HIG query in [proposal.md](proposal.md), along with [Apple's keyboard input session](https://developer.apple.com/videos/play/wwdc2021/10276/?time=307). No third-party library or service is involved. Verify the supported system action, responder availability check, and marked-text lifecycle before implementation.
- [x] 1.2 Before writing product code, record a failing current-tree acceptance check for the visible notes shortcut on a supported iPhone. Automate the committed-vs-provisional draft behavior where practical. If device automation cannot drive native scanning, record why and the manual red/green acceptance steps plus the simulated input coverage that will supplement them.

## 2. Shared notes input

- [x] 2.1 Give only `NotesEditorPage` an owned multiline responder and a single leading icon-plus-label accessory invoking the system Scan Text action directly. Gate the accessory on focus, editability and responder availability; preserve the existing focus, scrolling, placeholder, counter and navigation chrome. Verify VoiceOver, Dynamic Type and all twelve locales for any app-owned copy.
- [x] 2.2 Route committed text through the existing draft binding only. Preserve caret/selection and normal typing, paste and Undo. Keep provisional or late scan text out of the draft, counter and Track dirty state; preserve over-limit, discard and write-back paths.

## 3. Verification and docs

- [ ] 3.1 Re-run the red check and record physical iPhone evidence for first-use behavior, one-tap launch, insertion at a caret and over a selection in nonempty notes, cancellation after a preview, Undo, and the over-limit save gate. Verify ordinary typing and pasting with the shortcut unavailable and no shortcut when the editor input is disabled.
  Evidence 2026-12-14 (owner device, real camera): one-tap launch confirmed — Scan Text accessory above the keyboard opens the native scanner ("Find nearby text to insert", viewfinder brackets, blue Insert, X dismiss); recognized text ("gardenia pure") inserted at the caret with the counter live. Cancel-after-preview, Undo, over-limit gate, unavailable/disabled states still pending.
- [ ] 3.2 Verify the shared placement and existing ✓/X behavior in Log Time, History entry editing, Today task create/edit, Track running notes and post-stop review. Check that Stop during a scan preview ignores the preview while preserving prior unconfirmed edits; if Insert happened before Stop, verify that it follows the existing review/discard flow without changing the saved end time. Check editor focus and layout with larger text and across available compact/wide layouts.
- [x] 3.3 Update `Design/COMPONENTS.md`, affected screen descriptions/checklists, `docs/project-context.md` and `docs/manual-testing.md` as appropriate. Re-check relevant `Requirements/FURPS/` usability, entry notes and Track/Live Activity rows. Confirm there is no OpenAPI/data model change.
- [x] 3.4 Prune temporary scaffolding, record final results for repo-required backend linters/tests, strict SwiftLint, warning-free iOS build and test suite, and `openspec validate --all --strict`. Keep any device evidence out of git; update the draft PR after verification.
