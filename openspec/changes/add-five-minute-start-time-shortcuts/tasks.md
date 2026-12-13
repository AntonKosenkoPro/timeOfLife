## 1. Research and test-first check

- [ ] 1.1 Re-confirm the [ctx7 research bundle and iOS 18 SDK floor](proposal.md#research) on the rebased implementation branch before editing code.
- [ ] 1.2 Record a red simulator check on the current tree: open the running Start Time sheet and assert the two five-minute controls are present, observing failure because those controls have not been added. Record any justified exception and substitute if the check is infeasible.

## 2. Add the shortcuts

- [ ] 2.1 Add `−5` and `+5` next to the sign divider using the shared preset action. Keep the existing confirm flow, wheel range, and timer draft write unchanged.
- [ ] 2.2 Keep all six targets readable and operable in one row when they fit and in grouped rows otherwise. Add directional `L10n` labels for both new actions to all 12 shipped locales and update the localization checks.

## 3. Verify and document

- [ ] 3.1 Re-run the red check and verify both directions, cumulative taps, clamp at now, midnight day switch, dismissal without applying, and applying on Done. Verify all six targets, wheel and Done on a narrow iPhone with default and accessibility text sizes, including VoiceOver labels.
- [ ] 3.2 Update `Design/COMPONENTS.md` and `Design/SCREENS/TimeTracking.md` (including its checklist; remove the stale immediate-apply wording), plus the matching project context or smoke instructions if affected. Re-check Timetracking F4/F13 and Common U4/U5/+2; keep storage and manual entry contracts unchanged.
- [ ] 3.3 Remove temporary omission-only probes, then run strict OpenSpec validation and the repo’s required lint, build, and test suites. Record the results before implementation handoff.
