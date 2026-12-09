# Verification record — 2026-12-07 (non-shipping, gated)

Session: `lifio-implementer` on `opsx/add-french-localization` @ `fd05b613`.
Base: merge-base `HEAD` == `origin/main 9f978e8f` (fresh `git fetch origin`; already current, no rebase).

## Gate status (binding, tasks §1)

- German-owned common contract (#287) has NOT landed on `origin/main`
  (`git log --oneline origin/main`, top = `9f978e8f`, no localization-spec churn).
- Per tasks 1.3: §§2–6 preparation + non-shipping verification allowed;
  shared wiring/shipment (§7 landing, `project.yml` registration, shared-list
  conflict resolution, device QA, `/review`) stays BLOCKED until 1.1
  (rebase onto new `origin/main`, union of locales, adopt landed rules verbatim).
- **Tasks completed this session: 0. Overall: 0/19.** No `tasks.md` flips —
  every task as worded requires either the landed common contract or a
  shipping/device action. Nothing is claimed complete.

## Checks run (all scripts local, read-only except noted fix)

1. **Key parity:** `en.lproj/Localizable.strings` (316 keys) vs
   `review/02-fr-candidates.strings` (316 keys) — missing ∅, extra ∅.
2. **Placeholder identity/type:** all 316 keys — 0 mismatches; no non-positional
   reorders. The two documented single-argument moves
   (`profile.lastSynced.ago` → `il y a %@`,
   `activity.savedWithDuration` → `%@ enregistré`) keep identical specifier
   sequences, so they pass the current `formatSpecifiersMatchEN` normalizer
   AND any order-independent successor rule.
3. **No-English-leak / no-key-echo:** 11 identical-to-en values, all audited
   legitimate — `Lifio` (invariant), `Debug`/`Internal` (all four shipped
   locales also keep them untranslated — verified in `ru/es-419/pt-BR/zh-Hans`),
   `OK`, `Notes` (= French spelling), `Sport`/`Yoga`/`Tennis`/`Film`
   (= French spellings), two pure format patterns (`%@ • %d/2000`, `%d/2000`).
4. **Punctuation:** 0 ASCII apostrophes in French prose (U+2019 throughout);
   24 correct NBSP (U+00A0) before double punctuation, 0 breaking-space
   violations; `« %@ »` conversion applied; `•` separators and `A..B`/`in:`/`has:`
   syntax tokens untouched.
5. **Packet ↔ candidates ↔ blind-input consistency:** 316/316 keys in both
   JSON files, 0 candidate-text mismatches, opaque `FR-<hash>` IDs, no key-name
   or rationale leak into blind input. One false positive cleared: the string
   `Sign in with Apple` in blind input is the neutral *surface label* for the
   Apple-branded button, not a source-text leak.
6. **Packet handover completeness:** all 316 items carry
   key/surface/purpose/source/candidate/placeholders; 39 `tight: true` flags;
   every placeholder-bearing key has fixture values.
7. **stringsdict:** `fr` candidate mirrors `en` structure (`one`/`other` under
   `history.search.summary`); CLDR `fr` rule recorded (`one` covers 0/1).

## Fix applied (review-scoped only, 3 files)

- `notes.editorPlaceholder`: `Cher journal...` → `Cher journal…` (U+2026) —
  the branch glossary (§4) mandates `…`, already used 5× elsewhere in the same
  file; the ASCII form was the single outlier. Synced into
  `03-contextual-packet.json` + `04-blind-backtranslation-input.json`.
  Remaining `...` occurrences audited: English source + a doc path ellipsis only.

## §5 / §6 readiness (read-only inspection, edits deferred post-gate)

- **Tests:** `LocalizationTests` derives locales from the bundle and pins
  `expectedLocales = ["en", "es-419", "pt-BR", "ru", "zh-Hans"]`. Post-gate
  additive edit: insert `"fr"` in sorted position
  (`["en", "es-419", "fr", "pt-BR", "ru", "zh-Hans"]`) in BOTH `shippedLocales`
  and `appexShipsAllLocales` sets; no other test change needed (key/format/icon
  suites are locale-parametric; `L10n` 234 cases + 81 `catalogIcon.*` +
  `history.search.summary` stringsdict = 316, all covered by candidates).
- **Seeding:** `AppContainer.prepareAccountStore` → `String.starterCategoryNames`
  (`L10n.categorySeed*.text` in the active locale) →
  `seedStarterCategoriesIfNeeded(names:)` materializes once with a
  `category_starters_seeded` marker; records are never renamed on locale change
  (doc comment + marker logic). French seed + language-switch preservation need
  NO code change — device verification only, post-gate.
- **Wiring (post-gate):** add `fr.lproj` entries to `project.yml` app-target
  sources (line ~70 block) + appex `Localizable.strings` list (~line 315 block),
  `xcodegen generate`, never hand-edit `.pbxproj`. Sibling-conflict rule: union,
  never deletion.

## Explicitly NOT done (gated)

Shipping `fr.lproj`, `project.yml`/`LocalizationTests`/docs edits, `§4` family-B/C
execution (needs proposal approval + landed judge-calibration rules; no paid calls
made), simulator/device QA (gated + sibling serialization), `tasks.md` flips,
`/review`, screenshots (out of scope, #285).
