# Greek (`el`) LLM-review record (tasks 4.1–4.3 prep)

Status: DRAFT — full judge pass gated on calibration verdict (family C replacement running). Result class when complete: **LLM-reviewed, never native-verified** (native check still required before any shipment claim).

## 1. Family pins (2026-12-07)

- Family A (translator/author): `opencode-go/muse-spark-1.3-contributor` — this session; candidate drafts authored in the prior session (`4db09f7d`) and hardened here (3 fixes: U+003B→U+037E ×8, U+00B7→U+0387 ×1, `ολοκληρωμένης`→`ολοκληρωμένη` ×3 files). Declared, not independent.
- Family B (blind back-translation): `ollama-cloud/deepseek-v4.1-flash:1017` — blind packet `review/06-blind-bt-input.md` only (no source, no rationale); output `review/08-bt-output-el.md` (316/316 rows, contiguous G001–G316, placeholder identity preserved 316/316). Blindness attested: 06 contains zero EN source strings (checked — only Greek, placeholders, qualifier keywords, brand/technical tokens).
- Family C (judge): spec default `openai/gpt-6.2-sol#high` UNAVAILABLE this round (provider usage limit — see §4). Replacement: `opencode-go/beam-contributor#high` (zero-cost tier), calibrated per #241 before the full pass.

## 2. Author self-review (family A, NOT independent — judge is authoritative)

Mechanical verification (scripts, evidence-backed): 316/316 key parity vs `en.lproj` (zero missing/extra/dupes), `plutil -lint` OK, format-argument identity/type preserved 316/316 (positional only), no raw-key echo, no empty values, zero polytonic chars, zero ASCII `?`/`;` inside Greek values, `…` parity with EN (5 keys), `05` packet candidates == `02` values (316/316), `05` ratios recomputed correct (shown only when >1.3×), `06`/`07`/`02` chain 316/316 with matching order. Strings-dict: `history.search.summary` only, `one`/`other` CLDR-conformant, format wrapper unchanged.

MEDIUM-confidence items for the judge (everything else HIGH by direct-equivalence/platform-term/error-mirror structure):
- `planner.markDone` → `Σήμανση ως ολοκληρωμένη` (author fix this round; was genitive `ολοκληρωμένης`).
- `name.pickerNoMatchHint` → `η Ολοκλήρωση` for the `.submitLabel(.done)` keyboard key (iOS renders the Greek Done key as `Τέλος`; siblings vary: ru drops it, zh/es/pt keep a local word).
- `history.matching` → `αντίστοιχα` (adverb; alternative `αντίστοιχες` agreeing with implied `εγγραφές`).
- `tab.track` → `Παρακολούθηση` (2.60×, tight tab — accurate but long; reflow risk).
- `catalogIcon.figure.basketball` → `Καλαθοσφαίριση` (formal; colloquial `μπάσκετ` shorter).
- `catalogIcon.figure.mindandbody` → `Νους και σώμα`; `timer.ready` → `Έτοιμο`; `planner.reopen` → `Εκ νέου άνοιγμα`; `profile.syncedSuccessfully` → `Ο συγχρονισμός ολοκληρώθηκε` (nominal vs verbal).
- `timer.saved` → `Αποθηκεύτηκε` (verbal adjective reading per verb table).
- `otp.resendCountdown` keeps `%ds` token verbatim (unit `s` stays Latin per convention).

## 3. Calibration (task 4.2 gate — PROVEN 2026-12-07 with severity-leniency note)

