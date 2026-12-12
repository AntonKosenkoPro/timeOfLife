---
name: lifio-run-iphone
description: Build the current worktree (Release) and run it on the connected physical iPhone over cable or Wi-Fi, with an argent screenshot as proof. Use when the user asks to run on a physical iPhone, install a branch build on device, or invokes /run-device.
---

# Run on physical iPhone

Builds the latest commit of the current worktree/branch (`Release`,
`generic/platform=iOS`) and installs + launches it on the paired physical
iPhone. Same bundle ID (`com.antonkosenko.timeoflifeapp`) + App Group as
every other build, so existing on-device data (timer drafts, guest/account
files) is preserved, never wiped.

## 0. Serialization (non-negotiable)

ONE `xcodebuild` at a time across all agents/subagents/worktrees (DerivedData
lock). Never touch simulators from this skill. Simulator runs belong to
`lifio-run-sim`.

## 1. Detect the phone (fail fast)

List physical devices via `xcrun devicectl list devices` or argent
`list-devices`: want `kind: device`, `connected` / `available (paired)`.

- Argument selects the phone: bare invocation auto-picks when exactly one
  paired phone exists; a fragment (`/run-device iPhone`) or full UDID picks
  by case-insensitive substring match against name/UDID. Ambiguous match or
  no match = stop and print the device list.
- No paired phone, or a trust/pairing dialog pending on the phone = stop with
  an actionable message (cable the phone, unlock it, accept Trust, keep the
  screen awake, Developer Mode on at Settings > Privacy & Security).
- Note the transport: `wired` is the fast path; Wi-Fi-connected phones work
  but installs are slower — the phone must stay awake with Developer Mode on.

## 2. Build the current worktree (Release, automatic provisioning)

From `ios/TimeOfLife` (run `xcodegen generate` first — required once per
fresh checkout/worktree since `project.pbxproj` is gitignored; thereafter
only when `project.yml` changed):

```bash
xcodebuild build -scheme TimeOfLife -configuration Release \
  -destination 'generic/platform=iOS' \
  -allowProvisioningUpdates \
  -derivedDataPath /tmp/lifio-run-<short-sha>/dd
```

- `Release` is mandatory: `Debug` is unsigned and will not install on
  hardware. Never use the `Screenshot` configuration here — it is
  simulator-only (`SUPPORTED_PLATFORMS` rejects device builds by design).
- `-allowProvisioningUpdates` lets a first-time phone register automatically.
  Warn in the output that the first run registers the device in the Apple
  Developer portal — a side effect of the standard install flow (proven path:
  issue #323 records this exact flow registering the UDID and installing).
  If install still fails on a provisioning-profile/UDID mismatch for a
  never-registered phone, rebuild with the concrete destination
  `-destination 'id=<UDID>'` plus `-allowProvisioningDeviceRegistration`
  (alongside `-allowProvisioningUpdates`), or register the phone in
  Xcode/the portal first, then rebuild.
- Pin `-derivedDataPath`: this machine accumulates many `TimeOfLife-*` build
  dirs with outdated plists. Never install a stale `DerivedData` artifact —
  always rebuild from the current tree (or pin the path) and install exactly
  what that build produced:
  `<dd>/Build/Products/Release-iphoneos/TimeOfLife.app`.

## 3. Verify before install (fail closed)

On the freshly built `.app`, all three must pass:

1. `codesign -dv --verbose=4 <app>` shows the signing identity and team
   `7923U48U87` (`Apple Development: Anton Kosenko (GRWLU59QU9)`-class
   identity; team is the load-bearing check).
2. `security cms -D -i <app>/embedded.mobileprovision` contains the target
   phone UDID.
3. `<app>/Info.plist` carries the expected keys (`UISupportedInterfaceOrientations`
   including portrait, `UIRequiresFullScreen`, `NSSupportsLiveActivities`).

Any mismatch = stop, print the offending output, do not install.

## 4. Install + launch

```bash
xcrun devicectl device install app --device <UDID> <app>
xcrun devicectl device process launch --device <UDID> com.antonkosenko.timeoflifeapp
```

A phone already holding a newer/older build is overwritten by this install
(same bundle ID) — state that in the output. No TestFlight/App Store
distribution is involved (releases are owner-cut tags only, per `docs/ci.md`).

## 5. Prove it runs

Take one argent `screenshot` of the phone and report the screenshot path.
The first screenshot/describe/gesture call builds, signs and starts the
on-device argent runner (minutes cold, seconds warm) and surfaces the team
note — name the `ArgentRunner` app in the output so the owner is not
surprised by it (per `argent-ios-device-setup`). No UI driving beyond the
launch screenshot — that is `argent-ios-device-interact` territory.

## 6. Error index (actionable, no guessing)

- No phone / pairing-trust missing: cable + unlock + Trust + Developer Mode,
  retry the same command.
- Signing failure: raw `error:` lines rule; runner log at
  `~/.argent/ios-device-runner/logs/` (per the argent skill). `team has no
  devices`: keep the phone cabled, retry. `errSecInternalComponent`: run
  `security set-key-partition-list -S apple-tool:,apple:,codesign: -s
  ~/Library/Keychains/login.keychain-db` (asks the login password), retry.
- Locked/unavailable mid-run (`CoreDevice 4016`, `FBS error 7`): the phone is
  in the owner's hand — report it, do not retry in a loop.

## Non-goals

No TestFlight/App Store distribution. No UI driving beyond the launch
screenshot. No changes to signing teams, bundle IDs, or entitlements.

## After the run

Report: branch + short SHA built, phone (name, UDID, wired/Wi-Fi), portal
registration side effect when it fired, data-preservation note, and the
screenshot path. Binaries stay out of git.
