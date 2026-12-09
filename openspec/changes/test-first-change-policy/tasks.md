## 1. Establish the baseline

- [ ] 1.1 Rebase on fresh `origin/main`, re-check Common S3/S5 and the bugfix reproduction rule, and reconfirm the process-only scope and Context7 review-rule findings. Record the OpenCodeReview CLI version resolved by CI and verify the corresponding rule and selection behavior.
- [ ] 1.2 Before editing the policy, define a focused check that expects the cleanup instruction on both an existing specialized review path and a fallback path; run it against the current rules and record the expected failure. Prepare disposable before/after review examples with known intent: a retired-feature test that should be deleted, a supported negative guarantee that should remain, and a clean deletion that should not trigger a replacement-test request. Do not commit the sample product tests.

## 2. Implement the policy and review guidance

- [ ] 2.1 Update `docs/project-context.md`, `AGENTS.md`, and `Requirements/FURPS/Common.md`: default to test-first for every change, document infeasibility or disproportionate cost and substitute verification, preserve bugfix reproduction, and remove temporary absence checks before handoff without losing coverage of supported behavior.
- [ ] 2.2 Update `openspec/config.yaml` artifact rules: keep intentional omission in scope/non-goals unless a surviving guarantee warrants a requirement; put the red check or exception before implementation, and put pruning and final verification afterward. Verify the intended guidance appears in CLI artifact instructions; do not rely on ignored operation guidance or edit generated skills.
- [ ] 2.3 Update `.github/pull_request_template.md`, `docs/review-process.md`, and the owned `process-pr` skill: capture test-first evidence or the exception and substitute, check removal cleanup explicitly, and distinguish reviewable diff evidence from chronology or product intent. Document when full-range review is needed for removal handoff.
- [ ] 2.4 Update `.opencodereview/rule.json` to check for absence-only tests and support code on selected paths, preserve specialized and built-in rules, and add narrowly scoped inclusions for owned test sources only where selection probes show gaps. Keep review advisory and the trusted-base rule source unchanged.

## 3. Verify on the final tree

- [ ] 3.1 Rerun the same rule-resolution checks from 1.2 and verify file selection on representative Swift production and tests, Go production and tests, OpenSpec tasks, and repo tooling tests, plus archive/generated exclusions. Record the actual winner, preserved specialized instruction, and any unreviewed paths.
- [ ] 3.2 With the candidate config, run a focused advisory-review smoke on the disposable examples from 1.2. Verify it recommends pruning the obsolete test, does not flag the supported negative guarantee simply for being negative, and does not request a substitute for a clean deletion with no surviving gap. Record results and any unavailable evidence; a normal review using the old base rules does not count.
- [ ] 3.3 Validate review JSON and OpenSpec strictly, review the S3/S5 wording and documentation links, and run required repo checks. Recheck affected validation on the final rebased tree. Confirm the final diff changes no application code, product tests, baseline specs, or CI enforcement, and contains no disposable examples.
