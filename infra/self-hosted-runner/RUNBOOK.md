# Self-hosted iOS pilot — host runbook (advisory)

Companion to `docs/ci.md` → "Self-hosted iOS pilot" and
`openspec/changes/self-hosted-ios-runner/design.md`. Everything here is
owner-operated, manual, and advisory: no public check depends on it.

## Prerequisites (each needs explicit owner approval)

1. Private pilot repository (suggested `AntonKosenkoPro/lifio-runner-pilot`):
   private, no forks/collaborators, no PR triggers, no deploy environments,
   no production secrets. Verify visibility + access before every session;
   refuse a public repository.
2. Dedicated local CI account with its own login Keychain and home directory.
   Never run the driver as the developer's normal account.
3. Host-held credential scoped to the private repo only (Administration write
   for runner management, Actions read for run/job inspection). Keychain-only,
   never in git, images, logs, or the guest.
4. Pinned Tart/Softnet/helper installation and image storage within the
   measured budget (see `infra/self-hosted-runner/README.md`). Confirm
   applicable Apple/Tart/Softnet license terms first.
5. Owner-provided Apple inputs (IPSW path, Xcode archive path) with recorded
   hashes. No Apple ID session, iCloud, or signing identity in the image.

## Dispatch flow

1. Owner picks a reviewed Lifio SHA and a unique session label.
2. Owner dispatches the pinned private workflow (`workflow_dispatch`) with
   `lifio_sha` (full 40-hex) + `session_label`.
3. On the laptop, as the CI account, run (from the Lifio worktree revision
   matching the pinned template):
   `infra/self-hosted-runner/run-session.sh --run-id <id> --sha <sha> --label <label>`.
4. The driver validates run metadata (repo, workflow, revision, actor, event,
   SHA, queue, labels), clones the stopped base, proves network isolation
   with canaries, registers one JIT runner, runs the single guest job, then
   destroys the clone and reconciles the registration.
5. Compare against the hosted checks for the same SHA; record run IDs, image
   ID, timings, peak disk/RAM. Pilot evidence links back to the reviewed
   PR/SHA but never satisfies required checks.

## Lifecycle deadlines (defaults, configurable)

- Boot/SSH: 5 min. Idle assignment: 10 min. Total session: 75 min.
- Guest job timeout: 60 min. One VM/job at a time; all guest
  build/test invocations serial. Laptop sleep/offline fails the *pilot*,
  never a public gate.

## Offline / cancel / crash recovery

- Cancelled or timed-out session: re-run `run-session.sh --reconcile` to
  destroy the owned clone and remove stale registration, then verify absence
  (`tart list`, runner list in the private repo) before the next session.
- Driver killed or host rebooted: next invocation refuses new work until the
  journal's owned leftovers are cleaned. Cleanup errors fail loudly — never
  report successful teardown on a failed delete.
- Never prune unrelated VMs, simulators, files, or Tart caches to recover
  space; only owned image/run IDs are touched.

## Diagnostics

- Bounded, sanitized text only, into fixed host paths (CI-owned storage,
  default 7-day retention and size cap). Binaries/xcresults stay out of git.
- Lost logs on hard crash are marked honestly as missing, never reconstructed.

## Rollback

Stop/reconcile the owned session, revoke the private credential,
disable/remove the private workflow configuration, and remove only explicitly
approved owned images. Hosted CI and Xcode Cloud need no rollback: they were
never switched.
