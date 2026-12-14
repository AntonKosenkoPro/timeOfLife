---
name: lifio-run-remote
description: Build the current Lifio worktree (Release) and publish a private over-the-air iPhone install link with vibe2phone and Tailscale. Use for /run-remote or when the iPhone is away from the build Mac.
---

# Run on a remote iPhone

The Mac builds and hosts the signed IPA; the owner opens the link in Safari on
the iPhone, taps **Install latest build**, then opens Lifio. This is not remote
debugging, automatic launch, or proof of installation. Use `/run-device` for a
paired phone and `/run-sim` for a simulator. No TestFlight or App Store upload.

## 1. Choose mode and worktree

- Bare `/run-remote` means check, then build and publish. `--check` means
  diagnostics only (no archive, IPA, or serving; XcodeGen can still regenerate
  the local project). Reject other arguments with this usage; never pass raw
  user arguments to the shell.
- Resolve the active Lifio Git worktree and use its `ios/TimeOfLife` directory
  (the one with `project.yml`), not the main checkout or another worktree. Record
  branch, short SHA and whether the working tree is dirty: vibe2phone builds
  the files on disk, including local edits. Do not switch branches or stash.
- Serialize with all other Xcode and vibe2phone runs on the Mac, including
  `--check`, which invokes XcodeGen and `xcodebuild`. Do not start a second build
  while one is already running.

## 2. Handle missing setup before building

Report the blocker and who needs to fix it. Do not silently install software,
invoke `sudo`, sign in, register devices, change signing or tailnet settings,
or enable public access. Ask before making host setup changes; leave login,
admin approval, and iPhone prompts to the owner.

| Where | Prerequisite and next action if missing |
|---|---|
| Mac tools | Full Xcode selected and first-launch setup completed; `xcodebuild -version` and `xcodebuild -checkFirstLaunchStatus` should pass. XcodeGen and `python3` must be available. Run as the logged-in macOS user with access to the signing keychain and a GUI launchd session for the LaunchAgent. A missing `~/Library/LaunchAgents` can be created with `mkdir -p "$HOME/Library/LaunchAgents"` after approval. |
| vibe2phone | Prefer a trusted `vibe2phone` executable on `PATH`. If missing, offer the [reviewed upstream script (1.1.0)](https://github.com/jystervinou/vibe2phone/blob/4f4a2c098677b3a41e04d2af39eb60a2e4ba47c0/vibe2phone): save it from that revision outside the checkout, make it executable, and use its absolute path or install it in a user-owned directory on `PATH`. Do not pipe a download into a shell or vendor the script. |
| Mac Tailscale | Find the CLI on `PATH` or in `/Applications/Tailscale.app/Contents/MacOS/Tailscale`. It must be signed in and connected (`tailscale status --json` should show `BackendState: Running`). Use the Mac app to connect if stopped. The tailnet admin must enable MagicDNS and HTTPS Certificates in the [DNS settings](https://login.tailscale.com/admin/dns); the Mac user must be allowed to use Serve. Keep the Mac awake and the hosting user logged in. |
| Apple signing | In Xcode, sign in to Lifio's Apple developer team `7923U48U87` and ensure an Apple Development signing identity is available (`security find-identity -v -p codesigning`). The target iPhone's UDID must be registered with that team and covered by development provisioning profiles for the app and its Live Activities extension. If it has never been registered, the owner can register its UDID in the developer portal or run once from Xcode with the trusted phone attached. Refresh the profiles before retrying. Do not substitute a different team or disable entitlements. |
| iPhone | Install and connect Tailscale on the same tailnet, with access to the Mac. For the development-signed build, enable Developer Mode if iOS requires it (Settings → Privacy & Security → Developer Mode; follow the restart/confirmation prompts on the phone). A remote or offline phone need not appear in `devicectl`; absence does not prove it is unregistered. If its setup cannot be checked from the Mac, report it as unverified, not ready. |

## 3. Check and publish

In the resolved `ios/TimeOfLife` directory, use the same environment for
preflight and publish. Replace `vibe2phone` below with the trusted absolute
executable path if needed. Derive a stable route per worktree: otherwise
vibe2phone defaults to the product name and one Lifio worktree can replace
another's install page.

```bash
project_key=$(printf '%s' "$(pwd -P)" | shasum | cut -c1-12)
ota_path="/lifio-$project_key"
ota_port=$((8700 + 16#${project_key:0:4} % 250))
env -u TS_HOST SCHEME=TimeOfLife TEAM_ID=7923U48U87 CONFIGURATION=Release \
  EXPORT_METHOD=development OTA_PATH="$ota_path" OTA_PORT="$ota_port" vibe2phone --check
```

Check the output for scheme `TimeOfLife`, bundle `com.antonkosenko.timeoflifeapp`,
team `7923U48U87` and the Mac's tailnet HTTPS hostname. A successful check only
resolves configuration; it does not prove signing, HTTPS Serve, or the phone.
For `--check`, report findings and stop here. On a failure or known missing
prerequisite, explain how to unblock it and stop rather than repeatedly retrying.

Before deploying, inspect `tailscale serve status`, `tailscale funnel status`,
and the local listener for `ota_port` (e.g. `lsof -nP -iTCP:"$ota_port" -sTCP:LISTEN`).
Stop if HTTPS port 443 is public via Funnel, or if the route/local port belongs
to another service or worktree. Do not disable other services or reset Serve.
Do not use `--no-serve` or Funnel as a fallback. Only after a passing preflight,
run the same command **without `--check`** using the same route and port.
vibe2phone generates the project, archives and exports the Release development
IPA, and configures a background LaunchAgent and tailnet-only HTTPS Serve.
Allow time for a cold archive and initial HTTPS certificate issuance.

## 4. Verify and hand off

- Require a successful publish, vibe2phone's XML manifest and downloadable IPA
  checks, and a tailnet-only route in `tailscale serve status`. Fetch
  `build-info.json` from the exact printed HTTPS install page (append to the
  trailing `/`) and compare it with this run's local `.vibe2phone/public/build-info.json`
  to rule out a stale or wrong worktree. A printed URL or an exit code of zero
  alone is insufficient. Report the first failing stage and relevant local log
  (under `.vibe2phone/`: `xcodebuild.log`, `server.log`, or `serve.log`); do not
  hand out an old URL as the new build.
- Report branch/SHA (and dirty state), version/build, and the verified link in
  the current conversation only. On the iPhone: connect Tailscale, open the link
  in **Safari**, tap **Install latest build**, accept the prompt, then launch
  Lifio from the Home Screen or App Library. Installation/launch is unverified
  until the owner confirms it. The same app identity can replace an existing
  Lifio install; never instruct the owner to delete it as a troubleshooting step.
- If Safari cannot open the page, check the iPhone's Tailscale connection and
  access rules, and that the Mac is awake. If iOS says **Unable to Install**,
  check the target UDID against the exported provisioning profiles and check
  Developer Mode. An upstream warning about a missing UDID is not a successful
  install; an upstream IPA download is also not proof of installation.
- The link stays live while the Mac serves this worktree. When the owner asks to
  stop, or before removing the worktree, use `vibe2phone --uninstall` from that
  same project directory after verifying the route still belongs to it. Keep
  archives, IPAs, logs and `.vibe2phone/` out of git.

Reference: [vibe2phone upstream](https://github.com/jystervinou/vibe2phone/tree/4f4a2c098677b3a41e04d2af39eb60a2e4ba47c0);
Context7 `/jystervinou/vibe2phone` — remote iPhone CLI preflight, signing,
Tailscale Serve and manual install. No app UI or Apple SDK API changes.
