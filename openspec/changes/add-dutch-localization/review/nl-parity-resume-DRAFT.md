# Dutch parity + resume notes (DRAFT, review only)

Checkpoint date: 2026-12-07. Branch `opsx/add-dutch-localization`, draft PR #303
(OPEN, base `main`). Remote SHA verified in sync at checkpoint:
`origin/opsx/add-dutch-localization` == local HEAD (see §Resume).

## Parity (script-verified, no Xcode — `python3 /tmp/nl_gen.py` logic)

- EN source: `ios/TimeOfLife/TimeOfLife/Localization/en.lproj/Localizable.strings` → **316 keys**.
- Candidates: **316/316**, 0 missing, 0 extra.
- Placeholder parity: **0 mismatches** (all `%@`/`%d`/`%ds`/`%1$d`/`%2$d`/`%lld` + escape tokens identical per key; plurals included).
- Plural branches: `history.search.summary[one/other]` → `%d overeenkomende registratie(s)` (CLDR `nl` one/other, `en`-shaped).
- Register: 27/27 formality keys `je`, **0 `u` forms** in all 316 candidates.
- Length triage: **98 keys > 1.3× EN** — recorded as `x-REVIEW` flags, not rejections.
- BT blindness: **0 real-key leaks** in the opaque packet body.

## File inventory (precise paths)

Committed to draft branch (review-only, never shipping resources):
- `openspec/changes/add-dutch-localization/review/nl-prep-notes-DRAFT.md` — gate + research + inventory + packet plan.
- `openspec/changes/add-dutch-localization/review/nl-candidates-familyA-DRAFT.txt` — 316 candidates.
- `openspec/changes/add-dutch-localization/review/translator-packet-nl-DRAFT.md` — 318 rows source+context+candidate.
- `openspec/changes/add-dutch-localization/review/nl-glossary-DRAFT.md` — canonical glossary/register.
- `openspec/changes/add-dutch-localization/review/nl-parity-resume-DRAFT.md` — this file.

Deliberately UNCOMMITTED (blindness/shipping hygiene — never wire, never commit):
- `openspec/changes/add-dutch-localization/review/opaque-id-map-nl-DRAFT.json` — 318-entry sealed map (reviewer-side only).
- `openspec/changes/add-dutch-localization/review/bt-packet-nl-DRAFT.md` — 318-row opaque candidate-only BT input.
- External duplicates: `$TMPDIR/opencode/nl-dutch-scratch/opaque-id-map-nl-DRAFT.json`, `$TMPDIR/opencode/nl-dutch-scratch/bt-packet-nl-DRAFT.md`.

No app wiring (`nl.lproj`, `project.yml`, `L10n`, tests untouched), no task-checkbox changes (0/15), no backend changes.

## Resume (after German shared policy lands on `origin/main`)

1. `git fetch origin`; confirm pilot policy on `origin/main`; rebase branch; re-run parity script + affected checks.
2. Adopt pilot formatter identity/type + pinned model families from the landed policy.
3. Run blind-BT family on the uncommitted `bt-packet-nl-DRAFT.md` (withhold the map); reviewer/judge with translator packet + glossary; record verdicts under `review/` (German `review/` convention).
4. Wire `nl.lproj` (app + extension targets), runtime QA matrix + genuine Live Activity pixels; then tasks 6.x (FURPS, linters, both suites, `openspec validate --all --strict`).
5. PAUSE here: German gate still closed at checkpoint — no shipment, no review request.
