## 1. Research and test-first check

- [x] 1.1 Re-confirm the research in `design.md`: Context7 SwiftUI `/websites/developer_apple_swiftui` (native custom context-menu preview and bounded multiline `Text`, iOS 18 SDK via Xcode 16+) and Apple HIG `/websites/developer_apple_design_human-interface-guidelines` (condensed context-menu previews, same deployment floor). No third-party guidance applies.
- [x] 1.2 Before editing application code, open the context menu on a saved History entry with a known short multiline note and record that the note does not appear in the preview. Prefer an executable visual check; if the system presentation makes it impractical, record why and capture the failing manual check for an identical re-run.

## 2. History preview

- [x] 2.1 Give the existing native context menu a read-only summary and bounded multiline notes preview for the pressed entry when `HistoryCopyActions` deems its notes non-blank. Keep the system's default preview otherwise. Use semantic `Theme` styles and reuse existing localized copy/notes text.
- [x] 2.2 Verify the regular row and search-result layout, copy payloads, VoiceOver actions and label, and tap-to-edit path are unchanged. Keep preview content separate from row and search-result labels; do not introduce new menu actions or clipboard writes.

## 3. Verification and documentation

- [x] 3.1 Re-run the red check as green. Cover distinct rows with the same name, a long multiline note with a later search match, empty and whitespace-only notes, full-text copying, and dismiss-without-copy. Verify the preview and menu with compact and wide layouts, large Dynamic Type, and VoiceOver; keep meaningful regression coverage and no temporary absence checks.
- [x] 3.2 Update the History screen design and checklist (`Design/SCREENS/History.md`) and the History manual smoke checklist; update the component guidance if the shared component contract changes. Re-check FURPS Timetracking F13 and F16, describing the new preview without changing the search contract.
- [x] 3.3 Run the required iOS and backend S5 linters, builds, and test suites, plus `openspec validate --all --strict`; record verification and any manual evidence outside git.

## 4. Context-menu delete and icons

- [x] 4.1 Test-first: record a failing check that **Delete** with confirmation removes the entry through the existing undo path and that every menu item carries its icon; repeat green after implementation with no temporary absence checks.
- [x] 4.2 Implement **Delete** (trash icon, destructive red, confirmation alert naming the entry text, same LocalStore + undo-buffer removal, shared VoiceOver action) and `Label` icons on **Copy name** (`doc.on.doc`) / **Copy notes** (`note.text`); keep preview, copy payloads, row layout, and tap-to-edit unchanged.
- [x] 4.3 Re-verify preview + delete + icons across unfiltered/search, blank notes, offline, compact/wide, large Dynamic Type, and VoiceOver; update `Design/SCREENS/History.md`, the History manual smoke checklist, and FURPS Timetracking F13; run linters, builds, suites, and `openspec validate --all --strict`.
