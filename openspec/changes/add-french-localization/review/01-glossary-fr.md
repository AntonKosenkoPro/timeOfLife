# Glossaire `fr` — France French (review-only candidate, v1)

Scope: France (`fr-FR` conventions). `fr-CA` explicitly out of scope. Status: candidate draft for the §4 three-family review; claims LLM-reviewed only after the judge pass, never native-verified.

## 1. Form of address (registre)

- **Vouvoiement everywhere user-directed prose appears:** `vous` / `votre` / `vos`, impératif pluriel (`Saisissez`, `Vérifiez`, `Réessayez`, `Connectez-vous`).
- **Buttons /composer / sheet actions use the infinitive** (platform convention): `Continuer`, `Annuler`, `Enregistrer`, `Ajouter`, `Supprimer`, `Synchroniser`, `Effacer`, `Réessayer`, `Renvoyer le code`.
- **Never `tu`.** Never mix infinitive and impératif for the same action across surfaces (single shared translation — see §2).
- **Impersonal system states stay adjectival:** `En cours`, `Prêt`, `Enregistré`, `Sans catégorie`.

## 2. Shared product-term glossary (one translation everywhere)

| EN term | FR (unique) | Notes |
|---|---|---|
| Lifio | Lifio | invariant, never translated |
| Track (tab) | Suivi | noun; verb forms → `suivre`/`suivi` only in prose |
| History | Historique | |
| Insights | Analyses | |
| Sync (noun/verb) | synchronisation / Synchroniser | `Enable sync` → `Activer la synchronisation`; `Sync now` → `Synchroniser`; `Syncing…` → `Synchronisation…` |
| entry / entries | entrée / entrées | |
| task / tasks | tâche / tâches | planner only; never `entrée` |
| category / categories | catégorie / catégories | |
| timer | minuteur | running surfaces; `Stop the timer first.` → `Arrêtez d’abord le minuteur.` |
| notes | notes (f.) | |
| account | compte (m.) | |
| device | appareil (m.) | `this device` → `cet appareil` |
| relay | relais (m.) | kept literal (sync plane term) |
| code (OTP) | code (m.) | `code à usage unique`, `code à 6 chiffres` |
| Sign in with Apple | Se connecter avec Apple | Apple official FR wording |
| guest (no account) | sans compte | `Continue without an account` → `Continuer sans compte` |
| local data | données locales (f.pl.) | |
| Live Activity | Live Activity | not translated (system surface name) |

## 3. Accents — full diacritics, no ASCII fallback

All `é è ê ë à â ä î ï ô ö ù û ü ç œ æ` written out. Never `e-mail` without accent issues: use **`e-mail`** (with hyphen, no accent) in French prose; `Email` label → `E-mail`. `p. ex.` (not `e.g.`), `AAAA-MM-JJ` for date-format help (not `YYYY-MM-DD`).

## 4. Punctuation / spacing (France typography)

- **Apostrophe:** U+2019 `’` everywhere inside French words (`l’appareil`, `d’une`, `aujourd’hui`, `c’est`). ASCII `'` appears ONLY inside format placeholders/qualifier syntax (`-has:`, `in:`) and code tokens.
- **Double punctuation (`: ; ! ?`) and `« »`:** preceded (and for `«`, followed) by a **real non-breaking space U+00A0** in this v1 draft. Narrow no-break U+202F before `; ! ? »` is the refined target — flagged as a judge question (rendering check on compact width at implementation, §2.3). Never a plain breaking space before double punctuation.
- **Ellipsis:** U+2026 `…` (`Chargement…`, `Synchronisation…`), never three ASCII dots.
- **Guillemets for quoted user/content tokens:** `« %@ »` (with NBSP inside). The one English-curly-quote source (`name.pickerNoMatchHint` “…“%@”…” ) becomes `« %@ »`.
- **Mid-dot separators in composed counters** (`%@ • %d/2000`): kept as-is (neutral separator, not a sentence).
- **Ranges/intervals:** en-dash style from source kept (`00:00–23:59`, `A..B` syntax tokens untouched).

## 5. Placeholders / syntax (verbatim identity — judge-enforced)

- `%@`, `%d`, `%ds`, `%lld`, `%1$d`, `%2$d`, `%#@entries@`, `%@ ago`-style order — identity AND type preserved; **positional reordering allowed only** as the landed common contract permits (German-owned; this draft keeps source order everywhere except `profile.lastSynced.ago` → `il y a %@` and `activity.savedWithDuration` → `%@ enregistré`, both order-preserving single-argument moves documented in the packet).
- Search qualifier keywords stay English verbatim: `in:`, `started:`, `ended:`, `duration:`, `has:`, `-has:`, `AND/OR`, `name, categories, notes`, `YYYY`→`AAAA` only in the human help gloss, syntax tokens unchanged.
- `d/h/m/s` duration units stay as syntax; day-bound `A..B, A..*, *..B` patterns untouched.

## 6. Plurals (CLDR `fr`)

French `one` covers 0 and 1 (`0 entrée`, `1 entrée`); `other` covers the rest. `many` (millions/milliards) not needed for the single `history.search.summary` key. Draft `stringsdict` mirrors the `en` one/other structure with French wording (`%d entrée correspondante` / `%d entrées correspondantes`). Date/time/interval/duration/count wording verified against system formatters at implementation (§2.3); this prep records the rule, not device evidence.

## 7. Tight-surface watchlist (synthetic-data screenshots deferred to implementation)

Recents chips, History pinned header, Insights footnote, `otp.resendCountdown`, planner progress line, search error strings. Packet §3 marks each with `tight: true`; rendered verification on compact iPhone + iPad at default/AX sizes happens post-gate (tasks 2.3/7.1), never claimed here.
