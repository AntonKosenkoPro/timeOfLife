---
model: opencode-go/muse-spark-1.3-contributor#xhigh
description: "Process a PR to human-review-ready (Lifio-owned wrapper; survives openspec update)"
---

> Model routing: runs on `opencode-go/muse-spark-1.3-contributor#xhigh`.

> Proposal PR reuse (overrides the skill's create-first reading of Step 1): `/lifio-propose` already opened the draft PR, so expect `gh pr view` to resolve — reuse it (verify base `main`; drop the ` (proposal)` title suffix; refill `.github/pull_request_template.md` truthfully for the implemented tree, checking only verified S5/non-negotiables boxes). `gh pr create` runs only as fallback when no open PR exists for the branch.

Load the `process-pr` skill (`.opencode/skills/process-pr/SKILL.md`) via the skill tool and follow it end to end.

> Durable pilot (opt-in, `LIFIO_PR_DURABLE=1`): enroll each CI/review/verify wait in
> `scripts/pr_handoff/` before yielding (ledger outside the checkout, deadline +
> next action), resume only from reconciled head-bound evidence, and report the
> verified head for the owner to mark ready — the pilot never runs `gh pr ready`
> itself. See `openspec/changes/durable-pr-handoff/` and `docs/review-process.md`.

$ARGUMENTS
