# ko machine verification report (prep-only, no Xcode)

- en keys: 316; candidate keys: 316; missing: 0; extra: 0
- empty: 0; key-echo: 0; non-allowlist EN-identical: 0
- Swift-test parity diffs (order-sensitive, expected pre-pilot): 1 ['planner.progressLabel']
  (planner.progressLabel uses valid positional reorder %2$d/%1$d; passes pilot rule, diffs current test)
- Pilot identity/type multiset fails (must be 0): 0
- stringsdict: format key `%#@entries@ · %@` OK; forms=['other'] (other-only OK)
- blind file: 316 items, 0 key leak, no rationale
- over-1.3x flag count (review flag only): 0
- catalog: 316; judge: 316; blind: 316
- shipping untouched: no ios/**/ko.lproj, no project.yml edit (see git status)
