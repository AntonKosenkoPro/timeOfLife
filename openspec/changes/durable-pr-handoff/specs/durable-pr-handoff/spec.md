## Purpose

Keep `/lifio-pr` work moving without user nudges and hand off only when the current PR head has verified review evidence.

## ADDED Requirements

### Requirement: Pending work has a recoverable continuation

The opted-in workflow SHALL durably identify each required CI, review, or local verification wait, its owner, deadline and next action before yielding. Completion, failure, and timeout SHALL be reconciled without a user prompt. A missing watcher SHALL produce an explicit blocker rather than a promise to continue. A wakeup is not an acknowledgement that the workflow advanced.

#### Scenario: CI passes after the agent goes idle

- **WHEN** a tracked retry passes while the owning session is idle
- **THEN** the workflow resumes the next eligible phase without human input and does not repeat the retry or review trigger on duplicate delivery

#### Scenario: Notification is lost or OpenCode restarts

- **WHEN** a result is not acknowledged, including across restart
- **THEN** the watcher reconciles from durable state and resumes the same generation or reports a bounded delivery blocker without dropping the pending work

### Requirement: Progress and terminal outcomes are evidence based

The workflow SHALL bind CI and review evidence to the intended head, run and attempt, distinguish queueing from execution, and distinguish observed advancement from unknown progress. It SHALL classify a required verifier by the underlying command or task's result, not a shell wrapper's or session's status. On deadline, it SHALL inspect available evidence and take the bounded retry/triage action or surface a blocker.

#### Scenario: A running check stops making visible progress

- **WHEN** the iOS job is `in_progress` and no advancing test evidence is visible
- **THEN** the workflow does not claim that tests are advancing and automatically investigates at the recorded deadline

#### Scenario: Log wrapper hides a verifier failure

- **WHEN** the shell exits `0` after logging an underlying verifier exit of `65`
- **THEN** the result is not accepted as a pass and the workflow remains in triage or blocked

### Requirement: Handoff is gated on fresh head-bound evidence

The pilot SHALL issue a human-review handoff only after checking that all mandatory gates are green for the current PR head, all review threads are resolved, and the latest review ledger reconciles to the matching run. A missing, ambiguous, or stale result SHALL block handoff. The pilot SHALL leave the GitHub draft-to-ready transition, human review, and merge to the owner; archive still requires explicit human approval.

#### Scenario: A new push invalidates old evidence

- **WHEN** the PR head changes after checks or review began
- **THEN** old evidence cannot authorize a handoff for the new head, and the workflow reconciles the new generation

#### Scenario: All gates pass

- **WHEN** fresh CI and reconciled review evidence satisfy all handoff gates for the current head
- **THEN** the workflow reports the verified head and asks the owner to move the draft into human review without changing the draft flag itself
