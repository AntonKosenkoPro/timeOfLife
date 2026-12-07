# Italian prep — resumption packet (NON-SHIPPING, session ses_daed446fcffe)

> Scope: `/lifio-apply add-italian-localization` #288, draft PR #302,
> branch `opsx/add-italian-localization`, worktree
> `/Users/antonkosenko/work/timeOfLife.wt/add-italian-localization`.
> All files under `prep/` are **candidate-only working notes**.
> They are NOT shipping resources: no `it.lproj`, no `project.yml` change,
> no `LocalizationTests` change, no shared-policy edit.

## Worktree / ref verification (2026-12-07)

- `git worktree list` → this worktree on branch `opsx/add-italian-localization` @ `be2a4b5c`.
- `git status` → clean (`## opsx/add-italian-localization...origin/opsx/add-italian-localization`).
- `origin/main` → `9f978e8f` (unchanged after `git fetch origin --prune` this session).
- Local branch has exactly one commit over `origin/main`: `be2a4b5c spec(localization): propose Italian support`.
- PR #302: `localization: add Italian support (proposal)`, base `main`, head `opsx/add-italian-localization`.
- Upstream tracking: `origin/opsx/add-italian-localization`.

## Shipment gate (BLOCKED — by design this session)

- Task 1.1 (pilot #287 shared policy on `origin/main`): **NOT landed** — `origin/main` log shows
  no German/pilot policy commit (`grep -i german` on `origin/main` returns only old CI commits).
- Task 1.2 (rebase shipment on landed German policy): **cannot run yet** — nothing to rebase onto;
  local branch is already exactly 1 commit over current `origin/main`, so no rebase is needed or done now.
- German #306 has NOT landed → **no shipping writes** performed or claimed this session.
- Sibling locales: 7 sibling agents active + German — **no fan-out, no sibling worktree reads/writes**.

## OpenSpec status

- `openspec status --change add-italian-localization` → schema `spec-driven`, all 4 artifacts done,
  `applyRequires: [tasks]`.
- `openspec instructions apply` → `state: ready`, progress **0/25** (all tasks unchecked).
- Context files read: `proposal.md`, `specs/localization/spec.md`, `design.md`, `tasks.md`.
- `docs/project-context.md` + `AGENTS.md` read. No task checkbox touched this session.

## What this session produced (prep only, 0 tasks completed)

Under `openspec/changes/add-italian-localization/prep/` (new this session, change-scoped, non-shipping):

| File | Content |
|---|---|
| `00-resumption.md` | this file |
| `01-research-reconfirm.md` | shared Context7 bundle reconfirmation + FURPS U4 re-check (no new ctx7 fetch; drift watch) |
| `02-register-glossary-verbs.md` | Italy anchor, register declaration (tu + infinitive-neutral), glossary, action-verb table |
| `03-grammar-stringsdict.md` | date/time/count grammar + `stringsdict` one/other draft XML (candidate, not wired) |
| `04-draft-copy-it.md` | candidate draft for all 316 keys IT-0001..IT-0316 plus stringsdict branches IT-0317/IT-0318 (family-A input, NOT adjudicated) |
| `05-reviewer-packet-synthetic.md` | synthetic contextual reviewer packet (source + context + length flags; synthetic data only) |
| `06-blind-bt-input-opaque.md` | separate blind back-translation input: opaque ID + candidate + neutral context ONLY (no source, no rationale) |
| `07-parity-verification.md` | mechanical parity report: key/specifier/hygiene checks, 31/31 green, no Xcode |

## Opaque-ID scheme (stable across prep files)

- `IT-0001..IT-0316` in `en.lproj/Localizable.strings` file order (IT-0001 `app.name` … IT-0316 `planner.deleteRunning`).
- `IT-0317` (`history.search.summary#one`) + `IT-0318` (`history.search.summary#other`) for the two
  `stringsdict` plural branches — the key is stringsdict-only (verified absent from `Localizable.strings`).
- Full map generated from the tree (see shell history); `04`/`05`/`06` share it.
- Key inventory: 316 quoted entries = 234 `L10n` cases + 66 `catalogIcon.*` + 16 `error.*` codes,
  plus 1 stringsdict-only key with 2 plural branches.
- Parity: `07-parity-verification.md` records the mechanical key/specifier/hygiene check results.

## Translation pipeline state (three families — PINNED, NOT RUN)

- Family A (translator, candidate author): this session's `04` draft = **candidate input only**,
  single-family draft, confidence unrated per key, **no attestation claimed**.
- Family B (blind back-translator): input prepared as `06`; **must run in a separate session**
  with candidate + neutral context only. NOT RUN (no new spend this session).
- Family C (judge, first choice `openai/gpt-6.2-sol#high` iff independent of A/B, else calibrated
  replacement): calibration on #241 planted blockers required BEFORE full pass. NOT RUN.
- Verdict label when done: **LLM-reviewed, never native-verified**. No native verification spend authorized.
- Per-key verdicts (pass/revise/block) and re-review of rewritten keys: pending families B+C.

## Explicitly NOT done (gated)

- No `it.lproj` creation, no `Localizable.strings`/`stringsdict` shipping files.
- No `project.yml` resource edit, no `xcodegen generate`.
- No `LocalizationTests` widening, no `expectedLocales` edit.
- No shared-policy/U4/1.3× wording edits (pilot-owned).
- No `swiftlint` / `xcodebuild` / `go test` runs (no Xcode/sim this session per gate).
- No `openspec validate`, no task checkboxes, no commits, no PR updates, no `/review`, no archive.

## Resume procedure (when German policy lands on main)

1. `git fetch origin`; confirm pilot/German shared-policy commit on `origin/main`.
2. Rebase this branch onto new `origin/main` (`push --force-with-lease`), re-run affected gates.
3. Verify sibling locales still resolve; retain untouched.
4. Run family B (separate session, `06` input only) → record divergences.
5. Calibrate family C on #241 planted blockers → full judge pass → fix + re-review.
6. THEN and only then: complete tasks 2.x→9.x in order (scaffolding → tests → QA),
   with backend + iOS verifier agents on separate passes, serializing simulator/Xcode.
7. Attribute commits to existing draft PR #302; no `/review`, ready, merge, or archive from this lane.
