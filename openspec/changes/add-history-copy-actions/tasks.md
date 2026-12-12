## 1. Research and test-first check

- [ ] 1.1 Reconfirm the [Context7 topic/HIG, SwiftUI, and UIKit research](design.md#research) and the iOS/iPadOS 18 floor before implementing.
- [ ] 1.2 On the current tree, record a failing current-behavior check: long-press a saved row in a disposable local dataset and expect **Copy name**. Use an automated UI check where feasible; if the system menu or clipboard cannot be asserted reliably, record the limitation and a repeatable simulator/device substitute before implementing.

## 2. History row actions

- [ ] 2.1 Add the native copy-only menu at the History row, with the exact selected field written to the system clipboard only on command. Reuse the existing non-blank notes rule and keep tap-to-edit, search presentation, and row geometry unchanged.
- [ ] 2.2 Localize both commands through `L10n` in all shipped locales and verify them with `LocalizationTests`. Make both available through VoiceOver when applicable without changing the existing row label or default action.

## 3. Verification and documentation

- [ ] 3.1 Rerun the red check and verify exact case-sensitive names, full multiline notes from a shortened search excerpt, hidden notes action for empty or whitespace-only notes, and no clipboard write on dismissal. Use synthetic data with more than one row to check that commands act on the pressed row.
- [ ] 3.2 Smoke-test compact and regular widths, VoiceOver, offline copy, preserved search query, tap-to-edit, scrolling, pull-to-refresh, and the existing absence of swipe actions. Keep surviving regression tests and prune any temporary absence-only scaffolding before the final verification; keep binary evidence out of git.
- [ ] 3.3 Reconcile Timetracking F13/F16 and Common U4/U5; update the History design and implementation checklist, project context, roadmap wording, and manual testing guide. Leave the API and baseline specs untouched during apply.
- [ ] 3.4 Run strict OpenSpec validation, required iOS and backend linters/builds/test suites, and record final evidence on the implementation tree.
