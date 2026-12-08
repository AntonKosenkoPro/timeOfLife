# Netherlands Dutch — glossary + review record (`add-dutch-localization`)

Implementer artifact mirroring the German pilot shape
(`openspec/changes/archive/2026-12-08-add-german-localization/review/de-glossary-and-report.md`)
for #290 under parent #241. The German shared policy has landed on
`origin/main` (#306); this change consumes that contract and adds only the
`nl` requirements.

## 1. Product profile

- Locale: `nl` (BCP-47, no script/region subtag). QA pins the **Netherlands
  region** (`nl_NL`): 24-hour times, day-first dates (`7 dec 2026`), comma
  decimals, CLDR `nl` plurals.
- Fallback: `nl-BE` devices fall back to `nl` (verified by unit pin
  `belgianRegionFallsBackToDutch`; no `nl-BE` `.lproj` ships).
- Review result class: **LLM-reviewed, never native-verified** (spec §52).

## 2. Register: `je` (informal), applied everywhere

Rationale: Lifio is a personal tracker with a peer-like voice (`Dear
diary...`, `What did you work on?`); Dutch consumer apps address the user
with `je`; `u` would clash with the warm tone in Track/History/Insights.
Declared once here, no per-screen exceptions:

- Imperatives in 2nd singular: `Ga`, `Vul`, `Voer`, `Probeer`, `Sluit`,
  `Maak`, `Stop`, `Kies`, `Herschik`.
- Possessives: `je/jouw` (`Je geschiedenis blijft…`, `Vul je
  e-mailadres in`, `Bestaande accountgegevens blijven behouden` — neutral
  possessive where Dutch prefers it).
- Neutral/error pleasers stay `je`-form imperatives (`Probeer opnieuw`,
  `Controleer je verbinding`, `Maak verbinding`), never `u`.
- VoiceOver hints: `Dubbeltik om te …` (matches Dutch VO convention).
- Formality scan (script-verified, current tree): **0 `u`/`uw`/`gij` forms**
  in all 316 candidates; 16 keys carry explicit `je`/`jouw`.

## 3. Orthography + typography

- Netherlands (never Flemish `nl-BE`) spelling and word choice throughout.
- Closed compounds for multi-word labels (`Starttijd`, `Tijdregistraties`,
  `Zoekopdracht`, `Accountopruiming`); readability-first spacing only where
  a closed form would obscure (`eenmalige code`, `%d cijfers`).
- `E-mail` with hyphen; `bijv.` for `e.g.`; `dubbeltik` for double-tap.
- Ellipsis `…` (single char, no preceding space for trailing progress:
  `Je account voorbereiden…`); 5 keys carry it, mirroring EN placement.
- No Dutch `„ "` quotes in current copy — cited UI/error terms keep the
  source quoting; ASCII `"` kept ONLY inside the search-diagnostic values
  where the syntax itself is ASCII (`history.search.error.quote`, pinned by
  `historySearchDiagnosticKeywords`).
- Search qualifier keywords, field identifiers, units, and date/number
  syntax stay **English** (`in:`, `started:`, `AND/OR`, `-has:`, `HH:MM`,
  `d/h/m/s`) — pinned by `LocalizationTests`; only `Example:` →
  `Voorbeeld:` and surrounding prose translated.

## 4. Loanwords kept (deliberate, documented)

- `Track` loanword kept for the tab (tight surface; reviewer to confirm),
  matching the capture family without the route/track ambiguity.
- `Sync`/`synchroniseren` mixed by surface: `synchronisatie` in prose
  (`Synchronisatie inschakelen`), short forms where Dutch is shorter.
- `Account`, `Timer`, `relay` (deliberate product term, both footers),
  `Internal` version marker kept untranslated (all shipped bundles keep
  `Internal`, as in German G129).
- `Log in met Apple` (Apple NL wording) for the overlay label;
  `Inloggen met Apple is mislukt` for Apple-path errors.
- `Recent` for `timer.chooserRecent` (reviewer to confirm vs `Recenten`).

## 5. Tight-surface short-label preferences

Fixed-width or fixed-height surfaces get the shortest accurate form,
never clipping:

- Tabs: `Track` / `Geschiedenis` (1.71× — TIGHT, truncation watch) /
  `Inzichten`.
- History pinned headers: `Vandaag` / `Gisteren`; totals via
  `geregistreerd` / `overeenkomende`.
- Insights footnote (full-width, must not wrap past two lines at AX3):
  `Een registratie met meerdere categorieën telt volledig mee voor elk
  ervan.` (76 chars vs EN 60, 1.27× — below the flag threshold).
- Insights period segments: `Vandaag` / `Deze week` / `Alles` (tight
  segmented control; `All time` → `Alles` for width).
- Recents: header `Recent`; category seeds ≤ 11 chars (`Ontspanning` is the
  longest at 11 — icon-adjacent chips wrap, never truncate).
- Live Activity: `Stop` (tab-identical short form), `Timer stoppen en
  bewaren`, `Bewaard %@` — fixed banner/Island surfaces.
- Auth/destructive actions keep full accuracy and wrap
  (`Account en lokale gegevens verwijderen` is a full-width destructive
  button, not a fixed label); `Wis` is the short destructive confirm
  (`profile.eraseConfirm`).
- Form bars use the commit-CTA family: `Registratie toevoegen` /
  `Registratie bewaren` / `Categorie bewaren` (all TIGHT by construction —
  autosizing bars, none fixed-width).

## 6. Starter categories (product strings, in-app)

Werk, Hobby, Sport, Opleiding, Ontspanning, Slaap, Amusement, Eten
(in creation order; persona/entry fiction stays in #285 and is NOT used
here). `Sleep` → Slaap (not `Slapen`); `Relax` → Ontspanning;
`Entertainment` → Amusement; `Education` → Opleiding.

## 7. Translation provenance (task 2.3 — family A, declared)

- Translator: single model `muse-spark` (this session), Dutch-proficient
  generalist — NOT an independent translation house. Role declared here
  per the design's deviation rule.
- Confidence: HIGH for the bulk of keys (direct equivalents, platform
  terms, error strings mirroring EN structure); MEDIUM for product-voice
  latitude keys: `welcome.tagline`, `timer.namePlaceholder`,
  `notes.editorPlaceholder`, `tab.track`, `timer.chooserRecent`,
  `history.tracked`, `history.matching`, `insights.*` voice,
  `logTime.title`, `planner.*` voice (`Voeg toe`, `Bewaar`,
  `Herschikken`), `catalogIcon.tag→Label`, `track.resumeDormant`.
- Register declaration: `je` (this file, §2); `u` nowhere — none of the
  27 formality keys has an explicitly formal EN source.
- Per-key `je` choice is recorded in the translator packet
  (`translator-packet-nl-DRAFT.md`, `je` markers); the judge packet
  (`review/judge-packet-nl.md`) carries source + candidate + area context
  per key for the independent reviewer.

## 8. Calibration + independent roles (task 5.1 — packets ready, verdicts pending)

**Not run in-session — the independent-review gate is NOT waived and NOT
transferred:**

- The Dutch bundle in this change is **complete but not independently
  LLM-reviewed**. Mechanical checks below verify structure, never
  linguistic quality, and neither this session nor any approval waives the
  three-family gate. No deviation is approved.
- Blocker (exact): this session reaches exactly one model family —
  `muse-spark` (this translator, also the configured agent family). No
  second independent family is configured for blind back-translation, and
  the spec-default judge `openai/gpt-6.2-sol#high` is not among the
  configured models — so the BT and judge roles cannot be filled
  independently in-session, and calibration cannot start. A partial
  two-role pass was deliberately NOT run: without an independent judge it
  cannot unlock the gate. A self-made back-translation would not be blind
  and a self-judge would not be independent — both omitted rather than
  fabricated. Task 5.1 stays open; the PR stays draft until the separate
  review run below completes.
- What the separate review run needs (artifacts staged in this change):
  1. Source + candidate package: `en.lproj/Localizable.strings` (316
     keys) + `nl.lproj/Localizable.strings` + `nl.lproj/Localizable.stringsdict`
     + glossary §§1–6 of this file (register, profile, tight-surface rules).
  2. Blind back-translation packet (family B, genuinely distinct family):
     `review/bt-packet-nl.md` — candidate + neutral context ONLY (opaque
     IDs, no EN source, no key names, no rationale; 0 key-name leaks
     script-verified).
  3. Calibration set (family C judge, default `openai/gpt-6.2-sol#high`
     only if independent of families A and B, else record replacement):
     seeded Arabic + Japanese sample with planted blockers (wrong action,
     placeholder, plural, bidi ambiguity); the full pass starts only after
     the judge catches every planted blocker.
  4. Adjudication input: `review/judge-packet-nl.md` (316 keys + 2 plural
     branches: source, candidate, area context, TIGHT flags; BT column
     empty pending family B). Adjudication report: per-key provenance
     (source, candidate, back-translation), risk, verdict (pass/revise/block),
     re-review of rewritten keys, length measurements for every >1.3× key.
     Fixtures synthetic; no other project content in the packets; no paid
     services, no personal/test PII.
- Mechanical gates run in-session (structure only, all evidence-backed):
  316/316 key parity across seven bundles (`plutil -lint` + key/order
  diff), format-argument identity/type multiset check per key (order-independent
  test covers positional moves), stringsdict one/other CLDR shape,
  Netherlands-region date/time/duration unit tests, full iOS + backend
  verification suites, rendered-fit smoke (task 5.2).

## 9. Length-gate disposition (task 5.1 — mechanical part ONLY)

98/316 keys exceed 1.3× EN (expected for Dutch compounds; full table
below). Every "PASS" below is a MECHANICAL pass (key present, format args
intact, surface fits by construction) — NOT linguistic approval, which
only the independent three-family review can give:

- 14 flagged keys render in TIGHT surfaces — all are autosizing buttons,
  bars, chips, or short labels, none fixed-width: `planner.add` (sheet
  button), `profile.syncNow` (row button), `entry.confirmAddLabel` /
  `entry.confirmSaveLabel` / `categoryEditor.confirmSaveLabel` (form
  bars), `profile.eraseConfirm` (destructive confirm `Wis`),
  `planner.save` (editor bar), `tab.history` (tab),
  `history.day.today` (pinned header), `history.tracked` /
  `history.matching` (total-line words), `insights.period.*` (segments),
  `history.search.clear` (button), `entry.deleteConfirm` /
  `delete.category.*` (confirms), `manage.categories.add`,
  `planner.markDone` / `planner.reorder`. Mechanical verdict: PASS on
  structure; rendered fit confirmed in smoke (task 5.2) at default + AX
  sizes.
- Fixed-width-adjacent surfaces (`tab.*`, day headers, totals, footnote,
  `timer.chooserRecent`) are short or below threshold. Mechanical verdict:
  PASS.
- Remaining flagged keys are prose/errors/alerts that wrap. Mechanical
  verdict: PASS on structure; spot-checked in smoke.
- Zero keys render truncated in Recents / History pinned header /
  Insights footnote (must-fix gate): nothing rewritten on mechanical
  grounds; any rewrite the independent judge orders will be re-run
  through it.

## 10. Flagged-key table (source, candidate, ratio, surface)

| ratio | key | EN | NL | surface |
| --- | --- | --- | --- | --- |
| 2.67 | `planner.add` | Add | Voeg toe | TIGHT |
| 2.36 | `syncEnrollment.title` | Enable sync | Synchronisatie inschakelen | TIGHT |
| 2.36 | `profile.enableSync` | Enable sync | Synchronisatie inschakelen | TIGHT |
| 2.33 | `entry.confirmAddLabel` | Add entry | Registratie toevoegen | TIGHT |
| 2.20 | `category.seed.relax` | Relax | Ontspanning |  |
| 2.12 | `profile.syncNow` | Sync now | Nu synchroniseren | TIGHT |
| 2.12 | `entry.namePlaceholder` | e.g. Gym | bijv. Sportschool |  |
| 2.00 | `history.syncError.title` | Sync failed | Synchroniseren mislukt |  |
| 2.00 | `entry.editTitle` | Edit entry | Registratie bewerken | TIGHT |
| 1.90 | `planner.noMatch` | No matches | Geen overeenkomsten |  |
| 1.90 | `entry.confirmSaveLabel` | Save entry | Registratie bewaren | TIGHT |
| 1.89 | `planner.markDone` | Mark done | Markeer als klaar | TIGHT |
| 1.88 | `profile.syncing` | Syncing… | Synchroniseren… |  |
| 1.86 | `history.tracked` | tracked | geregistreerd | TIGHT |
| 1.78 | `syncEnrollment.error.unavailable` | Sync setup is unavailable. Try again. | De synchronisatie-instelling is niet beschikbaar. Probeer opnieuw. |  |
| 1.76 | `syncEnrollment.error.cancelled` | Sync setup was cancelled. | De synchronisatie-instelling is geannuleerd. |  |
| 1.75 | `history.matching` | matching | overeenkomende | TIGHT |
| 1.75 | `categoryEditor.iconLabel` | Icon | Symbool |  |
| 1.74 | `profile.syncError` | Sync failed. Try again. | Synchroniseren mislukt. Probeer opnieuw. |  |
| 1.73 | `otp.resend` | Resend code | Code opnieuw sturen | TIGHT |
| 1.71 | `tab.history` | History | Geschiedenis | TIGHT |
| 1.68 | `history.search.noResults` | No matching entries | Geen overeenkomende registraties |  |
| 1.67 | `syncEnrollment.retry` | Try again | Probeer opnieuw | TIGHT |
| 1.67 | `profile.lastSynced.ago` | %@ ago | %@ geleden |  |
| 1.67 | `catalogIcon.washer` | Washer | Wasmachine |  |
| 1.67 | `catalogIcon.tag` | Tag | Label |  |
| 1.64 | `manage.categories.emptySubtitle` | Add one to tag your entries. | Voeg er een toe om je registraties te labelen. |  |
| 1.61 | `entry.deleteTitle` | Delete this entry? | Deze registratie verwijderen? |  |
| 1.60 | `validation.email.prefix` | Email must | E-mailadres moet |  |
| 1.60 | `entry.notesLabel` | Notes | Notities |  |
| 1.60 | `catalogIcon.phone` | Phone | Telefoon |  |
| 1.59 | `guest.deleteLocalData` | Delete local data | Lokale gegevens verwijderen | TIGHT |
| 1.59 | `account.deleteLocalData` | Delete local data | Lokale gegevens verwijderen |  |
| 1.58 | `manage.categories.add` | Add category | Categorie toevoegen | TIGHT |
| 1.58 | `history.search.clear` | Clear search | Zoekopdracht wissen | TIGHT |
| 1.57 | `planner.reorder` | Reorder | Herschikken | TIGHT |
| 1.56 | `otp.resendCountdown` | Resend code in %ds | Code opnieuw sturen over %ds |  |
| 1.56 | `history.hasNotes` | has notes | heeft notities |  |
| 1.56 | `guest.deleteLocalDataConfirmTitle` | Delete local data? | Lokale gegevens verwijderen? | TIGHT |
| 1.55 | `otp.sentTo` | Enter the 6-digit code sent to %@ | Voer de 6-cijferige code in die naar %@ is gestuurd |  |
| 1.50 | `undo.selected` | Selected | Geselecteerd |  |
| 1.50 | `planner.save` | Save | Bewaar | TIGHT |
| 1.50 | `planner.emptyHint` | No tasks yet. Add one below. | Nog geen taken. Voeg er hieronder een toe. |  |
| 1.50 | `history.search.notesLabel` | Notes: | Notities: |  |
| 1.50 | `entry.deleteConfirm` | Delete | Verwijder | TIGHT |
| 1.50 | `delete.category.confirm` | Delete | Verwijder | TIGHT |
| 1.50 | `categoryEditor.save` | Save | Bewaar | TIGHT |
| 1.48 | `account.deleteFailedTitle` | Couldn't delete account | Account kon niet worden verwijderd |  |
| 1.47 | `validation.otp.rule.invalid` | be a 6-digit code | een 6-cijferige code zijn |  |
| 1.45 | `profile.guestFooter` | Your history stays on this device until you enable sync. | Je geschiedenis blijft op dit apparaat staan totdat je synchronisatie inschakelt. |  |
| 1.44 | `planner.editorTitle` | Edit task | Taak bewerken | TIGHT |
| 1.44 | `entry.staleError` | This entry changed elsewhere. Dismiss and reopen it, then try again. | Deze registratie is elders gewijzigd. Sluit deze en open hem opnieuw, en probeer het dan nog eens. |  |
| 1.43 | `welcome.syncOptionalNote` | An account is only needed to sync across devices. | Een account heb je alleen nodig om tussen apparaten te synchroniseren. |  |
| 1.43 | `syncEnrollment.error.noDataset` | There is no on-device history to import. | Er is geen geschiedenis op dit apparaat om te importeren. |  |
| 1.42 | `undo.notSelected` | Not selected | Niet geselecteerd |  |
| 1.42 | `notes.stopDecisionReview` | Review Notes | Notities bekijken |  |
| 1.40 | `timer.startToday` | Today | Vandaag |  |
| 1.40 | `timer.saved` | Saved | Bewaard |  |
| 1.40 | `planner.composerPlaceholder` | Add a task | Taak toevoegen |  |
| 1.40 | `notes.stopDecisionDiscard` | Discard Changes | Wijzigingen verwerpen |  |
| 1.40 | `insights.period.today` | Today | Vandaag | TIGHT |
| 1.40 | `history.day.today` | Today | Vandaag | TIGHT |
| 1.40 | `categoryEditor.delete` | Delete category | Categorie verwijderen | TIGHT |
| 1.39 | `validation.emailEmpty` | Email is required. | E-mailadres is verplicht. |  |
| 1.38 | `categoryEditor.editTitle` | Edit category | Categorie bewerken | TIGHT |
| 1.38 | `profile.eraseLocalData` | Erase local data | Lokale gegevens wissen | TIGHT |
| 1.38 | `planner.createTitle` | New task | Nieuwe taak | TIGHT |
| 1.38 | `logTime.title` | Log Time | Tijd loggen | TIGHT |
| 1.38 | `history.logTime` | Log time | Tijd loggen |  |
| 1.38 | `delete.category.title` | Delete category? | Categorie verwijderen? | TIGHT |
| 1.38 | `catalogIcon.stroller` | Stroller | Kinderwagen |  |
| 1.38 | `catalogIcon.keyboard` | Keyboard | Toetsenbord |  |
| 1.37 | `account.cleanupRetryMessage` | Your account was deleted, but some local data could not be removed. Retry cleanup now. | Je account is verwijderd, maar sommige lokale gegevens konden niet worden verwijderd. Probeer de opruiming nu opnieuw. |  |
| 1.37 | `history.pull.offline` | You're offline. Connect and try again. | Je bent offline. Maak verbinding en probeer opnieuw. |  |
| 1.35 | `profile.eraseLocalDataConfirmTitle` | Erase local data? | Lokale gegevens wissen? |  |
| 1.33 | `track.resumeDormant` | Resume %@ | %@ hervatten |  |
| 1.33 | `timer.selectActivity` | Select %@ | Selecteer %@ |  |
| 1.33 | `syncEnrollment.cancel` | Cancel | Annuleer | TIGHT |
| 1.33 | `signOut.cancel` | Cancel | Annuleer | TIGHT |
| 1.33 | `profile.eraseCancel` | Cancel | Annuleer |  |
| 1.33 | `planner.title` | My Day | Mijn dag | TIGHT |
| 1.33 | `otp.codeHint` | Double tap to edit | Dubbeltik om te bewerken |  |
| 1.33 | `logTime.cancel` | Cancel | Annuleer | TIGHT |
| 1.33 | `categoryEditor.createTitle` | New category | Nieuwe categorie | TIGHT |
| 1.33 | `categoryEditor.cancel` | Cancel | Annuleer |  |
| 1.33 | `catalogIcon.dog` | Dog | Hond |  |
| 1.33 | `catalogIcon.car.fill` | Car | Auto |  |
| 1.33 | `account.identityFooter` | Signing out keeps this device's data. Signing back in restores it. | Bij uitloggen blijven de gegevens op dit apparaat bewaard. Opnieuw inloggen herstelt ze. |  |
| 1.33 | `account.deleteOffline` | You are offline. Connect and try again. | Je bent offline. Maak verbinding en probeer opnieuw. |  |
| 1.32 | `timer.idlePrompt` | Enter an activity name to start | Voer een activiteitsnaam in om te starten |  |
| 1.32 | `account.thisDeviceFooter` | Removes only this account's data from this device and signs you out. Synced data stays on the relay. | Verwijdert alleen de gegevens van dit account van dit apparaat en logt je uit. Gesynchroniseerde gegevens blijven op de relay staan. |  |
| 1.32 | `welcome.tagline` | Personal time tracker. | Persoonlijke tijdregistratie. |  |
| 1.32 | `profile.lastSynced.justNow` | Less than a minute ago | Minder dan een minuut geleden |  |
| 1.32 | `manage.categories.editHint` | Double-tap to edit. | Dubbeltik om te bewerken. |  |
| 1.31 | `profile.eraseLocalDataConfirmMessage` | This permanently deletes all categories, entries, and pending sync data on this device, and signs you out. | Hiermee verwijder je alle categorieën, registraties en openstaande synchronisatiegegevens op dit apparaat definitief, en word je uitgelogd. |  |
| 1.31 | `account.deleteConfirm` | Delete account and local data | Account en lokale gegevens verwijderen | TIGHT |
| 1.31 | `categoryEditor.confirmSaveLabel` | Save category | Categorie bewaren | TIGHT |
| 1.30 | `history.search.error.quote` | Unfinished quote. Close every \" and use \\\" or \\\\ inside phrases. | Niet-afgesloten aanhalingsteken. Sluit elke \" af en gebruik \\\" of \\\\ in woordgroepen. |  |

## 11. OTP email language (verified, no change)

- `backend/internal/email/sender.go`: single English OTP template
  (`Your verification code is:` + code on its own line for `.oneTimeCode`
  autofill), overridable only via `OTP_EMAIL_TEMPLATE` env. `otp/request`
  carries no device-locale negotiation, so `nl` devices receive the same
  English email as all shipped locales — unchanged behavior, no
  Dutch-specific gap.
- No follow-up issue filed: server-side email localization is a
  change-declared non-goal and Dutch adds no new requirement beyond the
  shipped locales. Revisit only if the owner scopes multilingual
  transactional email separately.
- #285 (screenshots/listings) untouched; no binaries committed (captures
  stay in `/tmp` or attachments per the no-binaries rule).

