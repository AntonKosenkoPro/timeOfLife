## Why

On PRs #262, #306, and #311, OpenCode sessions left required work pending without a reliable continuation, or confused an active CI status with progress. The workflow should own the wait and its outcome so the owner no longer has to ask whether to proceed.

## What Changes

- Pilot durable wait records and an independently supervised watcher for `/lifio-pr` mandatory checks, AI review rounds, and required local verification in that workflow. Record the work and its deadline before yielding, and reconcile after missed notifications or an OpenCode restart.
- Use exact PR/head/run/attempt evidence and distinguish real progress, unknown progress, test failure, and timeout. Resume the next eligible step or surface a specific blocker without a human nudge.
- Replace prose-only readiness with a deterministic, HEAD-bound handoff gate. The pilot leaves the GitHub draft-to-ready transition to the owner: a local wrapper around `gh pr ready` cannot enforce an atomic HEAD condition or remove the shared credential's write access. Do not silently restore automated Ready as a fallback.
- Replay the three incident patterns, missed delivery, and restart without touching the historical PRs.

**Non-goals:** No app/relay changes, CI policy relaxation, GitHub credential migration, broad rollout to other agent commands, automatic merge, or changes to the explicit approval required for archive.

## Capabilities

### New Capabilities

- `durable-pr-handoff`: Observable continuation and evidence-gated handoff for `/lifio-pr`.

### Modified Capabilities

- None. This is a new operator-facing workflow contract; no existing product capability changes.

## Impact

- Lifio-owned `.opencode/commands/lifio-pr.md`, `.opencode/skills/process-pr/`, repo-local tooling/tests, and `docs/review-process.md` / `docs/project-context.md`. No product, OpenAPI, or Xcode changes.
- Verified external references: Context7 `/websites/opencode_ai/v2` — “OpenCode V2 session prompt queue inbox accepted delivered durable execution resume automation service restart and persisted scheduled triggers” (local OpenCode v2.3.2); `/github/docs` — “Get a workflow run attempt and jobs, exact HEAD check runs; GraphQL markPullRequestReadyForReview input expected head OID and Pull requests write permissions GitHub App” (public GitHub Actions/checks REST and public GraphQL schema).
- HIG and Apple API research not applicable: tool/workflow-only, no iOS UI or SDK integration.
