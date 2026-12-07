---
model: opencode-go/muse-spark-1.3-contributor#xhigh
description: "Implement tasks from an OpenSpec change (Lifio-owned wrapper; survives openspec update)"
---

> Model routing: runs on `opencode-go/muse-spark-1.3-contributor#xhigh`.
> Implement directly in this session — all code edits, repros, and test/verify runs happen here.
> Do not spawn a `lifio-implementer` subagent for apply (implementer delegation is retired for this command; `lifio-implementer` remains available for `/lifio-pr`).

> Proposal PR already exists: `/lifio-propose` opened a draft proposal PR on `opsx/<change-name>`. Work in the same worktree/branch (`timeOfLife.wt/<change-name>`, `git worktree list` to confirm), push implementation commits there, and reuse the open PR (`gh pr view` must resolve) — do NOT `gh pr create` a second PR. Do NOT trigger `/review` or `gh pr ready`; CI greening + AI review stay in `/lifio-pr`. End-of-turn report prints the reused `PR: <url> (draft)` and points to `/lifio-pr` next.

Load the `openspec-apply-change` skill (`.opencode/skills/openspec-apply-change/SKILL.md`) via the skill tool and follow it end to end.

$ARGUMENTS
