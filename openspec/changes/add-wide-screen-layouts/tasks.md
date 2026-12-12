## 1. Research and test-first gates

- [x] 1.1 Reconfirm the cited Apple platform, HIG, and SwiftUI research in `design.md`, including iOS/iPadOS 18 deployment compatibility and Xcode 27.2 Duo runtime support. Verify current on-device and simulated policies for iPad and both Duo displays; record what the runtime can and cannot prove.
- [x] 1.2 Record a red check on the current tree for the wide Track workflow: Timer and Today cannot be used side by side. Add failing fit and state-transition checks where deterministic (including keyboard or large-type fallback); record any infeasible check and substitute evidence before the fix.
- [x] 1.3 Validate the proposed orientation policy and the smallest usable Timer/Today layout before widening the rest of the app. Exercise the actual keyboard and a collapse with an unsaved edit; if the agreed Duo policy or full Today layout cannot be achieved without new interaction mechanics, bring the evidence back to the owner before proceeding.

## 2. Shared layout and Track

- [x] 2.1 Set orientation declarations in `project.yml` and the unmanaged Debug plist, run `xcodegen generate`, and verify the built app configurations. Validate the full-screen opt-out change on iPad and Duo without changing the phone portrait policy.
- [x] 2.2 Compose Today on the left and the timer on the right. Show the shared done/total count only in the Today pane header when both panes are visible; restore the toolbar control for single-column Track and the existing pushed Today path. Use native chrome, existing theme metrics, and the single live timer and planner state.
- [x] 2.3 Exercise Start on a task, ordinary Stop, and live done/total updates in the pane header; verify one committed entry and one linked completion. Resize to single-column Track and verify the toolbar control returns with the same count and still opens Today. Recheck drafts, staged categories, editor presentation, keyboard behavior, and navigation in both directions across a pane transition.

## 3. Other destinations

- [x] 3.1 Render both Insights lenses from one period snapshot in the wide layout, preserving their existing attribution, bar scales, empty states, and shared scroll. Verify period changes, new commits, and restoration of the compact lens.
- [x] 3.2 Keep History and Profile single-column and readable on wide windows. Verify History row/header alignment in search and while pinned, query retention on resize, and Profile's existing per-tab push and Back behavior.

## 4. Acceptance and documentation

- [x] 4.1 Re-run the wide Track red check on the final build. Verify both landscape directions on iPad and the fully opened Duo; phone and outer-display portrait behavior; iPad narrow-window resizing; Duo fold/unfold; large Dynamic Type, VoiceOver, and keyboard-open fallback. Cover iPadOS 18 and current iPadOS (record limitations), plus keyboard reachability on Welcome/auth and the existing entry/task editors. Attach QA evidence outside git; do not change App Store capture.
- [x] 4.2 Recheck FURPS Common +2 and Timetracking F17 and update the affected device/layout rows, relevant `Design/SCREENS/` checklists, project context, and manual QA guide. Reuse existing localized labels or update all shipped locales and `L10n` if any new copy proves necessary.
- [x] 4.3 Run strict OpenSpec validation, required backend and iOS linters/build/tests, and confirm the final tree has no baseline, data/API, or capture-pipeline changes. Record evidence and remove temporary omission-only checks or probes.

## 5. Profile sheet presentation (owner follow-up: no pushed Profile)

- [x] 5.1 Replace the per-tab Profile push with one shell-level sheet (`isProfilePresented`, own `NavigationStack`, Close + swipe dismiss reusing the sheet-dismiss label). Remove the `.profile` route, `profileWasPopped`, and the per-tab Profile-exit reload; sheet dismiss reloads Track data once.
- [x] 5.2 Update `AppShellViewModelTests` to the sheet contract, keep the probe's frame-stability + two-pane assertions passing, and re-run strict validation, linters, and both suites with no baseline/data/API/capture changes.

## 6. Split-screen dismissal on iPad (owner-reported, resolved: external cause)

Owner repro (physical iPad, branch build): entering Split View is allowed, but iOS dismisses the split a moment later. Resolved 2026-12-12: log capture + owner testing proved the refusing party was the Calendar app, not Lifio.

- [x] 6.1 Confirm the on-device build first: owner confirmed the ejecting build shows `fbc1786` in the Profile footer and the mode is classic Split View (2026-12-12) — a pre-fix build is ruled out.
- [x] 6.2 Capture the dismissal: reproduced on the iPad 13" sim with a filtered `log stream` (Lifio + SpringBoard, 5,310 lines) plus a crash-report baseline/diff. The `SBDragAndDropWorkspaceTransaction` ran to `Root transaction complete`, but SpringBoard never attached a secondary scene — transaction entities held Lifio as primary only, no Calendar scene created, nothing killed, no Lifio crash (`.ips` clean, pid alive throughout), and a follow-up rotation completed normally. Refusal happened at layout negotiation, outside our code.
- [x] 6.3 Rotation stress — dropped, no longer motivated: no app-side resize fault was ever observed (rotation transaction in the captured log completed cleanly).
- [x] 6.4 Root cause (owner-verified 2026-12-12): the Calendar app refuses to tile with ANY app, while Lifio tiles fine with other apps. External cause, no app change. The interim settle-gated `isWide` → `trackPath` reconciliation (`fbc1786`) is reverted — it fixed a hypothesized race the logs disproved, and the branch ships no unverified behavioral edits.
