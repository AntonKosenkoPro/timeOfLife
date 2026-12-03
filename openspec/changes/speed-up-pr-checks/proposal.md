## Why

The mandatory iOS workflow considers the whole PR on every update. On [PR #270](https://github.com/AntonKosenkoPro/timeOfLife/pull/270), an OpenSpec archive changed no iOS inputs but queued two macOS jobs and took 19m 23s to pass `ios-gate`. The rarely used Screenshot configuration also consumes macOS capacity and can delay ordinary iOS merges even though App Store image capture is local-only.

## What Changes

- Let the required `ios-gate` reuse a recent, verified Debug result from the same PR when the tested merge inputs are identical. Start in report-only mode and enable skips only after validating the decisions against real and negative cases. Missing or uncertain evidence means run the job.
- Keep strict linting, warnings-as-errors build coverage, and the full Debug suite for changed iOS inputs. Benchmark consolidating the generic build and simulator test invocations; change the command sequence only if coverage is preserved and CI is faster.
- Move the heavy Screenshot build and suite to weekly verification on `main` and manual dispatch, not the PR critical path. Keep existing targeted tooling, panel, and isolation guard checks. Capturing and approving App Store images stays local.
- Report whether the iOS job ran, did not apply, or reused a prior success. Track gate wait, job execution, and macOS minutes separately.

## Capabilities

### New Capabilities

- `pr-check-verification`: Required iOS gate behavior, eligibility and evidence for reusing a successful job, and separate Screenshot verification.

### Modified Capabilities

None. `screenshot-capture-workflow` describes local capture and artifact integrity; it is not changing. `release-versioning` and the signed-tag release path are also unchanged.

## Impact

- GitHub Actions iOS workflow, separate Screenshot verification workflow, and a tested CI decision helper. Keep the existing required contexts (`ios-gate`, `backend-gate`, `validate`); no ruleset, backend workflow, or Xcode Cloud changes.
- Update `docs/ci.md`, `docs/project-context.md`, the screenshot runbook, and the S6 CI wording in `Requirements/FURPS/Common.md` to distinguish verified results from jobs that must execute afresh. No product, API, signing, or localization changes.
- **Non-goals:** per-test reachability, deleting tests, cross-PR or backend result reuse, runner migration, and CI image capture.
- **Research:** GitHub Actions `/websites/github_en_actions` — “GitHub Actions pull_request GITHUB_SHA actual merge ref actions checkout required status check always job conditions workflow runs list jobs for run attempt run_attempt permissions actions read” and “GitHub Actions schedule default branch weekly and workflow_dispatch manual workflow default branch ref non required duplicate concurrent workflow cancel in progress.” GitHub.com service docs are rolling; use the [versioned Actions jobs REST API](https://docs.github.com/en/rest/actions/workflow-jobs?apiVersion=2022-11-28#list-jobs-for-a-workflow-run-attempt). HIG and Apple SDK API research are not applicable: no UI or SDK API changes. Validate the build experiment with the runner's selected Xcode version and its CLI help.
