## Why

Run `48069047250` (PR #306, German localization) queued the full `lint-build-test` macOS lane for 18m 10s even though its head (`f78e370b`) differs from the prior green head (`c67fca52`) by `openspec/` files only. Two defects combine:

1. **Union `CHANGED` bug** — `debug-decision` accumulates outside-allowlist paths as a UNION across up to 5 prior candidates and feeds the union to the selector. Older product diffs (`LocalizationTests.swift`, `LocalStoreTests.swift` from earlier heads) pollute the verdict, so the newest openspec-only candidate reports `run/input-change` instead of `reuse`. CI log evidence: `decision=run reason=input-change` with 7 duplicated paths while `git diff PHEAD..HEAD` is `openspec/`-only. Local repro: `python3 /tmp/repro_union_bug.py` (per-candidate → `reuse`, union → `run`).
2. **Report-only never skips** — `lint-build-test` ignores the `reuse` verdict by design (`report_only: true`), so even a correct `reuse` still queues macOS. The lane must wait on the fast Ubuntu verdict and skip before runner allocation.

## What Changes

- Compute the outside-allowlist diff **per candidate** (`run_id → paths` JSON map) and evaluate each candidate against its own diff; drop the union accumulator.
- Honor `reuse`: `lint-build-test` gains `needs: [changes, debug-decision]` and skips when the decision is `reuse`, so a skipped lane never allocates a macOS runner and never queues. Fail-open: any decision lookup failure, missing outputs, or `debug-decision` failure runs the lane.
- Generalize to every lane (per-lane-incremental-reuse, owner request): `tooling-tests`, `panels-tests`, and backend `lint-and-test` each get their own verdict from the same Ubuntu decision job. Each lane reuses iff the push avoids ITS paths (touch sets mirror the full-PR `changes` sets, plus the owning workflow for tooling/panels) AND the shared lineage/proof bindings hold (same PR/repo, prior head ancestor, same base via minimal lane-provenance artifacts, 24h freshness, prior lane success with its required steps, no newer lane failure). A `reuse` verdict skips before runner allocation; the gates check one decision:lane pair per lane.
- Keep the verdict on Ubuntu (fast, no queue). Environment stays advisory (`enforce_in_report_only: false`) with the 24h proof TTL as the freshness guard; provenance artifacts continue to be recorded for observability. Rationale: the lane pins Xcode 27.2 via `DEVELOPER_DIR` + assert, and the next product-code run re-verifies the toolchain; delaying toolchain-drift detection by one openspec-only skip is accepted.
- Flip `.github/ios-debug-policy.json` to `report_only: false` and remove the selector guard that exits 2 on enforced mode. `ios-gate` accepts `reuse:skipped` as green (keeps `reuse:success` green for in-flight transitional runs).
- Update `docs/ci.md`, unit tests, and the `pr-check-verification` delta spec. No product, API, signing, localization, or ruleset changes (gate names unchanged).

## Capabilities

### Modified Capabilities

- `pr-check-verification`: per-candidate reuse evidence; `reuse` skips the Debug lane before macOS allocation; gate distinguishes honored reuse (`reuse` + skipped) from fresh execution.

## Impact

- `.github/workflows/ios.yml` (`debug-decision` per-candidate map + new CLI flag, `lint-build-test` needs/condition, `ios-gate` reuse:skipped branch), `.github/scripts/ios_debug_reuse.py` (per-candidate `--changed-map`, enforced-mode support), `.github/scripts/tests/test_ios_debug_reuse.py` (union regression + activation tests), `.github/ios-debug-policy.json` + new `.github/backend-reuse-policy.json` (`report_only: false`), `.github/scripts/record_provenance.py` (`--minimal` mode), `docs/ci.md`.
- No Xcode Cloud, release, or required-check renames (gate names unchanged).

## Non-goals

- Moving `debug-decision` to macOS for exact env equality (rejected: it would reintroduce the macOS queue the fix removes).
- Cross-PR result reuse, per-test reachability, Screenshot PR gating, runner migration, CI image capture.

## Research

- ctx7 `/websites/github_en_actions` — “pull_request GITHUB_SHA merge ref checkout required check” (GITHUB_SHA is the merge commit; checkout tests the merged result) and “list jobs for workflow run attempt run_attempt permissions actions read” (attempt-specific job lookup, `actions: read` + `always()` gate pattern). HIG waived: CI-only, no UI surface. Apple API waived: no SDK use, workflow orchestration only.
