## 1. Research and failing-first evidence

- [ ] 1.1 Rebase the implementation branch onto fresh `origin/main` and reconfirm the Context7 bundle in `design.md` (fit measurement, iOS 18 SDK via Xcode 16+; Dynamic Type/access to overflow; external-dependency waiver).
- [ ] 1.2 Record the current-tree behavior on a short Track viewport with a large category catalog and at an accessibility text size: the internal category scroller, the timer/name/Stop frames, and when outer scrolling activates. Retain the fixture and steps for comparison.
- [ ] 1.3 Before writing production code, run and record a failing regression for the fit/overflow boundary and the reachable picker and stationary Stop contract; use a deterministic layout check and a UI check where practical. If a check is infeasible or disproportionately costly, record why and the substitute evidence.

## 2. Track presentation and navigation

- [ ] 2.1 Measure the full wrapped selector, including creation, and render it as a static inline flow only when it fits. Otherwise render the bounded selected-count launcher. Keep the core frames, safe-area clearance, minimum controls fallback, and Recents behavior intact; cover exact fit and overflow caused only by the creation chip.
- [ ] 2.2 Push the full picker on the Track stack with the existing ordered selector and **Add category**. Preserve live selection through Back and reuse the category editor with return-to-origin behavior. Scope picker actions and late editor callbacks to the originating run/dataset; preserve current Stop, error, notes, and start-edit behavior.
- [ ] 2.3 Add stable accessibility targets and localized picker/summary labels, zero and plural forms in every shipped locale, and existing localization test coverage. Use `Theme` tokens and 44 pt targets. Remove the now-unused running-category viewport code without removing code still used by Recents or entry/planner forms.

## 3. Verification and handoff

- [ ] 3.1 Rerun the recorded repro on the final tree. Check small and roomy layouts, largest Dynamic Type, a long locale, and VoiceOver: empty/fitting/overflow catalogs, all categories and creation reachable, Stop stable through Start/Stop and a catalog-driven mode switch, no tab-bar overlap, and page scroll only when minimum controls require it. Verify Recents and form behavior remain unchanged.
- [ ] 3.2 Verify toggle order, deselect/reselect and zero selection, successful and duplicate/cancel creation, live persistence offline, Stop saving final categories, and preserved linked-planner and Live Activity behavior. Verify a stale picker or editor cannot retag another run or dataset; keep meaningful regression coverage and prune omission-only checks and fixtures.
- [ ] 3.3 Recheck `Requirements/FURPS/Activity_Catalog_and_Categories.md` (F2/F3, F5/U3 and U9), `Timetracking.md`, and `Common.md` (accessibility/localization and S5); reconcile conflicts. Update `Design/COMPONENTS.md` first, then `Design/SCREENS/TimeTracking.md` and its implementation checklist, relevant `Design/DECISIONS.md` entries, and `docs/project-context.md`. Check whether README or run steps need any change; OpenAPI remains untouched unless scope is revisited.
- [ ] 3.4 After pruning and again on the final rebased tree, run strict OpenSpec validation, `git diff --check`, SwiftLint, the warnings-as-errors iOS build and full iOS suite, and the backend format/lint/build/test checks per S5. Record results, including any verification that could not run.
