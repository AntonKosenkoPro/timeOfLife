# PR Check Verification Specification

## Purpose

Keep mandatory pull request verification accurate for the current merge inputs while avoiding repeated iOS builds and moving App Store screenshot infrastructure off the merge critical path.

## Requirements

### Requirement: The required iOS gate verifies the current PR

The required `ios-gate` SHALL report on every PR update without a workflow-level path filter. An applicable Debug job MUST pass strict linting, warnings-as-errors app and extension build coverage, and the full Debug suite for the current inputs, either afresh or by verified reuse. The gate MUST distinguish fresh execution, not applicable, and verified reuse; an unexplained skip, an unhandled selection error, or a required job failure or cancellation MUST NOT produce a green gate. Existing required backend and OpenSpec checks SHALL remain unchanged.

#### Scenario: An archive-only PR has no applicable iOS inputs
- **WHEN** a PR contains only an OpenSpec archive and has no iOS inputs that require verification
- **THEN** `ios-gate` reports success with Debug verification marked not applicable and no macOS Debug job
- **AND** the required OpenSpec validation still reports independently

#### Scenario: An iOS change has no equivalent passing result
- **WHEN** a PR has applicable iOS changes and changes any Debug input since the last verified run
- **THEN** lint, build, and the full Debug suite run and must pass for the gate to succeed
- **AND** a cancelled or unexpectedly skipped Debug job does not clear the gate

### Requirement: Reuse requires a proven equivalent Debug run

Reuse SHALL be limited to a recent, successfully executed Debug job from the same PR and repository with verified identical inputs on the tested merge snapshots and the same pinned verification policy. An archive-only update to a previously verified iOS PR SHALL be eligible on an unchanged base when evidence is complete. A prior aggregate success, skipped job, or reuse decision MUST NOT create or refresh proof. Changed inputs, a newer unsuccessful or unresolved Debug run, a changed base, a full manual rerun, or missing, stale, or ambiguous proof MUST cause applicable verification to run afresh. Push and release verification SHALL NOT consume PR results.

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

### Requirement: Screenshot configuration verification is independent

The Screenshot build and suite SHALL remain runnable manually and SHALL run on a weekly schedule on `main`. Their status SHALL NOT block ordinary PR merges. The existing path-targeted tooling, panels, and screenshot isolation guards SHALL retain their PR coverage. Actual App Store screenshot capture and human approval SHALL stay local and unchanged.

#### Scenario: A PR changes screenshot-specific code
- **WHEN** a PR changes capture code or configuration
- **THEN** no heavy Screenshot job joins the PR gate
- **AND** any applicable targeted tooling, panels, and isolation guards still run

#### Scenario: An operator validates before a screenshot refresh
- **WHEN** an operator dispatches Screenshot verification for the intended ref, or the weekly default-branch run fires
- **THEN** the Screenshot configuration builds and its tests report a separate result without capturing or approving App Store images
