## MODIFIED Requirements

### Requirement: Reuse requires a proven equivalent Debug run

Reuse SHALL be limited to a recent, successfully executed Debug job from the same PR and repository with verified identical inputs on the tested merge snapshots and the same pinned verification policy. An archive-only update to a previously verified iOS PR SHALL be eligible on an unchanged base when evidence is complete. A prior aggregate success, skipped job, or reuse decision MUST NOT create or refresh proof. Changed inputs, a newer unsuccessful or unresolved Debug run, a changed base, a full manual rerun, or stale proof MUST cause applicable verification to run afresh. A prior candidate whose head object is absent locally (orphaned by rebase or force-push, no local object and no incremental diff available) SHALL be skipped as non-proof without blocking older candidates and MUST NOT set a global lookup failure; global fail-open (`run` on lookup failure or no prior proof) applies only when zero scannable candidates remain or the current head itself is unknown. Push and release verification SHALL NOT consume PR results.

#### Scenario: A docs-only follow-up touches no verified input
- **WHEN** a PR with a recent full Debug success receives an OpenSpec-only update and the tested merge's base parent and verification inputs are otherwise unchanged
- **THEN** with reuse enabled, the Debug job does not queue
- **AND** the new `ios-gate` result identifies the prior passing run and attempt as reused evidence

#### Scenario: The preceding job never established success
- **WHEN** a docs-only follow-up arrives after a failed, cancelled, or unresolved applicable Debug run, or prior-run evidence is unavailable
- **THEN** the full Debug job runs instead of reporting reuse

#### Scenario: A relevant non-source input changes
- **WHEN** the current base, dependency state, resource, build configuration, CI workflow, or toolchain policy differs from the verified run
- **THEN** the full Debug job runs even if the latest PR commit contains no Swift changes

#### Scenario: An orphaned prior head does not block reuse
- **WHEN** the newest success-proof candidate is scannable with an empty incremental touch set and an older scanned candidate's head object is absent locally (orphaned by rebase)
- **THEN** the orphan is skipped as non-proof without a global lookup failure
- **AND** the lane reuses the newest verified run without queueing a runner

#### Scenario: All prior candidates are orphans
- **WHEN** every prior candidate head object is absent locally and no scannable success-proof remains
- **THEN** the lane runs afresh (fail-open) and the gate reflects its outcome
