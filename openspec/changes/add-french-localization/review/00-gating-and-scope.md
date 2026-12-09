# French review prep — gating and scope (non-shipping)

- **Change:** `add-french-localization` — issue #286, draft PR #307 (`opsx/add-french-localization`).
- **Base verified:** `HEAD 14dd8f16` == proposal commit on top of `origin/main 9f978e8f`; `git fetch origin` clean, merge-base == `origin/main`. No rebase needed (already current, no churn).
- **Gate (binding):** German-owned common contract (#287) has NOT landed on `origin/main` (verified in `git log origin/main`). Per tasks §1 + proposal gating rule, shared wiring/shipment (§7, `project.yml` registration, shared-list conflict resolution) is BLOCKED until that contract lands and this branch rebases onto the new `origin/main` (never onto the German feature branch), preserving ALL registered locales (union).
- **What this prep does (allowed now):** non-shipping `fr` (France French) candidate copy, glossary, full key + plural coverage as review artifacts, synthetic contextual packet, separate opaque-ID candidate-only blind back-translation input, research re-confirmation. Stored ONLY under `openspec/changes/add-french-localization/review/` (change-scoped) — zero writes outside it.
- **What this prep does NOT do (explicitly deferred):**
  - No `ios/TimeOfLife/.../fr.lproj/` shipping files, no `project.yml` app/appex locale registration, no `xcodegen generate`.
  - No `LocalizationTests` / shared-code / shared-docs edits (no U4 wording, no `docs/project-context.md`, no FURPS rows — those reconcile at implementation per tasks 8.1 after the gate).
  - No Xcode build, no simulator, no screenshots (gated + sibling serialization).
  - No `tasks.md` checkbox flips — all 19 tasks stay open; nothing is claimed complete.
  - No sibling worktree reads/writes; no additional subagent fan-out (7 siblings + German active).
  - No `/review`, ready/merge/archive claims; no native-verified claim; no unapproved spending (no paid translation/judge calls executed — inputs prepared, families + calibration pinned in `06-families-and-judge-plan.md`).
- **Progress:** 0/19 tasks complete (prep only, no task closures). Precise dependency: task 1.1 (German #287 landing on `origin/main`) gates every shipping step (§7 + any shared-list resolution).
