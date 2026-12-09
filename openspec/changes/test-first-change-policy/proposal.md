## Why

The compact-timer retirement (#227) turned “no replacement UI” into permanent absence scenarios and a reflection test. Follow-up #232 deleted that test without losing coverage of refresh or layout. Make test-first work the repo-wide default without making obsolete tests, code, or contracts part of the deliverable.

## What Changes

- Require test-driven development (TDD) by default for every change: before implementing, run a meaningful automated check that fails for the expected reason; then make it pass. Reuse an existing failing test when it exercises the right outcome.
- Allow an exception when a meaningful test-first check is infeasible or disproportionately costly. Record why and what verification replaces it. Do not waive the existing bug reproduction requirement or applicable final verification.
- For intentional removal or omission, allow temporary tests during development. Before implementation handoff, delete or narrow any test, fixture, hook, or code that exists solely to prove the omission, then rerun the applicable checks on the final tree. Retain tests of supported behavior and enforceable negative guarantees.
- Keep “no replacement” as a scope boundary by default, not a new inverse requirement. Carry the rule through OpenSpec planning, implementation guidance, the PR evidence checklist, and advisory AI review. Review explicitly checks for leftover absence-only tests and recommends deletion, not a stronger replacement.

## Capabilities

### New Capabilities

- None. This is a repository process change, not a product capability.

### Modified Capabilities

- None. No baseline requirement changes; `.openspec.yaml` sets `skip_specs: true`.

## Impact

- Canonical policy: `docs/project-context.md`, the `AGENTS.md` entrypoint, and `Requirements/FURPS/Common.md` (clarify S3/S5).
- Planning and review: `openspec/config.yaml`, `.github/pull_request_template.md`, `docs/review-process.md`, `.opencode/skills/process-pr/SKILL.md`, and `.opencodereview/rule.json`.
- **Non-goals:** no runtime, API, or data-format change; no new CI gate, coverage-floor change, or review engine upgrade; no rewrite of generated skills or historical artifacts; no sweep of unrelated existing tests.
- **Research:** Context7 `/alibaba/open-code-review` — “OpenCodeReview rule.json all matched rules additive wildcard ** precedence merge_system_rule project rules global prompt and include/exclude file filtering”; cross-checked first-match resolution and file selection against the [v1.12.9 action-tag documentation](https://github.com/alibaba/open-code-review/blob/v1.12.9/pages/src/content/docs/en/review-rules.md). The action tag is not a CLI pin; record the resolved CLI version at apply. HIG and Apple/API research are not applicable: no product UI, SDK, or API work. This process-only proposal uses the repo’s own #227/#232 history for the policy rationale.
