# 05 — Synthetic contextual reviewer packet (judge input scaffolding, NOT a verdict)

> Synthetic data only — every example below is invented for review context, no user text.
> Full EN source + IT candidate live in `04` (same opaque IDs). Judge (family C) fills
> per-key verdicts (pass/revise/block + reason + proposed fix) over source × candidate ×
> back-translation (`06` output) after calibrating on the #241 planted blockers.
> Length ratios are EN-char vs IT-char estimates from the draft (1.3× = review flag, never fail).

## How to use

1. Calibrate judge on #241 planted-blocker sample FIRST (must catch all before full pass).
2. Judge pass over IT-0001..IT-0316: verdict + reason + fix per key; re-review rewritten keys only.
3. Tight-surface keys (flagged TIGHT below) additionally need rendered proof in `/tmp` at shipment.

## Surface map + per-key context

### A. Launch / Welcome / guest (IT-0001..IT-0022)

| ID | Surface | Context / constraint | Flag |
|---|---|---|---|
| IT-0001 | App name | Never translated | — |
| IT-0002 | Welcome tagline | Marketing one-liner under brand mark | WATCH (tone) |
| IT-0003/0023 | Continue with Email (Welcome + email sheet) | Must match each other; infinitive | — |
| IT-0004 | Auth gate title | Full-screen gate headline | WATCH |
| IT-0005..0008 | Guest CTA + sync note + Profile guest rows | `02` glossary: account/sync/dispositivo | — |
| IT-0009..0011 | Guest erase confirm | Destructive; *definitivamente* required; longest message in file | TIGHT (sheet width) |
| IT-0012..0021 | Sync-enrollment sheet + 5 error states | Errors must stay distinguishable (preparing/in-progress/no-dataset/cancelled/unavailable) | — |
| IT-0022 | Dormant resume banner | `%@` = activity name (user text, never translated) | — |

### B. Auth: email + OTP + Apple (IT-0024..IT-0033, IT-0083..IT-0084)

| ID | Surface | Context / constraint | Flag |
|---|---|---|---|
| IT-0024..0026 | Email sheet | `Email` field label stays `Email` | — |
| IT-0027..0032 | OTP sheet + VoiceOver | `%d`/`%ds` args preserved; `codeLabel`/`codeHint` are VoiceOver strings | A11Y |
| IT-0083 | Apple overlay label | Apple-mandated wording; spoken title for hidden native control | A11Y, DO-NOT-REWORD without Apple check |
| IT-0084 | Apple error banner | Falls back to generic only if code unknown | — |

### C. Account / deletion (IT-0034..IT-0057)

- Longest legal-weight copy in the app. `Elimina` (account) vs `Cancella` (local data) distinction
  from `02` must hold in every row. Confirm titles use infinitive (`Eliminare…?`, `Cancellare…?`,
  `Uscire…?`). `relay` stays untranslated. TIGHT: confirm messages wrap in sheet; check at
  accessibility sizes at shipment.

### D. Validation fragments + server errors (IT-0058..IT-0082, IT-0219..IT-0221)

- Fragments compose at runtime (`prefix + rule`): `L'email deve` + `essere…` / `contenere…`;
  `Il codice deve` + `essere…`. Judge must read composed sentences, not fragments alone.
- `error.*` codes map from `ErrorLocalization`; `unknown` fallback text must remain generic.
- Apple-path codes (IT-0081/0082) currently fall back to generic banner per project-context —
  draft keeps specific text ready; behavior unchanged.

### E. Timer / Recents / Live Activity (IT-0085..IT-0107)

| ID | Surface | Context / constraint | Flag |
|---|---|---|---|
| IT-0085/0086 | Start/Stop buttons | Short imperatives `Avvia`/`Ferma`; most-tapped strings | TIGHT |
| IT-0087 | Stop hint (a11y) | VoiceOver hint | A11Y |
| IT-0088/0089 | Idle prompt + placeholder | Placeholder is the empty-field question | TIGHT (field width) |
| IT-0094/0095 | Recents header + empty hint | Fixed-height Recents area | TIGHT |
| IT-0096 | Select %@ (a11y) | `%@` = activity name | A11Y |
| IT-0097/0098 | Compact (Live Activity / widget) | Rendered by the system, small | TIGHT, APPEX |
| IT-0099/0100 | Started stamps | `%@` = system time | — |
| IT-0101..0106 | Start-time editor | Sheet rows; forward-shift rows are long | TIGHT (editor rows) |
| IT-0107 | Saved card (appex) | Extension bundle copy | APPEX |

### F. Shell: tabs / Profile (IT-0108..IT-0129)

