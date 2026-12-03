## 1. Research and Reproduction

- [x] 1.1 Reconfirm the GitHub Actions ctx7 bundle, REST attempt API, and documented HIG/SDK waivers in `design.md`; record the current runner/Xcode policy and verify how the actual merge checkout SHA is obtained.
- [x] 1.2 Reproduce the current selector with [PR #270 before archive](https://github.com/AntonKosenkoPro/timeOfLife/actions/runs/47084974540) and [after archive](https://github.com/AntonKosenkoPro/timeOfLife/actions/runs/47099440753): directly compare the tested merge trees (`a5f53f07`, `c256d509`), verify the same base parent and only `openspec/` changes, and record the old gate decision and job timings. Make the replay runnable with fixtures before modifying the selector.

## 2. Debug Verification and Result Reuse

- [x] 2.1 Implement and test deterministic snapshot, history, and policy comparison; audit project and stamp-harness inputs so no mutable history or external tool state is assumed equal from the source diff alone.
- [x] 2.2 Bind provenance and attempt-specific execution results to the same PR, repository, tested merge, and policy. Test changed base and head lineage, changes to source/resources/configuration/workflow/pins, stale or mismatched evidence, skipped or reused proof, failed/cancelled/in-progress attempts, forks, and unavailable or malformed API data.
- [x] 2.3 Wire report-only mode and the explicit `ios-gate` outcomes (`run`, `not-applicable`, `reuse`); ensure expected skips and unexpected failures are distinguished, preserve push verification and targeted tools/panels/guard checks, and exercise the full rerun escape hatch.

## 3. Screenshot Verification and Debug Benchmark

- [x] 3.1 Extract the existing Screenshot build and suite into a weekly/manual workflow outside `ios-gate`, preserving simulator isolation, tool pins, test coverage, and build protections. Verify that PRs no longer schedule the heavy lane and that changes to tooling/guards still schedule their existing checks.
- [x] 3.2 Benchmark one simulator build-and-test invocation against the current two-step Debug build on equivalent inputs. Compare compiled targets, the warning gate, discovered test counts/results, queue delay, execution, and macOS minutes. Adopt it only if coverage is equivalent and execution improves; otherwise record the result and retain both steps.

## 4. Verification and Rollout

- [x] 4.1 Run the CI decision tests, Actionlint, strict OpenSpec validation and the repo-required iOS/backend build, lint and test verification in their separate lanes. Recheck S3/S5/S6 in `Requirements/FURPS/Common.md` and update S6, `docs/ci.md`, `docs/project-context.md`, and the screenshot runbook. No UI, API, or release contract changes.
- [x] 4.2 Replay the exact #270 case and the negative cases against the new selector and gate. Record a report-only same-PR follow-up result and an input/failure case using verified run metadata, and compare the old and new queue/execution/gate costs without claiming observed savings from a simulated skip.
- [x] 4.3 Document the activation criteria, how to turn reuse off, and the post-merge manual Screenshot verification smoke check. Default to report-only until the maintainer has checked real decisions; do not make ruleset changes or promise a scheduled run before the workflow is on `main`.
