---
name: lifio-run-sim
description: Build the current worktree (Debug) and run it on an iOS simulator, with an argent screenshot as proof. Use when the user asks to run on a simulator, boot/install a branch build on sim, or invokes /run-sim.
---

# Run on simulator

Builds the latest commit of the current worktree/branch (`Debug`,
`platform=iOS Simulator,id=<UDID>`) and installs + launches it on a
simulator. Same bundle ID (`com.antonkosenko.timeoflifeapp`) + App Group as
every other build, so existing sim data is preserved, never wiped.

## 0. Serialization (non-negotiable)

ONE `xcodebuild` at a time across all agents/subagents/worktrees (DerivedData
lock). ONE simulator for the install + launch (the booted fleet may hold
others; never erase a preinstalled sim, never touch the shared sim
`C18365F5-AE32-47DE-9744-324605B0506E`). Physical phones belong to
`lifio-run-iphone`.

## 1. Resolve the simulator

Arguments select the sim; all matching is case-insensitive substring:

- Bare `/run-sim` = the currently booted iPhone sim (by ID — never by name;
  `name=iPhone 17` matches several devices across runtimes).
- `/run-sim iPhone 17` = name fragment: pick the available `iPhone 17`
  device, preferring an already-booted one, newest runtime first.
- `/run-sim iPhone 17 iOS 27` = name fragment + runtime (`iOS 27` / `27` /
  `27.0` all match the iOS 27 runtime).

Resolve via `xcrun simctl list devices available -j`. No match = stop and
print the available iPhone sims. If the chosen sim is shut down, boot it by
ID (`xcrun simctl boot <UDID>`, `open -a Simulator` if no Simulator UI is up)
and wait for `Booted`.

## 2. Build the current worktree (Debug)

From `ios/TimeOfLife` (run `xcodegen generate` first — required once per
fresh checkout/worktree since `project.pbxproj` is gitignored; thereafter
only when `project.yml` changed):

```bash
xcodebuild build -scheme TimeOfLife -configuration Debug \
  -destination "platform=iOS Simulator,id=<UDID>"
```

- `Debug` is the run config here: unsigned, talks to the local backend over
  plain HTTP via the Debug plist exception. Never use the `Screenshot`
  configuration for a run — it is a capture-only composition with a separate
  bundle identity (`...screenshots`) and storage namespace.
- Keep DerivedData warm (never `clean`); the default shared location is
  fine. Install exactly what this build produced (else `showBuildSettings`
  the `BUILT_PRODUCTS_DIR`).

## 3. Install + launch

```bash
xcrun simctl install <UDID> <TimeOfLife.app>
xcrun simctl launch <UDID> com.antonkosenko.timeoflifeapp
```

## 4. Prove it runs

Take one argent `screenshot` of the sim (argent `list-devices` shows booted
sims first; `boot-device` if the runner needs it) and report the screenshot
path. No UI driving beyond the launch screenshot — that is
`argent-ios-device-interact` / `argent-test-ui-flow` territory.

## 5. Errors (actionable)

- No available sim for the fragment/runtime: print the available list, stop.
- Build failure: raw `error:` lines rule; warnings are errors via
  `project.yml` — fix, do not suppress with CLI flags (GRDB compiles with
  `-suppress-warnings`; never pass warning flags globally).
- Consecutive `xcodebuild` hang: another agent holds the DerivedData lock —
  wait, do not run a second `xcodebuild`.

## After the run

Report: branch + short SHA built, sim (name, runtime, UDID), and the
screenshot path. Binaries stay out of git.
