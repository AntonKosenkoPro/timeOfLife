---
description: "Build the current worktree (Debug) and run it on an iOS simulator, with a screenshot as proof"
---

Load the `lifio-run-sim` skill (`.agents/skills/lifio-run-sim/SKILL.md`) via the skill tool and follow it end to end: Debug build of the current worktree/branch for the resolved simulator by ID, `simctl` install + launch (`com.antonkosenko.timeoflifeapp`), one argent screenshot as proof. Optional arguments pick the sim by case-insensitive fragment plus optional runtime (e.g. `/run-sim` = booted sim, `/run-sim iPhone 17`, `/run-sim iPhone 17 iOS 27`). One `xcodebuild` and one sim at a time; never erase a preinstalled sim. No UI driving beyond the launch screenshot.

$ARGUMENTS
