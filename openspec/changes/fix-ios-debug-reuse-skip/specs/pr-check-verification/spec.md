## MODIFIED Requirements

### Requirement: Reuse evidence is evaluated per candidate run

The reuse selector SHALL compare each prior candidate run against its OWN outside-allowlist diff (prior head vs current head, paths outside `openspec/`), not a union accumulated across candidates. A skipped prior lane SHALL be scanned past without its diff blocking a later success. The workflow SHALL build and pass a per-candidate map (`run_id → outside paths`) to the selector.

#### Scenario: Newest proof is openspec-only while older history touched product code
- **WHEN** the newest prior success differs from the current head by `openspec/` files only, and an older scanned candidate differs by product files
- **THEN** the decision is `reuse` citing the newest run
- **AND** the older product diff does not force `run`

### Requirement: Honored reuse skips the Debug lane before macOS allocation

When the reuse decision is `reuse` for an applicable PR, the `lint-build-test` job SHALL be skipped by its `if` condition (evaluated before runner allocation) after waiting on the Ubuntu `debug-decision` job, so no macOS runner is allocated and no macOS queue time accrues. Any decision lookup failure, missing/unknown decision outputs, or `debug-decision` failure SHALL run the lane instead (fail-open). The `ios-gate` SHALL report green for `reuse` + lane `skipped` (honored) and for `reuse` + lane `success` (transitional), and SHALL fail `reuse` + any other lane outcome.

#### Scenario: Docs-only follow-up to a green PR
- **WHEN** a PR with a recent verified Debug success receives an `openspec/`-only update with unchanged base, ancestry, policy, and proof freshness
- **THEN** `lint-build-test` is skipped without queueing a macOS runner
- **AND** `ios-gate` records the reused run and attempt as evidence

#### Scenario: Decision evidence is unavailable
- **WHEN** the reuse lookup fails or the decision output is missing or unknown
- **THEN** `lint-build-test` runs afresh and the gate reflects its outcome

## ADDED Requirements

### Requirement: Every lane reuses independently on path-avoiding pushes

Each lane (`lint-build-test`, `tooling-tests`, `panels-tests`, backend `lint-and-test`) SHALL get its own reuse verdict. A lane SHALL be skipped before runner allocation iff the incremental push touches none of its paths AND a prior green proof on the same PR lineage still covers it (same PR/repo, prior head ancestor-or-equal, same tested-merge base, 24h freshness, prior lane success with its required steps, no newer failed/cancelled/in-progress lane run). The gates SHALL check one decision:lane pair per lane and SHALL fail any unexpected skip.

#### Scenario: Tooling-only follow-up skips the heavy lanes
- **WHEN** a PR with green lanes receives a push touching only `scripts/screenshots/`
- **THEN** `tooling-tests` runs afresh
- **AND** `lint-build-test`, `panels-tests`, and backend `lint-and-test` skip without queueing when their proofs hold
- **AND** both gates stay green citing the reused proofs