## 12. Formatter identity as consumed (tasks 3.1/3.2)

No hardcoded display `dateFormat` in production code (re-verified against
post-German `origin/main`; the sole `dateFormat` hit is the
screenshot-request filename stamp, not user-facing copy). `nl` inherits
`nl-NL` conventions through the pilot-specified system formatter
identities, pinned by unit tests:

- Display dates: `DateFormatter` `.medium`/none, ambient locale
  (`HistoryViewModel.dayLabel`, `LogTimeViewModel.dateText`).
- Relative time: `RelativeDateTimeFormatter` (system, locale-driven).
- Durations: `DateComponentsFormatter` `.abbreviated` (natural/unit) and
  `.full` (sync quantities) with caller locale; clock readout is
  locale-free digits by design; sync-age glue via `L10n`.
- `nl_NL` pins: 24-hour `14:30`, `7 dec 2026`, `1u`/`1m`/`1s`/`1d`,
  `5 minuten`/`2 uur`/`3 dagen` (see `dutchDurationUnits`,
  `dutchNaturalDurations`, `dutchSyncQuantities`,
  `netherlandsRegionDateTime`).
- Live Activities read the shared bundle keys
  (`timer.stop/compactStop/compactRunning`, `activity.savedWithDuration`)
  — all covered by nl candidates; extension rendering verified at runtime
  (tasks 5.2/5.3).

