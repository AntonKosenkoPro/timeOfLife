---
description: "Build the current worktree (Release) and run it on the connected physical iPhone, with a screenshot as proof"
---

Load the `lifio-run-iphone` skill (`.agents/skills/lifio-run-iphone/SKILL.md`) via the skill tool and follow it end to end: Release build of the current worktree/branch for `generic/platform=iOS` with automatic provisioning, verify (codesign team `7923U48U87`, phone UDID in the provisioning profile, Info.plist keys), `devicectl` install + launch (`com.antonkosenko.timeoflifeapp`), one argent screenshot as proof. An optional argument picks the phone by case-insensitive fragment or UDID (e.g. `/run-device iPhone`); bare means the single paired phone. Same bundle ID + App Group, so on-device data is preserved; first run registers the device in the Developer portal. Fail fast on no phone / missing trust / signing errors. No UI driving beyond the launch screenshot.

$ARGUMENTS
