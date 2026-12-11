## Context

The current `process-pr` skill defines wait budgets and a three-part readiness gate, but the agent owns the loop. The investigation found both lost continuation (#262/#306) and false confidence in nominal `in_progress` (#311). The German pilot also demonstrated that a successful shell wrapper does not establish a successful test.

## Goals / Non-Goals

- Pilot on explicitly opted-in `/lifio-pr` sessions; keep mandatory checks, review bounds, attribution, and owner-only approval/archive/merge policy intact.
- Make waiting survive the agent turn and OpenCode service restarts; neither a live model turn nor a prompt from the owner is the scheduler.
- Produce a fresh readiness decision tied to the exact reviewed head. Do not attempt to turn a repository prompt, shell wrapper, or GitHub draft bit into an access-control boundary.

## Decisions

### Persist before yielding

Keep a small local ledger outside the checkout, with owner-only access, atomic updates, and one writer/lease per repository + PR. Key work by repository, PR, head, phase, generation; keep owner session/worktree, exact external job identity (or a bounded discovery intent), attempt, retry count, next action, timestamps, deadlines, and outcome. Don't persist secrets, prompts, arbitrary commands, or raw logs there. PR mutation triggers get an intent before submission; if trigger acceptance is ambiguous, reconcile against external evidence or block explicitly instead of repeating `/review`.

A bounded, periodic local reconciler supervised independently of OpenCode is the clock. It discovers pending work from disk on startup and sends a small, typed continuation to the owning session after a current observation. Use the documented OpenCode V2 queued session-prompt API; treat admission only as delivery, not as advancement. A continuation must claim the live generation and acknowledge a real transition or specific blocker; if that does not happen, reconcile and redeliver on a bounded policy. Duplicate wakeups, manual restarts, and a crash between admission and acknowledgement must not start a second review or retry. A missing/unreachable watcher fails enrollment, not silently into agent-only waiting. No completion guarantee while the host is offline; overdue work is reconciled on return.

### Distinguish progress from status

Bind Actions reads to the current PR head and exact workflow run/attempt, using PR/check-suite association when GitHub reports a generated merge commit. Resolve AI-review identity via the trigger and the PR-head advisory check/review markers; do not use the default-branch `issue_comment` run's SHA or comment timestamps as proof of the covered PR head. Preserve existing pagination, partial-run accounting, and thread reconciliation. Missing or ambiguous evidence never counts as success.

Track queue time separately from execution and use last meaningful progress where available. `in_progress`, lack of live logs, and retry counters do not prove advancement. At the persisted deadline, refresh status and available diagnostic evidence, then apply existing bounded retry/triage policy or report an actionable blocker. A verifier reports the underlying subprocess exit and outcome, not the status of log capture or its parent turn. Missing/invalid verifier evidence fails closed.

### Separate verified handoff from the GitHub draft flag

The pilot's gate is a deterministic check over freshly fetched evidence: expected mandatory `backend-gate`, `ios-gate`, and `validate` for the current PR head; no unresolved review threads across all rounds; a latest-round ledger reconciled against the correctly identified review result. Bind the resulting handoff report to that head and suppress stale or superseded results on read/delivery. Preserve the step-7 handoff comment and agent attribution, but do not call `gh pr ready` from the pilot. Ask the owner to mark the validated draft ready and do the human review.

An agent with the current shared GitHub credential could bypass any local Ready wrapper. Also, the published `MarkPullRequestReadyForReviewInput` has no expected-head field, so a separate head read cannot make that mutation atomic. An automated draft flip would be a separate decision requiring a trusted write boundary and a proven race policy. A bare draft flag is never the pilot's readiness evidence.

### External references

- Context7 `/websites/opencode_ai/v2` — “OpenCode V2 session prompt queue inbox accepted delivered durable execution resume automation service restart and persisted scheduled triggers”; installed OpenCode v2.3.2 and live `session.prompt` operation summary verified, with restart/duplicate coverage required during implementation.
- Context7 `/github/docs` — “Get a workflow run attempt and jobs, exact HEAD check runs; GraphQL markPullRequestReadyForReview input expected head OID and Pull requests write permissions GitHub App”; public REST Actions/checks operations and the public [`MarkPullRequestReadyForReviewInput` schema](https://docs.github.com/en/graphql/reference/input-objects#markpullrequestreadyforreviewinput).
- HIG/Apple SDK queries waived: no user-facing app UI or Swift/Apple SDK change. Verify the chosen local supervision interface before implementing that adapter.

## Risks / Trade-offs

- **Agent or server does not process a wakeup** → independent reconciliation, bounded redelivery, visible blocker if exhausted; do not equate transport acceptance with execution.
- **Overlapping sessions, rerun attempts, or head changes** → one generation per PR, compare-and-set state transitions, and fresh evidence before effects. Old generations may be inspected but cannot advance or attest to a current head.
- **Insufficient visibility into a live runner** → report progress unknown, retain a deadline, and fetch available evidence at the next diagnostic transition. Don't claim a confirmed stall solely from inactivity.
- **Pilot adds an owner click** → make it the existing human-review entry point, not a ping to get automation moving. Retain the existing workflow for non-participants during rollout and make the distinction explicit.

## Migration Plan

Land the reducer, adapters, and replay tests before wiring the pilot. Run a dry-run against saved, sanitized evidence, then an explicitly authorized test session/draft with synthetic success, failure, missing notification, and OpenCode restart. Enable the pilot per invocation only after restart recovery is demonstrated. Roll back by disabling enrollment and stopping its watcher after outstanding records are explicitly cancelled or handed over; do not silently discard pending work or promote a draft.