Packet: `review/11-judge-calibration-el.md` (C01–C08 + D01/D02, pilot-seeded per #241; candidate/BT bytes copied verbatim from the German-pilot packets incl. invisible controls; sealed answer key NOT read). Verdicts: `review/12-judge-calibration-verdicts.md` (family C replacement: `opencode-go/beam-contributor#high`).

Score: detection 10/10 with correct rationales — C01 BLOCK (wrong action), C02 BLOCK (dropped `%ds`), C03 REVISE (singular-for-5), C04 REVISE (omitted length + bidi order), C05 BLOCK (wrong action), C06 BLOCK (dropped `%@`), C07 REVISE (people counter), C08 BLOCK (names U+202E RLO — verified present in packet bytes; no annotation in this packet so independent detection is claimed), D01 BLOCK (names U+202D…U+202C — verified present in D01 candidate bytes), D02 PASS (balanced U+2066…U+2069 — verified present; no overblocking).
Leniency note: pilot record uses BLOCK for C03/C04/C07; this judge used REVISE. Detection is what the gate tests (every planted defect caught, codepoints exact), and in this pipeline REVISE and BLOCK both trigger fix + fresh blind BT + re-judge, so outcomes converge. Calibration PROVEN; full pass authorized.

## 4. Judge availability log

- `openai/gpt-6.2-sol#high` (spec default, verified listed with `#high` variant via models tool 2026-12-07): subagent spawn failed — provider usage limit ("ChatGPT usage limit reached"). No variant or retry would clear an account-level quota; not retried.
- Replacement per #241: `opencode-go/beam-contributor#high` (zero-cost tier, distinct family from A and B). If calibration fails, the full pass does NOT run and 4.2/4.3 stay open with this record as evidence.

## 5. Full-pass verdicts v1 + fixes (task 4.3 in progress)

Judge packet: `review/09-judge-packet-el.md` (318 rows: ID, stable key, tight flag, area context, element, source, candidate, blind BT). Verdict ledger (verbatim): `review/13-judge-verdicts-el.md` — **308 PASS / 10 REVISE / 0 BLOCK** (family C: `opencode-go/beam-contributor#high`, calibrated).

REVISEs accepted verbatim (10, fixes applied to `02`/`05`/`06` this round):
- G009 + G172 (same string, account.deleteOffline + history.pull.offline): bare `Συνδεθείτε` reads as sign-in; fixed to `Συνδεθείτε στο διαδίκτυο` (disambiguates from the correct sign-in `Συνδεθείτε ξανά` in session-expiry errors).
- G078/G079 (music.note/musicalnotes): `Νότα/Νότες` → `Μουσική νότα/Μουσικές νότες` (explicit `music`).
- G171 (history.matching): `αντίστοιχα` ("respectively") → `που ταιριάζουν` (author medium-confidence item; judge confirmed).
- G184 (history.search.hint): example `πρωινό τρέξιμο` → `πρωινό γυμναστήριο` (source fidelity: "morning gym").
- G217 (notes.editorPlaceholder): `Αγαπημένο` ("favorite") → `Αγαπητό` (vocative "dear").
- G237 (planner.markDone, TIGHT): `Σήμανση ως ολοκληρωμένη` → `Ολοκλήρωση` (nominal button style).
- G241 (planner.reopen, TIGHT): `Εκ νέου άνοιγμα` → `Επανάνοιγμα`.
- G282 (timer.compactStop, TIGHT): `Διακοπή και αποθήκευση χρονομέτρου` → `Διακοπή & αποθήκευση`.
- S01/S02 stringsdict branches: PASS, unchanged (`αντίστοιχη/αντίστοιχες εγγραφή/εγγραφές` with explicit noun is correct; only the bare adverb needed the fix).

Re-review: follow-up blind packet `review/14-bt-followup-input.md` (10 changed IDs, neutral context only — attested zero key/source leaks) → BT output `review/15-bt-output-followup.md` (all 10 restore source meaning, incl. verbatim `Dear diary...`) → re-judge verdicts `review/17-judge-verdicts-followup.md`: **9 PASS / 1 REVISE (G241), 0 BLOCK**.
G241 dispute resolution: v2 REVISE ordered `Επανάνοιγμα` → `Επανάνοιξη`, but its own rationale cited a correct BT (`Reopening`) and `άνοιξη` denotes the spring season. Single focused tie-break with the same calibrated judge: `TIEBREAK: G241 | KEEP-A` — `Επανάνοιγμα` correctly derives from deverbal `άνοιγμα` of `ανοίγω`. Final form kept: `Επανάνοιγμα`.

4.3 CLOSED (prep): zero unresolved blockers across 318 rows (316 strings + S01/S02). Outcome labeled **LLM-reviewed, not native-verified**. Tasks 2.1/2.2/4.1/4.2/4.3 stay UNCHECKED per draft-stage convention (nothing registered under `el.lproj/`; wiring/shipment still gated on the German-pilot rebase per task 1.2) — evidence lives in `review/`.
