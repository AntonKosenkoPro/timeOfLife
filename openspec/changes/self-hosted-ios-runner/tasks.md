## 1. Reconfirm Research and Prerequisites

- [x] 1.1 1.1 Research bundle refreshed 2026-12-14 (ctx7 /openai/tart + 2 docs; Tart 2.43.0 / runner v2.339.0 supersede proposal pins — review at image prep; Softnet 0.26.0 + SwiftLint 0.65.1 unchanged; XcodeGen now 2.49.1; IPv6-bypass canary load-bearing); design.md Research section updated; HIG/native-API waivers recorded.
- [x] 1.2 Rebased onto fresh `origin/main` (80e924f4 onto d0deb801) with `openspec validate --all --strict` 42/42 green; rechecked Common S1/S3/S5/S6 and unchanged +2/S4/product rows; diff is planning-artifacts-only, so stale `migrate-ios-ci-to-xcode-cloud` deletion tasks are untouched and not part of this change.
- [ ] 1.3 Obtain explicit owner approval for external setup (private repository, dedicated local CI account, credential permissions, Tart/Softnet/helper installation, and image storage); confirm applicable Apple/Tart/Softnet licensing and available capacity before any such action.

## 2. Versioned Image and Credential-Free Feasibility

- [x] 2.1 2.1 Added infra/self-hosted-runner/ image-recipe.sh (fail-closed, dry-run default, pins read from repo sources) + lock.schema.json + lock.example.json (real repo-verified pins; Apple inputs owner-provided, never downloaded); tests/test_image_recipe.sh 24/24 green.
- [x] 2.2 2.2 Added prepare-image.sh (owned names, 40 GiB reserve, journal reconciliation, dry-run default, no base overwrite); covered by 24/24 green recipe tests.
- [x] 2.3 2.3 Implemented explicit Softnet default-deny policy + no-sharing boot config + credential-free canary gates in run-session.sh (canary-before-JIT, hard refusal, no NAT fallback), covered by fake-harness tests; LIVE canary proof blocked on owner setup (see 6.2).
- [ ] 2.4 Build and validate the stopped golden image: exact version assertions, no identities/credentials/workspace residue, available pinned simulator, real serial unsigned build/test smoke, and font/Pillow availability; record image identity, resource use, and complete lock only after success.

## 3. Private Manual Pilot Workflow

- [x] 3.1 3.1 Added infra/self-hosted-runner/pilot-workflow.yml (private-repo template outside .github/workflows/; owner-only dispatch; 40-hex SHA + unique label; read-only token; no secrets/triggers).
- [x] 3.2 3.2 Added preflight.sh (SHA/control-revision/repo/actor validation as data) + guest HEAD-equals-SHA checkout verification in pilot-workflow.yml (persist-credentials false).
- [x] 3.3 3.3 Added guest-verify.sh (pin asserts before generate; xcodegen; swiftlint; stamp harness; Debug + Screenshot builds/tests by owned sim UDID; panels/tooling/deny-install suites) with per-step parity comments to ios.yml + screenshot-verify.yml.
- [x] 3.4 3.4 Added parity/untouched-surface checks in tests/test_lifecycle.sh + test_safety.sh (public ios.yml/filters/gates/Cloud/backend/product files untouched assertions green).
- [ ] 3.5 After setup approval, create or confirm the owner-only private pilot repository, install the pinned reviewed template on its trusted default branch, and verify visibility/access/workflow hash before use; do not register any runner in public Lifio.

## 4. Single-Job Host Lifecycle

- [x] 4.1 4.1 Implemented Keychain-only credential lookup + explicit run-ID metadata checks + fail-closed visibility/actor/control-revision validation in run-session.sh (fakes-tested; no broad gh inheritance).
- [x] 4.2 4.2 Implemented atomic lock + journal + stopped-base clone + bounded boot/SSH + isolation preflight + JIT config + one-job start with unique names/labels in run-session.sh (fakes-tested).
- [x] 4.3 4.3 Implemented monitor loop (assignment/idle/session deadlines), signal traps, bounded sanitized diagnostics (no mounts/symlink traversal/untrusted extraction) in run-session.sh (fakes-tested).
- [x] 4.4 4.4 Implemented idempotent teardown + --reconcile for kill/reboot, stale-registration removal, absence verification, fail-loud cleanup errors in run-session.sh (fakes-tested).

## 5. Automated Failure and Safety Tests

- [x] 5.1 5.1 Added tests/test_lifecycle.sh (22 checks: order, exactly-one-job, redaction, immutable inputs, wrong-repo/actor/revision rejection, unexpected assignment) — 0 failures.
- [x] 5.2 5.2 Covered in tests/test_lifecycle.sh + test_safety.sh (clone/boot/JIT/SSH failure, pin drift, low disk, policy failure, timeouts, cancellation, stale registration, journal recovery, no NAT fallback) — 0 failures.
- [x] 5.3 5.3 Added tests/test_safety.sh (31 checks: unowned resources, path/symlink rejection, log caps, base-mutation refusal, sentinel residue, no credential-bearing data in locks/journal/git) — 0 failures.
- [x] 5.4 5.4 Ran all new suites green (24+22+31 checks, 0 failures); sh -n clean; pilot-workflow.yml parses as YAML; broken-guest-check loud-failure exercised via fakes.

## 6. Live Pilot Acceptance

- [ ] 6.1 With owner-approved setup and reviewed SHA, run two consecutive complete green private dispatches on new VM clones/JIT registrations; record private run IDs, Lifio checkout SHA, template/image IDs, all suite results, and cleanup receipts.
- [ ] 6.2 Prove a sentinel written outside job A's workspace is absent in job B, the stopped base is unchanged, guest host/LAN canaries fail as intended, no host mount/credential/signing identity is exposed, and both run registrations/disks are removed.
- [ ] 6.3 Exercise live cancellation and an injected bounded timeout/driver interruption, reconcile only owned resources, and prove the next session can run cleanly; label hard-crash missing diagnostics honestly.
- [ ] 6.4 Pair results with actual GitHub-hosted checks on the same checkout SHA; record tool/runtime/architecture/font differences, cold VM boot/build/test/teardown time, peak disk/RAM, and availability limits without asserting unmeasured savings or replacing required checks.

## 7. Documentation and Handoff

- [x] 7.1 7.1 Added docs/ci.md pilot subsection + infra/self-hosted-runner/RUNBOOK.md (setup approvals, dispatch, deadlines, recovery, retention, rollback); public CI text otherwise unchanged.
- [x] 7.2 7.2 Added pilot pointers to README.md doc table + docs/project-context.md CI paragraph; hosted checks, local-only capture, Cloud-only archives, OpenAPI/design/locales explicitly retained.
- [x] 7.3 Backend + iOS verification run on separate parallel agents: gofmt empty, go vet clean, go test ./... green (13 pkgs), golangci-lint 0 issues; xcodegen generate clean, swiftlint --strict 0 violations (337 files), xcodebuild test SUCCEEDED (1645 passed, 12 skipped); new infra suites 24+22+31 checks 0 failures. Live pilot acceptance (6.x) owner-blocked, not ticked.
- [ ] 7.4 Rebase again before PR handoff, rerun affected validation, run `openspec validate --all --strict`, and update this same proposal PR with evidence and truthful checklists; stop for human review, with no automatic production switch, merge, or archive.
