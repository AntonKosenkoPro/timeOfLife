## Why

PR #321 (`ffc4cc73`, backend-only `otp_locale_test.go` on top of green `cbd0cfd7`) re-ran the full `lint-build-test` macOS lane instead of reusing prior proof. Root cause: the `debug-decision` loop scans up to 5 prior runs, and an orphaned pre-rebase head (`9bd3c0bb`, unreachable after rebase, absent from a fresh CI clone) makes `git diff --name-only "$PHEAD" "$HEAD_SHA"` fail, setting the global `LOOKUP_FAILED=true`. The selector short-circuits to `run/lookup-failed` before inspecting the valid newest candidate.

## What Changes

- Skip per-candidate orphans: when `PHEAD` has no local object (`git cat-file -e` fails) or its incremental `git diff` is unavailable, skip that candidate only (`continue` before entry append, no `N` increment, no global flag).
- Keep global fail-open only when the current `HEAD_SHA` is empty or no scannable candidate remains (empty list → `run/no-prior-proof`).
- Apply identically in `.github/workflows/ios.yml` (all three lanes share one loop) and `.github/workflows/backend.yml`.
- Add selector + workflow coverage for the orphan shape (missing newest vs missing middle vs all-orphan).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `pr-check-verification`: per-candidate orphan-skip without global poison; fail-open only when zero scannable candidates remain.

## Impact

- `.github/workflows/ios.yml` (`debug-decision` loop guard + remove per-candidate `LOOKUP_FAILED=true`, keep flag only for empty `HEAD_SHA`), `.github/workflows/backend.yml` (same), `.github/scripts/ios_debug_reuse.py` (no selector change needed — documents orphan-skip contract; `lookup_failed` now means transport/HEAD failure only), `.github/scripts/tests/test_ios_debug_reuse.py` (orphan-skip regression tests), `docs/ci.md` (one-sentence orphan note), `openspec/changes/fix-ios-reuse-orphan-skip/specs/pr-check-verification/spec.md` (delta).
- No product, API, signing, localization, or required-check renames (gate names unchanged).

## Research

- ctx7 `/websites/github_en_actions` — `pull_request GITHUB_SHA merge ref checkout required check` (GITHUB_SHA is the merge commit; checkout tests the merged result) + `list jobs for workflow run attempt run_attempt actions read` (attempt-specific lookup, `actions: read` + `always()` gate pattern). HIG waived: CI-only, no UI surface. Apple API waived: no SDK use, workflow orchestration only.
