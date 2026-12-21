## 1. Confirm assumptions and record the failing check

- [x] 1.1 Before coding, fetch and rebase this worktree on `origin/main`. Reconfirm the [Context7 bundle](design.md#research) with the recorded SwiftUI topic, gesture API and HIG queries (iOS 18 SDK via Xcode 16+, max five commands). Record changes or confirm the existing citations and external-service waiver. (Reconfirmed 2026-12-21: up to date on `origin/main`; citations unchanged.)
- [x] 1.2 Run and record a meaningful red check for [adjacent selection](specs/app-shell/spec.md), e.g. a root swipe from Track must select History while the timer keeps running. If automation is infeasible or disproportionate, record the reason and substitute verification before implementation. (Red recorded 2026-12-21: `TabSwipeNavigationTests` failed to build against the missing tracker/neighbor/routing API.)

## 2. Implement and test selection

- [x] 2.1 Add Swift Testing coverage and a pure decision for all four transitions, both boundaries, short, diagonal, vertical-first, reversed and cancelled drags. Pin the [initial thresholds](design.md#2-recognize-intent-locally) at and just below the limits.
- [x] 2.2 Route an accepted release through `AppShellViewModel.selectedTab`. Verify a single publication on success, zero on rejection, preserved paths, and no stale switch after a tab change, layout transition or claimed Live Activity request.
- [ ] 2.3 Add the local recognizer and test eligibility at start and release. Cover hidden bars, pushes and presentations, focus with and without a software keyboard, nonblank search, VoiceOver and Switch Control. Keep the existing reload and link handlers responsible for their effects.
- [ ] 2.4 Wire compact Track and the wide timer pane, History including rows, and both Insights layouts. Exercise empty and populated content. Reserve the planner pane, controls, horizontal scrollers and system edges as described in the [design](design.md#decisions).

## 3. Verify behavior and document the change

- [ ] 3.1 Rerun the red check and targeted AppShell, navigation, Track and entry refresh tests. Compare swipe and tap behavior for return reloads, running timer, Insights period, per-tab paths and cancelled gestures. Record results.
- [ ] 3.2 Run the [swipe scenarios](specs/app-shell/spec.md) on compact and wide simulators or devices, including Duo resize, iOS 18 and a current runtime. Check History pull, menu and search, editor back and sheet dismissal, chip scrolling, Today row actions, reorder and keyboard dismissal. Record devices and outcomes.
- [ ] 3.3 Verify tab activation and exploration with VoiceOver and Switch Control, Reduce Motion, accessibility text sizes and light/dark appearance. Record any device-only gaps explicitly.
- [ ] 3.4 Recheck `Requirements/FURPS/Common.md` U4–U5, S2–S3, S5 and +2. Update `Design/SCREENS/AppShell.md` and its checklist, `Design/INTERACTIONS.md`, `docs/project-context.md` and `docs/manual-testing.md` with the tested behavior.
- [ ] 3.5 Remove temporary probes and omission-only support. On the final tree run strict SwiftLint, warning-free iOS build and full simulator tests; independently run `gofmt -l .`, `go vet ./...`, `golangci-lint run`, `go build ./...` and `go test ./...` in `backend/`. Run `openspec validate --all --strict` and record results.
