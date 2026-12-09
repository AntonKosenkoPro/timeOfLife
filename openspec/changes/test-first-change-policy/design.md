## Context

See `proposal.md` for the #227/#232 precedent. The existing bugfix rule already requires current-tree reproduction and verification after the fix; S3 protects coverage, and S5 favors minimal code. None of those distinguishes a temporary development test from a test of a requirement that still ships.

## Goals / Non-Goals

- Give planners, implementers, and reviewers the same decision rule: name the observable outcome the check protects, and say whether that outcome survives the change.
- Leave product contracts, CI gates, review privileges, and generated OpenSpec skills unchanged. Do not equate advisory AI review with proof that tests ran.

## Decisions

### D1. Test first unless there is a specific reason not to

Plan a red check before the first implementation edit. Run a focused automated check for the expected failure on the current tree, make the smallest change that passes it, and verify afterward. An existing failing check counts; a failure from unrelated setup, tooling, or fixture errors does not. A compile failure can count when it directly demonstrates the missing supported interface. Record the check and failure/pass evidence in the change or PR; no need to keep a red commit.

If test-first verification is infeasible or costs disproportionately more than the risk warrants, record the specific reason and the substitute before proceeding. Examples: existing suites green before and after a behavior-preserving refactor; a reproducible device observation when a device-only behavior cannot be automated economically; validation and a rendered review for docs-only edits. A TDD exception does not waive current-tree reproduction for bugfixes or the applicable lint, build, and suite requirements. This is preferable to forcing a red test for unchanged behavior or accepting a blanket “not testable.”

### D2. Red → green → prune for intentional removals

Use temporary absence checks when they make development easier. At implementation completion, before requesting stage-1 review, remove those tests and any supporting fixture, snapshot, test seam, stub, or unreachable branch that serves only the omission. Remove obsolete pre-existing tests on the same basis; if a mixed test also covers a retained guarantee, keep that part. Confirm obsolete references are gone where useful, run the applicable suites on the pruned tree, and record the result. A test does not need to be retained to prove it was run before cleanup.

At proposal time, remove the old contract rather than invent its inverse. Record “no replacement” as scope and use one-time visual or structural verification when useful. Keep durable coverage for current externally observable guarantees, including negative outcomes such as sign-out preserving data, malformed input being rejected, and an explicitly supported compatibility input being ignored. If a surviving outcome is already covered, reuse that coverage rather than duplicate it. Do not classify a test by the presence of `not` in its assertion.

### D3. Put the rule where each decision is made

Make `docs/project-context.md` authoritative; use a short pointer and the default in `AGENTS.md`. Clarify S3/S5's coverage and minimality language in `Requirements/FURPS/Common.md`. Use supported OpenSpec artifact rules to put test-first verification or its exception before implementation, and pruning plus final verification afterward. In the PR template, ask for a compact test-first evidence or exception entry and an explicit cleanup outcome for intentional omissions. Proposal-only drafts leave implementation evidence pending. Update the owned `process-pr` skill and review runbook so triage asks whether a cited test protects an in-scope guarantee before changing it.

### D4. Check cleanup in the actual advisory AI review

In `.opencodereview/rule.json`, give every existing path rule the short shared cleanup instruction and put a catch-all last for other selected files. First match wins, so a catch-all alone misses paths with bespoke rules; placing it first would shadow them. Keep language/system rule merging and existing protections. Use targeted `include` patterns for repository-owned test sources that would otherwise be filtered out if selection probes show gaps; do not broadly include fixtures, generated output, or archives. Preserve the trusted-base rule source; do not load PR-supplied prompt configuration into the CI action.

Instruct the reviewer to explicitly check for absence-only assertions and supporting code in the reviewed diff. When the evidence is clear, cite the affected line and recommend deletion or narrowing. Recommend adding or restoring durable coverage only when the reviewer can name a current guarantee and show a coverage gap. If omission intent or test-first history is not visible, do not infer it from the diff. The PR checklist and triage check red/green evidence or the exception; a file-scoped AI review cannot certify chronology, deleted-file coverage, or paths it did not review. For a removal PR, ensure a full-range review under the applicable rules before human handoff if only narrower checkpoint coverage exists.

Research: Context7 `/alibaba/open-code-review`, query in `proposal.md`; corroborated by the [v1.12.9 tagged rule docs](https://github.com/alibaba/open-code-review/blob/v1.12.9/pages/src/content/docs/en/review-rules.md) and [action definition](https://github.com/alibaba/open-code-review/blob/v1.12.9/action.yml). Verify with the actual CLI version used by CI. The action checks out a trusted base, so prove a changed rule locally with the candidate config; do not claim that a normal review of this change is already enforcing its unmerged rule.

## Risks / Trade-offs

- Agents could write disposable tests just to check the TDD box → require a meaningful observable failure or a justified exception, not a new test file on every PR.
- Review could remove valid negative tests or demand unnecessary replacements → validate the rule with contrasting examples: retired property-name assertion, promised data preservation, and duplicate coverage of a retained behavior.
- Selection and first-match precedence can leave gaps → verify effective rules and actual file selection, record the limits, and retain human review of intent and evidence.

## Migration Plan

Apply the docs, planning guidance, and reviewer instructions in one change; use the rule prospectively as PRs are implemented or updated. Do not rewrite archived plans or bulk-delete existing tests. Roll back by reverting the documents and rule changes together.
