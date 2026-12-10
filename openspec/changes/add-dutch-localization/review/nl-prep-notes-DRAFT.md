# Dutch (nl) — gated prep notes (DRAFT, non-shipping)

Status: **prep only**. German shared policy (#287 / #306) has NOT landed on
`origin/main` (verified 2026-12-07: no German change on `origin/main`;
`origin/main` tip `9f978e8f`; this branch `52682d1e` already based on it,
clean, tracking `origin/opsx/add-dutch-localization`, PR #303 OPEN base `main`).
Per task 1.1 / spec follow-up gate: **no shared wiring, no shipment, no
`nl.lproj` registration, no `tasks.md` checkbox changes** until the pilot
policy lands. No simulator/Xcode while gated. No backend changes (out of scope).

## 1. Research re-confirm (shared bundle, no rerun)

Proposal + design already record the shared verified Context7 bundle via parent
#241 (ICU/CLDR plurals + numbering + fallback; HIG localization — text length,
date/number formats, Dynamic Type; SwiftUI iOS 18 SDK — locale environment,
formatting, testing; ActivityKit iOS 18 SDK — Live Activities layouts,
attributes, system clock). Re-confirm result: citation block present in both
`proposal.md` (Research) and `design.md` (§Context); no rerun needed or run.
At execution, cite current direct Apple/CLDR sources by name where helpful
(CLDR `nl` plural rules; HIG localization; SwiftUI formatting; ActivityKit) —
no URLs recorded here to avoid stale links. Formatter identity/type pins and
model-family identities resolve from the landed pilot policy at follow-up
(design §Open Questions).

## 2. Key inventory (read-only, current tree)

- `en.lproj/Localizable.strings`: **316** `"key" = "value"` lines (source of
  parity scope; exact count re-derived at execution with the same grep).
- `L10n` enum (`Localization/String+Localized.swift`): `case` lines across
  `Localization/*.swift` ≈ **250** (includes seed + error-mapping cases; exact
  `allCases` assertion owned by `LocalizationTests` — do NOT hand-edit totals).
- Plural `stringsdict`: single entry **`history.search.summary` → `entries`**
  with per-locale CLDR variants (`en` one/other; `ru` one/few/many/other;
  `zh-Hans` other only; `es-419`/`pt-BR` one/other). **nl plan: one/other**
  (CLDR `nl`: `one` for n=1, `other` otherwise — integer and decimal 1.0 both
  `other` in CLDR; mirror the `en` shape, verify variant selection at runtime
  per task 2.2).
- Starter seeds: 8 names via `L10n.categorySeed{Work,Hobby,Sport,Education,
  Relax,Sleep,Entertainment,Food}` → `String.starterCategoryNames`, seeded per
  account/guest file by `LocalStore.seedStarterCategoriesIfNeeded(names:)` in
  `starterCategoryIcons` order. Fresh `nl` names ship at execution; language
  switch never renames/reseeds (tasks 4.1/4.2).
- Catalog icon names: fixed icon set in `LocalStore.starterCategoryIcons`
  (curated 66-symbol catalog; 8 sports values hidden from new selection but
  valid) — icon *names* travel with the bundle scope per task 2.1, icons
  themselves unchanged.
- Formality-review set: **27** lines containing `you`/`your` (auth, guest,
  sync-enrollment, account deletion, error pleasers, Apple sign-in). Default
  `je`; per-key `je`/`u` recorded in the report (spec scenario).
- Extension scope: `LifioLiveActivities` reads the same bundle; timer keys
  (`timer.start/stop/stopHint/idlePrompt/namePlaceholder/saved/saving/running/
  ready/chooserRecent/recentsEmptyHint/selectActivity/compactStop/
  compactRunning/startedAt/startedYesterday/...`), OTP VoiceOver copy
  (`otp.codeLabel`, `otp.codeHint` — was hardcoded, now localized), Apple
  overlay label (`appleSignIn.title`).
- `project.yml` currently wires 5 lproj paths (en/ru/zh-Hans/es-419/pt-BR);
  `nl.lproj` wiring is **deferred to post-gate** (task 2.1).

## 3. Netherlands Dutch glossary + je/u register (DRAFT candidates, adjudicate at execution)

- Register: informal **`je`** default everywhere; **`u`** only where the EN
  source is explicitly formal (to be judged per key; none presumed formal —
  error pleasers like "Please try again" take neutral `je`-form imperatives,
  not `u`). The 27-key formality set above is the review list.
- Netherlands (never Flemish `nl-BE`) spelling/word choice. Draft seed
  candidates for the translator family (NOT decisions — each adjudicated with
  confidence + risk):
  - Work → Werk; Hobby → Hobby; Sport → Sport; Education → Opleiding;
    Relax → Ontspanning; Sleep → Slaap; Entertainment → Amusement;
    Food → Eten
  - Start → Start; Stop → Stop; Save → Bewaar; Cancel → Annuleer;
    Delete → Verwijder; History → Geschiedenis; Insights → Inzichten;
    Today → Vandaag; Search → Zoek; Try again → Probeer opnieuw;
    Sign in → Inloggen; Sign out → Uitloggen
- Compound rule: Dutch multi-word labels become **single closed compounds**
  (no spaces/hyphens unless readability forces it): e.g. time-entry concepts
  as one word. Tight surfaces get first review priority (§4).

## 4. Compound sizing + 1.3× flag (German-calibrated semantics)

- Flag: key > 1.3× EN source length → **flagged for review, never auto-rejected**.
  Fail only on: truncation in Recents chips / History pinned header / Insights
  footnote, or unresolved blockers (spec scenario). Flagged keys rewritten for
  brevity (shorter synonym, ellipsis-safe phrasing), never overridden by LLM
  approval alone.
- Runtime QA matrix (post-gate, task 5.3): largest accessibility sizes on iPad
  + compact iPhone, VoiceOver pass, genuine Live Activity pixels (live session,
  never widget previews).

## 5. Locale formatting (nl-NL, system formatters only)

- Conventions under `nl-NL`: 24-hour time, day-month-year order, comma decimals,
  lowercase month/day names mid-sentence, Dutch relative-day words.
- All dates/time/count/duration via system formatters of the **pilot-specified
  identity/type** (no hardcoded patterns — task 3.1). Surfaces to verify per
  task 3.2: Track (elapsed, started-at), Recents, History (day labels, per-day
  totals, natural durations), Insights (period hero, row bars, footnote rule),
  Live Activities (system-clock-driven).
- Formatter-util owners: `Core/Utilities/TimeFormatter.swift`,
  `DurationFormatting.swift`, plus History/Insights views (full file list at
  execution; no code touched while gated).

## 6. Packet plan (three families, pinned + calibrated at execution)

- Pipeline per #241: translator → **blind** back-translator → reviewer/judge,
  three distinct independently pinned model families + calibrated judge.
- Blindness contract: BT family receives ONLY `bt-packet-nl` (opaque IDs +
  nl candidates, zero EN source, zero screen context, zero glossary). Screen/
  context packet goes ONLY to translator (source + context) and reviewer
  (source + candidate + back-translation + context). ID map
  (`opaque-id-map-nl.json`, generated at execution, sealed from BT family).
- No spend while gated: families pinned and packets run only after the pilot
  lands and this proposal is approved. No native-verifier gate (design
  decision; LLM-reviewed + runtime QA is acceptance).
- Screen/context packet outline (synthetic, built at execution): Track
  (timer states, name row, Recents chips, tag selector), History (day groups,
  totals, EntryRow + notes treatment, search + summary), Insights (period
  switch, lens toggle, rows, footnote), Profile/Account (guest footer, Enable
  sync sheet, sign-out/delete copy), auth (Welcome, email, OTP incl. VoiceOver
  labels, Apple overlay), Live Activity (Lock Screen + Dynamic Island). Each
  screen: purpose, visible-key list by real key, tight-surface flags.

## 7. Next steps (post-gate, in order)

1. Rebase onto `origin/main` containing the landed pilot; re-run affected
   checks; adopt pilot formatter identity/type + family pins.
2. Translator family: full `nl` candidates + starter names + stringsdict.
3. Emit opaque `bt-packet-nl` + sealed map; blind-BT family; reviewer family
   with 1.3× flag + risk list + per-key `je`/`u`.
4. Wire `nl.lproj` (app + extension targets), runtime QA matrix, genuine LA
   evidence; then tasks 6.x (FURPS, lints, both suites,
   `openspec validate --all --strict`).
