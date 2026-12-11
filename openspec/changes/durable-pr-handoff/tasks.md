## 1. Research and Reproduce

- [x] 1.1 Reconfirm the Context7 references and version in `design.md`, verify the chosen supervisor and queued OpenCode API on the supported host, and record applicable waivers.
- [x] 1.2 Capture red tests or repeatable baseline traces for #262/#306 missed continuation, #311 nominal `in_progress` with no test progress, and the German verifier's masked `65`. Replay sanitized data against the current workflow; don't modify the historical PRs.

## 2. Durable Waiting

- [x] 2.1 Test and implement the PR-scoped ledger, generation claims, durable trigger intents and deadlines. Cover missing watcher, wrong HEAD/attempt, duplicate events, concurrent claims, and ambiguous trigger acceptance.
- [x] 2.2 Implement an independently supervised reconciler and queued session wakeup adapter. Prove completion and timeout wakeups across idle turns, lost acknowledgement, and service restart without duplicate effects.
- [x] 2.3 Implement exact CI and AI-review evidence collection, including pagination, partial reviews, and generated merge-commit association. Test queue versus execution, unknown progress, retry/failure, and timeout transitions.
- [x] 2.4 Wrap required local verification with a structured, head-bound subprocess result. Prove a missing result or wrapper exit `0` with underlying exit `65` fails closed.

## 3. Handoff and Pilot

- [x] 3.1 Implement and test deterministic readiness for current HEAD, mandatory gates, unresolved threads, and latest-run ledger reconciliation. Negative cases for absent, red, superseded, or ambiguous evidence must leave the pilot draft untouched.
- [x] 3.2 Wire the opt-in `/lifio-pr` path and `process-pr` skill to enroll pending steps before yielding, resume from ledger state, and ask the owner to mark the verified draft ready. Exercise the pilot path without any Ready or merge mutation. Leave generated commands untouched.
- [x] 3.3 Update the review and project-context docs with pilot enrollment, watcher health, evidence, recovery and rollback instructions, and the owner-only Ready boundary. Re-check relevant S5/S6 FURPS rows without changing product requirements.

## 4. Verification

- [x] 4.1 Rerun the exact 1.2 cases without user nudges and check stale HEAD and duplicate wakeup races. Run the tooling tests, affected linters, strict OpenSpec and required repo iteration checks; record actual results.
- [x] 4.2 Run an owner-authorized live pilot in a disposable OpenCode session/test draft: pause the agent, suppress a wakeup, restart the service, and verify recovery on green and safe escalation on failure/timeout. Do not enable by default without evidence.