- Tabs: `Traccia` / `Cronologia` / `Analisi` — `Analisi` is the fit-risk choice (alternative
  *Statistiche* is longer); rendered tab-bar proof required at shipment.
- `Esci` (IT-0113) is the clipped-row exception. `%@ fa` (IT-0117) prepends system relative time.
- Debug/Internal suffixes stay English (universal technical terms, ru precedent).

### G. History / search (IT-0130..IT-0158, stringsdict)

- Day labels, `tracciato` total suffix, `con note` indicator, `corrispondenti` summary fragment.
- Search hint IT-0144: ONLY the `Esempio:` prefix translates; every qualifier/field/date/operator
  token stays English (parity tests enforce). Judge must byte-check keywords.
- Diagnostics IT-0146..IT-0155: `"%@"`, `\"`, `\\`, `HH:MM`, `d/h/m/s`, `A..B`, `AND/OR`, `-has:`
  tokens preserved. TIGHT: hint + summary + pinned header at default + accessibility sizes.
- stringsdict branches IT-0317 (one) / IT-0318 (other) from `03` — opaque IDs for the two
  plural branches (the key itself is stringsdict-only, absent from `Localizable.strings` on disk).

### H. Insights (IT-0159..IT-0167)

- `IT-0165` footnote is the known tight one-liner — primary 1.3× review candidate;
  semantic accuracy decides, length alone never fails. Empty states impersonal (`Niente tracciato…`).

### I. Editors: log-time / entry / name / notes (IT-0168..IT-0197)

- Confirm labels distinguish add vs save (`Aggiungi voce` / `Salva voce` / `Salva categoria`).
- Dismiss X labels `Chiudi` (a11y). `es. Palestra` mirrors `e.g.` pattern (lowercase `es.`).
- `notes.editorSubtitle`/`counter` keep `%@ • %d/2000` and `%d/2000` byte-identical.
- Stop-decision sheet (IT-0194..0197): title + message + two actions; TIGHT at large text.
- Placeholders: `Note facoltative` (collapsed) vs `Caro diario...` (expanded) must stay distinct.

### J. Seeds (IT-0198..IT-0205)

`Lavoro, Hobby, Sport, Studio, Relax, Sonno, Intrattenimento, Cibo` — seed only for NEW
`it`-first datasets; switching language never reseeds (design §6, test + QA at shipment).

### K. Undo / Categories / Category editor (IT-0206..IT-0234)

- Undo chip VoiceOver (`Selezionato, %d di %d` — positional order natural in IT, no reorder needed).
- `%@ verrà rimossa…` (IT-0217): feminine agreement with *categoria*; `%@` = category name.
- Icon-unavailable notice (IT-0227) is long; TIGHT in editor sheet.
- `category.nameTooLong` states the 60-char limit as words (no arg).

### L. Catalog icons (IT-0235..IT-0300, all A11Y)

VoiceOver names for the 66-symbol set. Short noun phrases; no verbs. Loanwords kept where
IT Apple usage keeps them (`Yoga`, `Tennis`, `Film`, `Computer desktop`, `Controller di gioco`).
Full list in `04`; judge spot-checks against prior locales for consistency, not word-for-word match.

### M. Planner (IT-0301..IT-0316)

- `La mia giornata` title; feminine agreement throughout (`Completate`, `completata`, `Nuova`,
  `Nessuna attività`). `%@`-free except progress (`%1$d di %2$d` positional kept) and name-too-long
  (`%lld` kept). IT-0316 mirrors EN's missing terminal period deliberately.
- `Prima ferma il timer.` (blocked-start) and `Non puoi eliminare l'attività in corso`
  (delete-running) are user-blocking messages — judge BLOCK bar applies to any ambiguity here.

## Quote / apostrophe convention (judge decision point)

- EN disk uses U+2019 in IT-0017/IT-0025 and curly “ ” in IT-0190; shipped locales carry zero
  U+2019 and mirror curly “ ” only for the quoted placeholder (es/pt) or locale convention (ru « »).
- IT candidate: ASCII `'` for elisions (standard in `.strings`, avoids encoding risk) and curly
  “ ” in IT-0190 mirroring EN/es-419/pt-BR. Alternative for the judge: caporali «%@»
  (traditional Italian). Either is defensible; judge picks one and applies it consistently.

## Length-flag estimate (char ratio IT/EN from draft; rendered proof decides)

- Over 1.3× (review-flagged, not failed): IT-0011, IT-0013, IT-0038, IT-0043, IT-0045, IT-0116,
  IT-0122, IT-0125, IT-0165, IT-0177, IT-0195, IT-0217, IT-0227.
- Judge resolves on semantic accuracy + actual fit; screenshots stay in `/tmp`, never committed.
