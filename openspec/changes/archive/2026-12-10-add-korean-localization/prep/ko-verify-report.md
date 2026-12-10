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

## Cleanup (compact canonical)
- Canonical: `prep/ko-catalog.compact.json` (327 lines, ~35KB; keys[i]=[key,en,candidate,context] x316 + plural_other + glossary + validation + resume). Strict re-validated on write.
- Verbose predecessors preserved (not in repo) at `/private/var/folders/8c/pwh55jk140g1shxfnwm7zxf80000gn/T/opencode/ko-prep-verbose-4e151e87/`:
  ko-candidate-catalog.json 14727e3c…, ko-judge-input.json 45247914…, ko-blind-bt-input.json 83d5f984…, prep-ko-draft.md 7e7c7ecb…, ko-verify-report.md 4f5175bd… (sha256 prefixes).
- Blind/judge re-derivable from canonical rows (candidate+context / key+en+candidate+context projections).
