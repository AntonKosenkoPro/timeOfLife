# RESUME — Japanese prep checkpoint (2026-12-07, paused at the German gate)

## Where things stand

- Worktree: `/Users/antonkosenko/work/timeOfLife.wt/add-japanese-localization`,
  branch `opsx/add-japanese-localization`, draft PR #304 (OPEN, draft).
  Remote SHA verified before checkpoint: local HEAD == `origin/opsx/add-japanese-localization`
  (no foreign pushes; push went only to this existing draft branch).
- German #287 still draft (PR #306 OPEN, task 3.5 unchecked, not on `origin/main`) →
  governing regime is the **baseline** (five-locale rule, three-family review, 1.3× hard
  block). Shared wiring/shipment stays gated. **Implementation paused here.**
- **0/25 tasks claimed.** `tasks.md`, `design.md`, `ios/`, `project.yml`,
  `LocalizationTests` untouched. No shipping resources, no wiring, no Xcode/simulator.

## Checkpointed in this commit (review/ — non-shipping prep only)

- `review/draft-ja/Localizable.strings` — canonical 316-key Japanese draft
  (single-family DRAFT, Family A `muse-spark-1.3-contributor`, medium confidence).
- `review/draft-ja/Localizable.stringsdict` — `history.search.summary` other-only.
- `review/glossary.md` — です・ます調 declaration, counters, 年月日 rule, IME/kinsoku
  notes, search-keyword rule, Context7 bundle reconfirmed 2026-12-07 (no drift).
- `review/parity-report.txt` — concise mechanical parity: 316/316 keys, order OK,
  0 specifier drift, stringsdict other-only, 1 length flag (`emailEntry.email` 1.40×,
  short-source artifact, fit proof deferred).
- `review/RESUME.md` — this note.

## Local-only by design (NOT committed; untracked in this worktree)

- `review/blind-input.md` — resume-ready blind packet, **317 opaque-ID items**
  (J001–J316 strings + **J317 stringsdict `other` branch** `%d件が一致` under neutral
  context “search result count phrase”), leak-verified (no source/keys/rationale).
- `review/blind-mapping.tsv` — opaque-ID → key map (never send to Family B).
- `review/reviewer-packet.md` — contextual packet; kept local because §6 holds the
  judge-calibration answer key (4 planted blockers + expected outcomes).
- `review/verdict-ledger.tsv` (316 PENDING), `review/ratios.tsv`,
  `review/tools/build_packets.py` — scratch + generator (`python3 review/tools/build_packets.py`).

## Next steps once German #287 lands on origin/main (gated — do NOT do before)

1. `git fetch origin` + rebase onto `origin/main` (never a feature branch).
2. Adopt the in-force shared policy; record regime in design.md; resolve
   `expectedLocales` by cumulative union (+ `ja`).
3. Move `review/draft-ja/` → `ios/.../Localization/ja.lproj/`; wire `project.yml`
   (app `sources` + one explicit appex `Localizable.strings` entry);
   `xcodegen generate`; `plutil -lint`; key-order/specifier checks.
4. Staggered verified review with three distinct families: blind back-translation via
   local `blind-input.md` (Family B), calibrated judge incl. local answer key
   (first choice `openai/gpt-6.2-sol#high` if independent), verdicts into ledger,
   rewrite + re-review of flagged keys, /tmp rendered-fit proof.
5. IME/kinsoku/date exercise, whole-app coverage, seeding asserts, tests/linters/build
   (serialized Xcode, separate backend + iOS verifiers), second rebase, release PR.
   Never /review, mark ready, merge, or archive from this lane.
