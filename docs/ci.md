# CI Pipeline Guide

GitHub Actions carries the mandatory PR checks (Requirements S6); Xcode Cloud is archive-only (TestFlight distribution + signed-dSYM symbolication). Rationale: PR-frequency Cloud builds burned the 25h/month free quota (Oct 2026: 24h 9m used, 137 builds), so iOS verification moved back to allowance-bound GitHub `macos-15` runners.

- **GitHub Actions** — `backend.yml` (Go), `ios.yml` (iOS: xcodegen, SwiftLint, warnings-as-errors Debug build, full Debug suite + honored reuse decision that skips the lane without macOS queue), `screenshot-verify.yml` (Screenshot-config build + suite, weekly on `main` + manual dispatch, never a PR check), `backend-release.yml` (pinned backend images on `backend/*` tags), `openspec.yml` (spec gate), advisory `ai-review.yml`
- **Xcode Cloud** — tag workflows only (`internal/*` + `release/*` tags: Archive → TestFlight upload, with `ci_post_xcodebuild.sh` uploading the signed archive's dSYMs to Sentry staging + release; see below). No PR/push verification runs on Cloud (quota).

Workflows and their scope (`ios.yml` carries the iOS PR lint/build/test bar with unfiltered `pull_request` + path-filtered `push`-to-`main` triggers; the tag-triggered Cloud Archive covers the signed Release build + TestFlight upload):

- **`backend.yml`** — Go: gofmt, go vet, golangci-lint, race tests, OpenAPI contract gate, coverage gate, deploy
- **`ios.yml`** — iOS: unfiltered `pull_request` + path-filtered `push`-to-`main`; `changes` (in-workflow ubuntu path detection) → `debug-decision` (Ubuntu reuse verdict `run`/`not-applicable`/`reuse` with per-candidate evidence) → `lint-build-test` (skipped before macOS allocation on `reuse`) (xcodegen via `xcodegen generate`, SwiftLint `lint --strict`, warnings-as-errors Debug build + full Debug suite, then a best-effort `debug-provenance` record) plus parallel `tooling-tests` (ubuntu) and `panels-tests` (macOS, font-identical), same `changes` gates, warnings-as-errors per-target (`SWIFT_TREAT_WARNINGS_AS_ERRORS`/`GCC_TREAT_WARNINGS_AS_ERRORS` — the Analyse bar, no separate analyzer step). The heavy Screenshot build + suite moved to `screenshot-verify.yml` (weekly + manual dispatch, outside `ios-gate`). dSYMs for shipped builds come from Cloud's signed tag archives (`ci_post_xcodebuild.sh`), not from CI.

## Required gates (ruleset)

Path-filtered workflows report nothing on non-matching PRs, and GitHub leaves those required checks Pending forever (observed: PR #211 blocked with only `validate` reporting). So neither workflow is path-filtered on `pull_request` anymore — instead each has an in-workflow ubuntu `changes` job (`git diff --name-only base...HEAD`, fail-closed to true) gating its lane job, plus an always-run gate job (`ios-gate` / `backend-gate`, `if: always()`) that passes iff the lane ∈ {success, skipped}. The ruleset requires the **gates**, never the lanes: a docs-only PR gets both gates green in seconds with both lanes skipped; a matching PR must pass its lane. Cost of a non-matching PR: two ubuntu jobs, seconds. Detection failures resolve to running the lane (minutes, never a silent skip).
- **`screenshot-verify.yml`** — Screenshot configuration verification outside the PR path: weekly off-hour schedule on `main` (Monday 04:23 UTC) + `workflow_dispatch` for the intended ref. Same simulator isolation, pinned xcodegen install, warnings-as-errors protections, and full Screenshot suite as the old in-PR lane; status never blocks merges. The schedule/dispatch listing takes effect only once the workflow exists on `main`. Targeted guards that CAN block PRs stay in `ios.yml`: `tooling-tests` (runner suites + deny-screenshot install guard) and `panels-tests` (panel suites on macOS) with their existing path conditions.
- **`openspec.yml`** — spec-integrity gate: `openspec validate --all --strict` (CLI pinned 1.8.0) on every PR and push to `main`

## Per-lane incremental result reuse (honored; `*-reuse-policy.json` v1, `report_only: false`)

Every lane has its own verdict from the same Ubuntu decision job: `lint-build-test`, `tooling-tests`, `panels-tests` (iOS), `lint-and-test` (backend). A lane reuses iff the push avoids ITS paths — touch sets mirror the full-PR `changes` sets (tooling/panels/backend also include their owning workflow so a job-definition edit re-runs them) — AND the shared lineage/proof bindings hold: same PR/repo, prior head ancestor-or-equal of the current head, same tested-merge base (via full `debug-provenance` for the Debug lane and minimal `lane-provenance` `{merge, base, head}` artifacts for the rest, same-run Debug artifact as fallback), prior lane success with its required steps, no newer failed/cancelled/in-progress lane run, 24h freshness. A `reuse` verdict skips the lane before runner allocation (no queue); fail-open runs it. Each gate checks one decision:lane pair per lane.

## Debug result reuse (honored; `ios-debug-policy.json` v1, `report_only: false`)

`debug-decision` answers whether the applicable Debug lane's inputs were already verified: same PR + same repo (forks never reuse), same tested-merge base, prior PR head ancestor-or-equal of the current head, no non-`openspec/` tree differences, same reviewed policy (workflow, selector, pins, stamp harness — `.github/ios-debug-policy.json`), a successful attempt-specific lane execution (every required build/test step green) within 24h, and no newer failed/cancelled/in-progress applicable run. A newer manual rerun (`run_attempt > 1`) always forces fresh verification; push/release verification never consumes PR results. Missing or ambiguous evidence means `run` (fail-open); only an internal selector error fails the gate. The lane records a `debug-provenance` artifact (tested merge, snapshot/policy hashes, observed Xcode + simulator runtime) so later decisions can verify the environment; `debug-decision` observes the current runner with the same mechanism (`record_provenance.py --print-env`, null fields on tool-less runners) and passes it as `--current-env` (missing/unparseable degrades to unverified, never a skip or a gate failure). Pre-artifact runs are unverified by construction (observed: the macos-15 pool served two image builds within 67 min on #270). The verdict stays on Ubuntu (seconds, no macOS queue) so the current Xcode/simulator observation is null and reuse is honored with an unverified-env advisory under the 24h TTL; the lane pins Xcode 27.2 (`DEVELOPER_DIR` + assert) and the next product-code run re-verifies the toolchain. Evidence is per candidate (`run_id → outside paths` via `--changed-map`); a union across candidates was the 48069047250 bug (older `LocalizationTests`/`LocalStoreTests` diffs blocked an openspec-only follow-up) and is removed. An orphan `PHEAD` (prior head object absent from the fresh clone after a rebase/force-push, incremental diff unavailable) skips that candidate only — never a global lookup failure; fail-open `run` applies only when zero scannable candidates remain or the current head is unknown (PR #321 shape). `ios-gate` accepts `reuse` + lane `skipped` (honored, no macOS allocation) and `reuse` + lane `success` (transitional in-flight), and fails `reuse` + any other lane outcome. Unit tests (`test_ios_debug_reuse.py`, `test_record_provenance.py`), the #270 replay (`replay_270.py`), and fixtures live under `.github/scripts/`; the exact #270 follow-up replays to `reuse` with an unverified-env advisory (and to `run` under strict env).

### Activation (honored since fix-ios-debug-reuse-skip) and rollback

Reuse is honored: an openspec-only follow-up to a green PR skips `lint-build-test` before macOS allocation (no queue). Activated after the 48069047250 repro (union `run/input-change` vs per-candidate `reuse`) plus the selector unit suite. Roll back by flipping `report_only` back to `true` in `.github/ios-debug-policy.json` and restoring the lane's old `needs: [changes]` + unconditional applicability condition in `ios.yml` (no ruleset edit); if Screenshot must block again, restore its old PR lane separately. Before any capture session, dispatch `screenshot-verify` for the intended ref (or check the latest weekly run) as a smoke check — capture itself stays local via the `lifio-local-screenshots` skill.

## Xcode Cloud — tag archives only

| Setting | Value |
|---|---|
| Workflow | Tag workflow in App Store Connect (UI-managed; `ci_scripts/` + this doc are the reviewed source of truth) |
| Start conditions | Tag Changes (`v*` pattern only). The former `iOS PR Checks` workflow (Pull Request Changes + Branch Changes on `main`) is disabled — no PR/push verification runs on Cloud |
| Scheme / config | `TimeOfLife`, Release, Archive action with signing (team `7923U48U87`); Debug simulator builds never run on Cloud |
| Post-clone | `ios/TimeOfLife/ci_scripts/ci_post_clone.sh` — brew-install `xcodegen`, fail-closed `XCODEGEN_PIN` assert, `xcodegen generate` (fires `postGenCommand normalize-system-capabilities.py`), `.xcodeproj` existence check |
| Pre-build | `ios/TimeOfLife/ci_scripts/ci_pre_xcodebuild.sh` — brew-install `swiftlint`, fail-closed `SWIFTLINT_PIN` assert, `swiftlint lint --strict` backstop on the archive path (near-zero cost: tags build from lint-green `main`). Resolves the project dir via the `.swiftlint.yml` marker (Test VMs replay the script from clone-root, not its repo location) |
| Post-build | `ios/TimeOfLife/ci_scripts/ci_post_xcodebuild.sh` — Sentry dSYM upload from Cloud's own signed archive (`$CI_ARCHIVE_PATH/dSYMs`, the exact binary TestFlight ships) to the staging + release projects via `sentry-cli debug-files upload`. Per project skips with a warning when its secrets are absent; upload failures warn but never fail the archive |
| Logs | App Store Connect build page; link the build in the release notes when reporting archive failures |

### Xcode Cloud shared secret env vars (Sentry; tag workflow)

Set in App Store Connect as shared secret env vars on the tag workflow (same names as the former GitHub secrets, so the skip-logic reads the same). All five are optional: any absence skips gracefully with a warning, never a failure.

| Variable | Value | Secret? |
|---|---|---|
| `SENTRY_AUTH_TOKEN` | token with Project write (debug files), consumed by `ci_post_xcodebuild.sh` | yes — absent = upload skips with a warning |
| `SENTRY_ORG` | org slug | yes — absent = upload skips with a warning |
| `SENTRY_PROJECT_STAGING` | staging project slug | yes — absent = staging upload skips |
| `SENTRY_PROJECT_RELEASE` | release project slug | yes — absent = release upload skips |
| `SENTRY_DSN` | iOS DSN (value migrated from the former `SENTRY_IOS_DSN` GitHub secret) | yes — flows into the built Info.plist via the `SENTRY_DSN = $(SENTRY_DSN)` xcconfig self-reference; absent = archived binary ships with the SDK disabled |

Toolchain pins (bump together with the local toolchain; version-skew failures are fixed by pinning, never by relaxing `--strict` or per-target warnings-as-errors):

| Tool | Pinned | Local (2026-10-12) |
|---|---|---|
| `xcodegen` | `2.49.1` (`XCODEGEN_PIN` in `ci_post_clone.sh`) + zip SHA256 `85a9fc41…30f63b` (`XCODEGEN_ZIP_SHA256` in `ios.yml`) | 2.49.1 |
| `swiftlint` | `0.65.1` (`SWIFTLINT_PIN` in `ci_pre_xcodebuild.sh`) + pkg SHA256 `3fb02028…000e02d0` (`SWIFTLINT_PKG_SHA256` in `ios.yml`) | 0.65.1 |
| Xcode (Cloud selection) | nearest 27.x | 27.0 (27A266a) |

> **Bump rule:** pin + digest move together. The digests live in `ios.yml` (a digest cannot be reviewed from the repo alone — verify with `shasum -a 256` after downloading from the release page); bumping a pin without its digest fails the install step at `shasum -c` with an explicit "update the digest" message.

Cloud usage is metered in App Store Connect (Users and Access → Xcode Cloud tab; per-app tab; CSV export). The account holds 25 compute-hours/mo free — archive-only (a few tag builds/month) fits comfortably; the Oct 2026 PR-frequency setup (137 builds / 33h 31m) burned 97% of quota and motivated this move back to GitHub runners. GitHub `macos-15` runners bill at 10× minutes — the `ios/**` path filters (backend-only PRs run nothing iOS-side) are the cost control.

Plus the **advisory, on-demand** stage-1 AI review (`ai-review.yml`, OpenCodeReview on OpenCode Go's `deepseek-v4.1-flash`; trigger: comment `/review` on a PR) — see `docs/review-process.md`; it posts review comments but never blocks.

## Releases — manual signed tags

The owner's signed tag push is the single release act — no bot writes to `main`, and tags never move. (The `release.yml` bump workflow was retired in `manual-tag-releases`; tags are the release act.) Tags are GPG-signed (`-s`), created only on `main`, and never moved or deleted. Tag grammar:

| Tag | Who cuts | What triggers | Where it ships |
|---|---|---|---|
| `internal/vM.m.p[.n]` | owner only (you-only ruleset) | Cloud "iOS Internal Release": Archive | TestFlight Internal (dogfood) |
| `release/vM.m.p[.n]` | owner only (you-only ruleset) | Cloud "iOS Public Release": Archive | TestFlight External / App Store |
| `backend/vM.m.p` | owner only (you-only ruleset) | `backend-release.yml` tag build + push (no `paths:` filter — tag-only pushes carry no commits to match) | GHCR pinned image `backend-<tag>` (pinned only; `:latest` advances on main pushes alone); `/health` reports the tag + short SHA |

The optional fourth-dot sequence (`.n`) re-uploads under the same marketing version without moving a tag: the bare tag is the base (N=0) and explicit re-uploads start at `.1`, so the first re-upload of `internal/v0.3.0` is `internal/v0.3.0.1` — highest sequence wins deterministically. Explicit `.0` is rejected; equal sequences abort as ambiguous. `project.yml` keeps a checked-in dev dummy (e.g. `0.0.0-dev`) so local/simulator builds compile; it never ships — the Cloud stamp parses the tag into `MARKETING_VERSION` / build (channel-banded `(N*2+chanbit)*STRIDE+RUN`: internal and public are separate Cloud workflows with independent run counters, so the public half-band always orders above internal for one marketing line as long as tags are cut dogfood-first) / `CHANNEL`, stamps every target in lockstep after `xcodegen generate`, and fails the archive on skew. Profile shows the channel: internal builds render `v0.2.8 (abc1234) • Internal`, public builds keep `v0.3.0 (e4f5a6b)`, local builds read the dummy.

You-only tag rulesets guard the three namespaces with the owner as the sole bypass actor, so even a compromised workflow cannot cut a release. Branch protection on `main` is untouched.

> **Signature enforcement.** GitHub has no native tag-signature rule, so signatures are enforced at both consumption gates, fail-closed: `backend-release.yml` runs `git verify-tag` before building, and `ci_post_clone.sh` verifies before stamping (unsigned, lightweight, wrong-key, or non-OpenPGP tags publish/archive nothing). Both gates read the trust-anchor public key from fetched `origin/main` (`git show origin/main:.github/release-signing-key.pub`) — never from the tag checkout, which is what is being verified and cannot vouch for its own key. Backend relies on the checkout's `fetch-depth: 0` for a current `origin/main` (the same ref the ancestor guard uses); iOS reads it after the script's retried explicit `git fetch --tags origin refs/heads/main:refs/remotes/origin/main` (fully-qualified, never forced — a rewound main is rejected, never applied: intentional fail-closed, since forcing would permit anchor downgrade). **Rotation = normal PR** replacing the file: after rotation, tags signed with the retired key fail closed against the current anchor — verify history against the archived prior public key. Scripts pinned at old tags predate the guard and cannot be retrofitted; the first NEW signed tag cut after this merge exercises the enforcement. `TAG_OVERRIDE` / `STAMP_SIGNING_KEY` are honored only when their presence guards pass off-Cloud: a Cloud build carrying either fails closed on `CI_XCODE_CLOUD` presence guards (`${var+x}` — set-but-empty still rejected); a set-but-empty `STAMP_SIGNING_KEY` is refused explicitly on the local path too, and the anchor must be an ASCII-armored PGP PUBLIC KEY BLOCK — the guard requires the exact first line (LF-only) before import and gpg validates the remainder; binary or marker-embedded non-armor is refused, binary-key support waived, not broadened. Verification keyrings are temporary: backend uses ephemeral `$RUNNER_TEMP/gnupg-verify`; iOS uses a `mktemp` dir with trap cleanup (scoped `gpg-agent` kill via `--homedir`, INT→130/TERM→143 traps armed before creation) restoring `GNUPGHOME`. After this PR merges, cut NEW tags at the merged commit — never move, delete, or re-cut an existing tag.

Research (2026-10-29, ctx7): library `/git/htmldocs` (`Git` / `verify-tag signed tags`); docs queries `git verify-tag signed tags` + `gpg signature verification with imported public key`. Trust-anchor read (round 1): library `/git/htmldocs` docs query `git fetch remote-tracking branches update and git show revision colon path file contents` (`git show <rev>:<path>` reads a file at a revision without checkout; plain `git fetch origin` updates remote-tracking branches under the default refspec — the script itself names `refs/heads/main` explicitly). Round-2 waiver corrected (round 3): the fail-closed-at-import rationale is withdrawn — the enforced contract is the explicit pre-import first-line armor guard (script), not import behavior. Backend sanitizer (round 3): library `/websites/github_en_actions` docs queries `workflow commands escape percent carriage return line feed annotation data` + `escape data percent 25 carriage return 0D line feed 0A workflow commands` + `issueCommand escapeData unescape stop-commands token masking` (tested: sanitizer escapes percent, folds CRLF, removes controls; hostile-payload annotation verified — no claim beyond tested runner behavior). Backend gate (`backend-release.yml` tag/event binding): library `/git/htmldocs` docs query `git verify-tag signed tag verification exit status`; library `/websites/github_en_actions` docs query `github.sha for push tag event annotated tag object vs commit`; library `/websites/gnupg` docs query `gpg batch mode import public key exit status failure`. iOS gate (`ci_post_clone.sh` + harness): library `/git/htmldocs` docs query `git verify-tag exit status for unsigned and lightweight tags, gpg.program and gpg.format config`; library `/websites/gnupg` docs query `ephemeral GNUPGHOME batch key generation without passphrase and public key import for verification`; library `/websites/developer_apple_xcode` docs queries `Xcode Cloud build environment variables list` + `CI_XCODE_CLOUD CI_WORKFLOW environment variable Xcode Cloud`. HIG N/A — docs/shell-only diff, no UI. Apple-SDK query N/A — Git CLI + GnuPG only, no Apple API.

Runbook:

- **Typo → no build (fail-closed, by design).** A mistyped tag matches no workflow and builds nothing. If nothing builds: check the tag spelling against the grammar table above, then check the Cloud build list (iOS) or the Actions runs (backend).
- **Signing-key loss blocks all releases by design.** Keep the signing key in two places from day one. If it is lost: generate a new key, cut the next release with the new key and verify THAT tag with `git tag -v` (a recent tag signed with the old key will not verify against the new key — verify old tags against the archived old public key). Existing tag signatures persist in the tag objects — never move or re-cut an old tag; cut a new tag instead.
- **Rollback is revert-forward.** iOS: never move a tag — `git revert` the offending commit and cut a new tag through the internal channel first (installed apps can't downgrade; App Store Connect retains every build; halt a phased rollout while verifying). Backend: dispatch `backend.yml` **from `main`** with `environment: backend-prod` (or `stage`), `image_tag: backend-vX.Y.Z`, **and `skip_checks: true`** — lint/test and the source rebuild are skipped so a rollback never blocks on the red tree it escapes; the VM pulls the pinned image instead. Rollback dispatches run in their own concurrency group, and concurrent access to the VM directory itself is serialized by flock in the deploy script (a contender waits 600s, then fails loudly). Never hand-edit deploy-managed files on the VM.

GH environments: `backend-prod` exists (wait timer + main-only branch policy); `testflight-internal` / `testflight-public` with a wait timer are Phase 3 (approval gate + deployment timeline). Until then Cloud status is reconciled manually.

> **Owner action — populate `backend-prod` secrets.** Push-to-main deploys target `backend-prod`, whose environment secrets are currently empty: every deploy fails loudly at the `DB_PASSWORD:?` preflight until they are copied. In GitHub → Settings → Environments → `backend-prod` → Environment secrets, duplicate every deploy secret from `stage` (`DATABASE_URL`, `DB_PASSWORD`, `JWT_SECRET`, `REFRESH_RECOVERY_KEYS`, `ACCOUNT_STATUS_SECRET`, `APPLE_*`, `AWS_*`, `SENTRY_DSN`, `VM_HOST`, `VM_SSH_KEY`, `VM_USER`, `HC_PING_URL`, `GRAFANA_CLOUD_OTLP_KEY`) plus the vars (`AWS_REGION`, `EMAIL_BACKEND`, `SES_FROM`, `APPLE_JWKS_URL`, `TRUSTED_PROXIES`, `OTEL_ENABLED`, `OTEL_EXPORTER_OTLP_ENDPOINT`, `GRAFANA_CLOUD_OTLP_ENDPOINT`). The deploy script additionally refuses to run prod on an empty `DATABASE_URL` (VM-local fallback is stage-only) so a half-populated environment fails closed, never silently repointed.

Cloud tag-workflow names are pinned — the stamp script maps `CI_WORKFLOW` to the release channel, and same-commit promotion (`internal/vX` + `release/vX`) depends on these exact names: **"iOS Internal Release"** cuts internal, **"iOS Public Release"** cuts public. Keep them in sync with `ci_post_clone.sh` if they ever change.

## New-target checklist (extensions, widgets, watch apps)

Adding an Xcode target with its own `info.properties` versions or `Info.plist` (e.g. the `LifioLiveActivities` widget extension, which broke the `0.2.1` release with a duplicate-key guard failure) MUST update the pipelines in the same PR:

1. **Stamp script + `project.yml` lockstep** — keep the target's `CFBundleShortVersionString`/`CFBundleVersion` in `project.yml` equal to the app's (App Store rejects skewed bundles) and add the target to the version-stamp list in `ci_post_clone.sh` (the single source of truth — the build-time unanimity assert fails the archive on skew). A target with a *generated* plist (`GENERATE_INFOPLIST_FILE: YES`, e.g. the `LifioLiveActivityCore` framework) has no plist to stamp — wire `MARKETING_VERSION`/`CURRENT_PROJECT_VERSION` build settings instead (missing keys fail App Store validation with ITMS-90057). Debug (`Info-Debug.plist`, unmanaged) stays pinned — stamping never touches it.
2. **Scheme coverage on both providers** — confirm the `TimeOfLife` scheme builds/tests cover the new target: the `ios.yml` `lint-build-test` job builds the same scheme (gaps weaken every PR) and the tag-triggered Cloud Archive ships it (gaps weaken releases); the stamp-list wiring in item 1 runs Cloud-side. No per-target dSYM wiring is needed — `ci_post_xcodebuild.sh` uploads the whole Cloud archive's dSYMs.
3. **Path filters** — if the target introduces a new top-level directory, extend the `on:` path filters of every affected GitHub workflow AND the Cloud workflow's file filters so PRs touching it still trigger CI.

## Stages (`backend.yml`)

| Stage | Trigger | What runs |
|---|---|---|
| `lint-and-test` | Backend PR + backend push to `main` + manual dispatch | gofmt, vet, golangci-lint, `go test ./... -race -coverprofile`, store parity against an isolated PostgreSQL 15 service, coverage gate (floor 45%, ratchets up) |
| `deploy` | Backend push to `main` + manual dispatch | requires `lint-and-test` green; builds/pushes the image and deploys to the selected environment |

The OpenAPI contract gate runs inside `go test ./...` (`internal/contract/openapi_test.go`) — a spec/handler drift fails every PR automatically.

## Running CI locally

The Makefile exposes the CI checks plus optional local diagnostics:

```bash
cd backend
make lint          # gofmt + vet + golangci-lint  (matches CI lint stage)
make test:race     # go test ./... -race          (matches CI test step)
make test:pg       # Optional PostgreSQL parity    (needs Docker; not currently a CI job)
make test:cover    # coverage + per-function report
```

## App Store screenshots (local-only; CI capture retired by owner decision —
slow, unreliable, expensive)

Local session-based capture pipeline (baseline `screenshot-capture-workflow`, archived from change `optimize-app-screenshot-workflow`,
run via the `lifio-local-screenshots` skill, one simulator at a time):
early input validation → one verified arm64 Screenshot build (tar + digest
manifest, Xcode 27.1 / iOS 27.0) → one owned simulator per selected device
(created/booted/installed/captured/shutdown/deleted in turn; shared sims
never touched), locales sequential single pass with pinned + real-time
hold-open sessions (argent describe-backed consent grant, island long-press)
→ per-locale `shots/<device>/<locale>` → genuine registration (observation
gate deleted — owner visual check governs) → finalize → panels matrix
(`<locale>/<device>`) + ZIP. Non-English/iPad runs require the paired
`--approval` + `--retained-dir` flags (hash-bound against the retained
`approval-pilot27-r2.json`) unless the local bypass is honestly logged
(`LIFIO_CAPTURE_CI=1` → `ci_approval_bypass:true` — technical gate, never
owner approval); 20 minutes is aspirational, not a hard gate (owner accepts
~22min vs 70+): acceptance requires successful downloadable output with
truthful status (8.3/9.5/9.6 proven at local scope 2026-11-05 — 15/15
complete, 69 panels; tasks 8.1/8.2 retired — cancelled, not run; old CI runs
failed, no fabricated acceptance; 6.x, 7.x + 8.5 done — no CI runtime claim,
by design. Panels device art is official Apple PNG assets (source identity
pinned in tasks 10.1; Figma live fetch retired; delivery OWNER-DECIDED:
private versioned release `AntonKosenkoPro/lifio-design-assets`,
`apple-bezels-v2` current — manifest + asset hashes verified; `APPLE_BEZELS_TOKEN`
for local `gh release download` (value never read); no public redistribution).
Operator runbook: `docs/screenshot-capture.md`.

## Secrets checklist

Required secrets — GitHub Actions secrets (repo Settings → Secrets and variables → Actions) plus Xcode Cloud shared secret env vars (App Store Connect; the Sentry rows below):

| Secret | Used by | Required |
|---|---|---|
| `OPENCODE_GO_API_KEY` | ai-review (stage-1 review, OpenCode Go) | ✅ |
| `VM_HOST` | deploy | ✅ |
| `VM_USER` | deploy | ✅ |
| `VM_SSH_KEY` | deploy | ✅ |
| `DB_PASSWORD` | deploy | ✅ |
| `JWT_SECRET` | deploy | ✅ (≥32 bytes) |
| `AWS_ACCESS_KEY_ID` | deploy (EMAIL_BACKEND=ses) | only when SES |
| `AWS_SECRET_ACCESS_KEY` | deploy (EMAIL_BACKEND=ses) | only when SES |
| `APPLE_CLIENT_ID` | deploy (optional feature) | only when Apple enabled |
| `SENTRY_AUTH_TOKEN` | Xcode Cloud shared secret env (`ci_post_xcodebuild.sh` dSYM upload auth) | only when Sentry wired; absent = upload skips with a warning |
| `SENTRY_ORG` | Xcode Cloud shared secret env (Sentry org slug) | only when Sentry wired; absent = upload skips with a warning |
| `SENTRY_PROJECT_STAGING` | Xcode Cloud shared secret env (staging project slug) | only when Sentry wired; absent = staging upload skips |
| `SENTRY_PROJECT_RELEASE` | Xcode Cloud shared secret env (release project slug) | only when Sentry wired; absent = release upload skips |
| `SENTRY_DSN` | Xcode Cloud shared secret env, threaded into the Cloud archive (the former `SENTRY_IOS_DSN` GitHub secret died with the removed `workflow_call` block) + backend deploy (rendered into VM `.env`) | only when Sentry wired; absent = shipped binary ships with reporting off |
| `HC_PING_URL` | backend deploy (installs the every-minute dead-man's-switch cron pinger) | only when Healthchecks wired; absent = install skips with a warning |
| `FIGMA_API_KEY` | RETIRED — panels path migrates to official Apple PNG device art (§10); no Figma runtime fetch, no new Figma dependency (historical panels runs used it; old failures stand as recorded) | no (retired) |
| `APPLE_BEZELS_TOKEN` (main-chosen name) | local driver panels render (private release asset download from `AntonKosenkoPro/lifio-design-assets`; fine-grained read-only Contents on the asset repo ONLY — normal public-repo `GITHUB_TOKEN` cannot cross repos, no token copied from broad local `gh auth`) | local `gh release download` use (value never read) |

Non-secret variables: `EMAIL_BACKEND`, `AWS_REGION`, `SES_FROM` (set as repository variables).

## Troubleshooting

- **PostgreSQL behavior needs verification** — run `make test:pg` locally after starting PostgreSQL; parity is not currently a CI job.
- **Coverage gate fails** — total coverage dropped below the floor; add/keep tests. Raise the floor in `backend.yml` as coverage grows.
- **Workflow not triggering** — `push` runs keep their `on:` path filters (`backend/**`, `ios/**`); `pull_request` is unfiltered by design so the gates always report — lane path selection happens in the `changes` job.
- **Cloud build fails on version assert** (`expected XCODEGEN_PIN/SWIFTLINT_PIN`) — Homebrew drifted: confirm the new version locally (`xcodegen generate` diff clean + `swiftlint lint --strict` green), then bump the pin in `ci_scripts/` and the pin table above in the same PR.
- **Cloud post-clone fails on tag fetch** — `ci_post_clone.sh` fetches `--tags origin` with retries, then aborts; an unreachable origin fails every Cloud action using the script (including tag-less Test builds), not just archives. Check App Store Connect's repo connection before re-running.
- **PR stuck on Pending checks** — a required check that never reports means its workflow was path-skipped: the fix is the gate model above (require `ios-gate`/`backend-gate`, never the lanes). If gates are required and still pend, the gate job itself failed to run — check the workflow run list, not the paths.
- **GitHub `ios` check missing on a PR** — the lane runs only when the PR diff touches `ios/**` (in-workflow filter); the `ios-gate` check must report on every PR regardless. Ruleset must require `ios-gate` (Settings → Rulesets → `main protection`), not `lint-build-test`.
- **Pushed a tag but nothing builds** — the tag matches no workflow (fail-closed by design): check the spelling against the release grammar table above, then check the Cloud build list (iOS) or the Actions runs (backend).
- **AI review missing after /review** — check the `OPENCODE_GO_API_KEY` secret exists (OpenCode Go key → Settings → Secrets → Actions) and the job didn't skip (the comment must be on a PR, contain `/review`, and not come from a bot). A run that hit its token budget ends `partial` but still publishes its computed findings via the workflow's Publish-partial fallback (job summary + `ai-review` check say so honestly) — a *missing* review with no fallback line means a genuine error, not a budget hit. Rules/tuning per `docs/review-process.md` and `.opencodereview/rule.json`.

## Worktrees and rebase discipline

Code work runs in an isolated worktree (`timeOfLife.wt/<change-name>`, one branch per worktree); the main checkout stays clean. Worktrees change where you run CI-local checks, not what runs: `make lint` / `make test:race` (backend) and `xcodegen` / `swiftlint` / `xcodebuild` (iOS) execute inside the worktree. `git fetch origin` + rebase onto `origin/main` happens before implementing and again before opening the PR — re-run the affected subsystem's checks after each rebase (a rebase can silently invalidate a green run).