## 13. Independent judgment (task 5.1 — PENDING separate review run)

Pending: blind-BT family output on `review/bt-packet-nl.md` (withhold
`review/opaque-id-map-nl.json`), judge calibration, full-pass verdicts,
re-review of rewritten keys. Entry criterion: two families independent of
family A (`muse-spark`, this session) and of each other.

## 14. Author sign-off — 1.3×-flagged-key review (task 5.1 — PENDING)

Pending until §13 lands: every 1.3×-flagged key re-checked against the
independent verdicts; rewrites re-run through fresh blind BT + re-review;
zero unresolved blockers; result class LLM-reviewed, never native-verified.

## 15. Runtime smoke record (tasks 5.2/5.3 — DONE, see smoke report)

Full record: `review/nl-smoke-report.md`. `nl_NL`-configured own sims
(iPhone 17e compact iOS 27.2 + iPad Air 11-inch M4): Welcome/Track/
History/Insights/Profile/Log Time/Name picker/My Day/Manage
Categories all Dutch, no clipping; fresh file seeds Dutch names;
`nl`→`en` switch renames/reseeds nothing; search summary renders the
Dutch `one` branch live; Insights footnote complete; email validation
merged in Dutch; genuine lock-screen Live Activity pixels
(`Ochtendgym`, live clock, `Timer stoppen en bewaren`); iPhone + iPad
AX5 pass (wrap/ellipsis/overflow affordances, footnote complete);
`nl-BE` falls back to `nl`. VoiceOver labels/order verified via the AX
tree. Captures in `/tmp/lifio-nl-smoke/` only, never committed.
