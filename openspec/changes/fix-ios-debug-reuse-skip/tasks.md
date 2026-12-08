## 1. Research and Reproduction

- [x] 1.1 ctx7 bundle: `/websites/github_en_actions` — “pull_request GITHUB_SHA merge ref checkout required check always job conditions” (merge-commit SHA semantics, `always()` gate) + “list jobs for workflow run attempt run_attempt permissions actions read” (attempt-specific lookup, least-privilege `actions: read`). HIG waived (CI-only, no UI surface). Apple API waived (no SDK use, workflow orchestration only).
- [x] 1.2 Reproduce the union bug on the current tree: `python3 /tmp/repro_union_bug.py` → per-candidate `reuse/verified-equivalent-debug` vs union `run/input-change` with the 48069047250 path set. CI evidence: run 48069047250 `debug-decision` logged `decision=run reason=input-change` with 7 duplicated `LocalizationTests`/`LocalStoreTests` paths while `git diff c67fca52..f78e370b --name-only` is `openspec/`-only.

## 2. Selector and Workflow Fix

- [x] 2.1 `ios_debug_reuse.py`: add `--changed-map` (JSON `run_id → outside paths`); `evaluate()` uses the per-candidate entry with fallback to the legacy global list; remove the `report_only=false → exit 2` guard; keep `strict_env` opt-in via `--strict-env`/policy.
- [x] 2.2 `ios.yml` `debug-decision`: build `CHANGED_MAP` per candidate, pass `--changed-map` (keep `--changed-outside-allowed` as fallback), no runner change (stays `ubuntu-latest`).
- [x] 2.3 `ios.yml` `lint-build-test`: `needs: [changes, debug-decision]`, `if: always() && applicable && (debug-decision failed || decision != 'reuse')` so a `reuse` skip never allocates/queues a macOS runner.
- [x] 2.4 `ios.yml` `ios-gate`: accept `reuse:skipped` as honored reuse (keep `reuse:success` green for transitional runs); fail `reuse` + any other lane outcome.
- [x] 2.5 `.github/ios-debug-policy.json`: `report_only: false` (activation); environment stays advisory with 24h TTL.

## 3. Tests, Docs, Verification

- [x] 3.1 Selector tests: per-candidate regression (newest openspec-only reuses despite older product diffs; skipped candidates scanned past without their diff blocking); enforced-mode CLI no longer exits 2; existing suite still green (`python3 .github/scripts/tests/test_ios_debug_reuse.py`, `test_record_provenance.py`).
- [x] 3.2 Workflow lint + spec gate: `actionlint` (via `.github/actionlint.yaml` if available, else `actionlint` binary), `openspec validate --all --strict`.
- [x] 3.3 Docs: update `docs/ci.md` (per-candidate evidence, honored reuse with no macOS queue, advisory env + 24h TTL, rollback = flip `report_only` + restore lane condition).
- [x] 3.4 Re-run the identical repro (`python3 /tmp/repro_union_bug.py` semantics via the new `--changed-map` path) and confirm the 48069047250 shape now decides `reuse`; re-check `Requirements/FURPS/Common.md` S6 rows.

## 4. Per-lane incremental reuse (owner request)

- [x] 4.1 Selector: `--lane` (evidence) + `--required-steps` (per-lane override); `record_provenance.py --minimal` run-identity mode.
- [x] 4.2 `ios.yml`: per-lane candidates/touch-maps/verdicts in `debug-decision`; all three lanes gated on their own verdict + lane-provenance uploads; `ios-gate` per-lane pair checks.
- [x] 4.3 `backend.yml`: new `backend-reuse-policy.json`, `debug-decision` job, lane condition + provenance, `backend-gate` pair check.
- [x] 4.4 Tests: lane/steps-override unit checks (compact); `actionlint`, `openspec validate --all --strict`; docs (`docs/ci.md`) + spec delta.
