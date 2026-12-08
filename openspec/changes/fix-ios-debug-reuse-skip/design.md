## Context

`ios.yml` deliberately starts on every PR (#211); the Ubuntu `changes` job decides lane applicability from the full PR diff. Reuse answers whether the applicable Debug lane's inputs were already verified. The speed-up-pr-checks change shipped reuse in report-only mode with a union `CHANGED` accumulator and an `if` on `lint-build-test` that ignores the verdict. Run 48069047250 proves both halves now bite: the verdict is wrong (union) and would not skip even if right (report-only). The report-only gate cross-check (`reuse` + lane success = would-reuse) validated the shape; activation is the outstanding step. Research: ctx7 `/websites/github_en_actions` (merge-ref SHA semantics; attempt-specific jobs API; `always()` + `actions: read` least-privilege pattern). HIG / Apple SDK waived with reason (CI orchestration only).

## Goals / Non-Goals

**Goals:** an openspec-only follow-up to a green PR skips `lint-build-test` before macOS allocation (no queue); a product-code follow-up still runs; any uncertain evidence still runs; the gate stays green-verified in all cases.
**Non-Goals:** exact environment equality via a macOS verdict job; cross-PR/backend reuse; Screenshot PR gating; caching.

## Decisions

1. **Per-candidate outside-allowlist evidence.** Replace the `CHANGED` union string with a `CHANGED_MAP` JSON object (`run_id → outside paths`) built in the `decide` step and passed as `--changed-map`. The selector evaluates each candidate against its own entry, falling back to the legacy `--changed-outside-allowed` union only when the map lacks the entry (transitional). Skipped candidates are not proof and are scanned past without consulting their diff; the first success-proof candidate decides. Rejected: keeping the union (proven wrong by 48069047250) or comparing merge trees instead of head diffs (heads are the available local objects; ancestry is checked separately).
2. **Honor `reuse` on Ubuntu without reintroducing queue.** Keep `debug-decision` on `ubuntu-latest` (seconds, no macOS queue). `lint-build-test` becomes `needs: [changes, debug-decision]` with `if: always() && applicable && (decision != reuse or decision job failed)`. `if` is evaluated before runner allocation, so a `reuse` skip never queues macOS — the stated preference. Environment comparison stays advisory (`strict_env` false, `enforce_in_report_only` false); the 24h TTL, same-PR/same-repo/same-base/ancestor/policy bindings, attempt-specific required-steps check, and newer-failure blocks remain the safety net. Accepted residual: toolchain drift hidden for at most one openspec-only skip; the next product run re-verifies (Xcode pinned via `DEVELOPER_DIR` + assert).
3. **Enforced mode in the selector.** Set `report_only: false` in the versioned policy and delete the `main()` guard that exits 2 when enforced. When `report_only` is false the selector still returns `reuse` with an `unverified` env advisory (Ubuntu has no Xcode) — the workflow honors it per decision 2. `ios-gate` accepts `reuse:skipped` (honored) and keeps `reuse:success` green (transitional in-flight runs); `reuse` + any other lane outcome fails.
4. **Fail-open everywhere.** Empty/missing decision outputs, a failed/skipped `debug-decision`, a lookup error, malformed map JSON, or an unknown decision all run the lane and fail or run per the existing gate logic — never a green skip.

## Per-lane generalization (owner request)

5. **One verdict per lane, same bindings.** `debug-decision` scans prior runs once and builds per-lane candidate lists (by lane job name), a shared lineage (ancestor + debug-policy maps), and per-lane touch maps (incremental files matching the lane's path set). The selector runs once per lane (`--lane`, per-lane `--required-steps`); its `reuse iff touches empty + bindings` predicate is lane-agnostic. Tooling/panels fold their job-definition policy into the touch set (owning workflow in the pattern) and pass an all-true policy map; their required-steps check still gates on the actual prior execution.
6. **Lineage for every lane.** The Debug lane keeps its full provenance; tooling/panels/backend upload a minimal `{merge, base, head}` lane-provenance artifact (same-run Debug artifact as fallback for pre-change runs) so the same-base binding holds per lane. Missing artifacts degrade to advisory under the 24h TTL (never a skip on ambiguity beyond TTL).
7. **Gates check pairs.** Each gate checks one decision:lane pair per lane (`reuse`+skipped honored, `reuse`+success transitional, `run`+success, `not-applicable`+skipped; anything else fails). Backend gets the same shape with its own policy file and step names.

## Risks / Trade-offs

- **Stale-toolchain skip** → 24h TTL + same-base/ancestor/policy gates + pinned Xcode assert on the next full run; openspec-only skips cannot change product behavior.
- **Decision-job outage blocks skips only** → fail-open runs the lane; PRs stay verified, just slower.
- **Transitional runs (old policy, in-flight lanes)** → gate accepts both `reuse:skipped` and `reuse:success`; no ruleset edit needed.

## Migration Plan

Ship selector + workflow + policy + tests + docs together (single change; gate names unchanged). Verify with the recorded repro (`union → run`, `per-candidate → reuse`), the selector unit suite, `actionlint`, and `openspec validate --all --strict`. Roll back by flipping `report_only` back to `true` and restoring the lane's old `needs: [changes]` + unconditional-applicability condition (no ruleset edit).
