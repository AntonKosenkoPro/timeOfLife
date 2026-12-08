# French review report — §4 three-family record (LLM-reviewed, never native-verified)

Change `add-french-localization` (#286, PR #307). Judge procedure follows the
landed German-owned common contract: three independent families, calibrated
judge, 1.3× length as review flag with release gated on semantic accuracy +
rendered fit, truncation in Recents / History pinned header / Insights
footnote as must-fix.

## Families (exact pins)

- **Family A — translation (candidate author):** `opencode-go/muse-spark-1.3-contributor#xhigh`
  (this session lineage). `02-fr-candidates.*` v1, France French, vouvoiement
  in user-directed prose, infinitive for buttons/actions, shared product-term
  glossary (`01-glossary-fr.md`).
- **Family B — blind back-translation (separate sessions, candidate + neutral
  context only, no source/key names/rationale):**
  `ollama-cloud/deepseek-v4.1-flash:1017`. Three rounds: `bt-output-fr.md`
  (316 rows), `bt-output-followup.md` (34 changed rows),
  `bt-output-v3.md` (4 rows). Placeholders/technical tokens preserved verbatim
  in every round (verified by script: 0 mismatches).
- **Family C — independent calibrated judge:** `openai/gpt-6.2-sol#high`
  (independent of A and B; the spec-default judge, used at its default
  calibration). Separate sessions per round; inputs are file-local
  (`judge-packet-*.md`), never chat-pasted.

## Calibration (task 3.1 equivalent — PROVEN)

`judge-packet-calibration.md`: 12 seeded Arabic/Japanese items (C01–C10,
D01–D02) with planted wrong-action, dropped-placeholder, plural/counter,
and bidi-control blockers plus two clean controls. Sealed key:
`openspec/changes/archive/2026-12-08-add-german-localization/review/calibration-answer-key-SEALED.md`
(never exposed to the judge).
`judge-verdicts-calibration.txt`: **12/12** — every planted blocker caught
(C01/C02/C05/C06/C08/C09/D01 BLOCK; C03/C04/C07 REVISE; C10/D02 clean PASS
with no false block). Full pass started only after this proof.

## Passes (per-key verdicts on file)

- **v1** (`judge-packet-fr.md`, 316 rows → `judge-verdicts-v1.txt`):
  **282 PASS / 29 REVISE / 5 BLOCK**.
  BLOCKs (all fixed): `account.deleteOffline` + `history.pull.offline`
  (wrong action — directed to sign-in instead of network restore),
  `history.search.error.date` (mixed `AAAA-MM-JJ…` gloss inside an ASCII
  timestamp token), `history.search.error.has` (guillemets corrupting the
  `has:"…"` syntax token), `timer.idlePrompt` (omitted the required input,
  an activity name).
- **v2** (`judge-packet-followup.md`, 34 changed rows with fresh blind BT →
  `judge-verdicts-v2.txt`): **30 PASS / 3 REVISE / 1 BLOCK**.
  One adaptation made before v2 and confirmed there: `delete.category.message`
  v1 proposal used a tu-imperative (`Retire`) — applied as `Retirez` to hold
  the vouvoiement rule; v2 replaced it with the consequence reading
  (`La catégorie %@ sera retirée…`). The v2 BLOCK reverted the date-help
  gloss to ASCII `YYYY-MM-DD` tokens throughout for consistency with the
  specified token and sibling strings (glossary §3/§8 updated).
- **v3** (`judge-packet-v3.md`, 4 rows with fresh blind BT →
  `judge-verdicts-v3.txt`): **4 PASS / 0 flagged**.

**Zero unresolved blockers.** 316/316 keys end at PASS (282 clean + 34
fixed-and-re-reviewed). Result reported as **LLM-reviewed, never
native-verified**. Opaque-ID map: `opaque-id-map.json`
(`FR-<sha256(key)[:10]>`, collision-free over the 316 keys, blind by
construction).

## Length-flag disposition (landed flag rule)

139/316 final keys exceed 1.3× EN (expected for French expansion). TIGHT+LONG
intersection: `account.identityFooter`, `account.stillExists`,
`emailEntry.subtitle`, `profile.guestFooter`, `profile.lastSynced.ago`,
`syncEnrollment.error.unavailable`, `welcome.syncOptionalNote` — all wrapping
footers/subtitles/errors, none fixed-width. **Zero keys render truncated in
Recents, the History pinned header, or the Insights footnote** (must-fix
gate): v1 fixes shortened 4 previously-flagged tight keys; rendered fit
confirmed in device QA (§7). Release gates on semantic accuracy + actual fit,
never on the ratio.
