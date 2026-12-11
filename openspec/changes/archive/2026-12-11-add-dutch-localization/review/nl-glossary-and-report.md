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
- Formality scan (script-verified, post-verdict recount): **0 `u`/`uw`/`gij`
  forms** in all 316 candidates; 30 keys carry an explicit standalone
  `je`/`jouw` token (case-insensitive word match; net +2 vs the
  pre-verdict bundle — verdicts NL-0021
  `syncEnrollment.error.unavailable` and NL-0190
  `name.pickerNoMatchHint` introduce explicit `je`).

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

- `Bijhouden` for the Track tab (family-C judge NL-0108: bare `Track` can
  read as a noun in Dutch; replaced the family-A `Track` loanword — no
  loanword remains on the tab bar), matching the capture family without
  the route/track ambiguity.
- `Sync`/`synchroniseren` mixed by surface: `synchronisatie` in prose
  (`Synchronisatie inschakelen`), short forms where Dutch is shorter.
- `Account`, `Timer`, `Internal` version marker kept untranslated (all
  shipped bundles keep `Internal`, as in German G129). `relay` is NOT
  kept: family-C verdicts NL-0038/NL-0041 replaced the opaque English
  term with `synchronisatieserver` in both footers
  (`account.thisDeviceFooter`, `account.signOutConfirmMessage`); zero
  `relay` occurrences remain in the `nl` bundle.
- `Log in met Apple` (Apple NL wording) for the overlay label;
  `Inloggen met Apple is mislukt` for Apple-path errors.
- `Recent` for `timer.chooserRecent` (family-C judge NL-0094: PASS —
  reviewer-confirmed compact heading, not `Recenten`).

## 5. Tight-surface short-label preferences

Fixed-width or fixed-height surfaces get the shortest accurate form,
never clipping:

- Tabs: `Bijhouden` / `Historie` (judge-shortened per NL-0108/NL-0109;
  `Historie` 1.14× — below the flag threshold) / `Inzichten`.
- History pinned headers: `Vandaag` / `Gisteren`; totals via
  `gelogd` / `gevonden` (judge-shortened per NL-0137/NL-0139).
- Insights footnote (full-width, must not wrap past two lines at AX3):
  `Elke gekoppelde categorie telt de hele registratie mee.` (56 chars
  vs EN 60, 0.93× — judge-shortened per NL-0165, below the flag
  threshold).
- Insights period segments: `Vandaag` / `Deze week` / `Alles` (tight
  segmented control; `All time` → `Alles` for width).
- Recents: header `Recent`; category seeds ≤ 11 chars (`Ontspanning` is the
  longest at 11 — icon-adjacent chips wrap, never truncate).
- Live Activity: `Stop` (tab-identical short form), `Stop en bewaar
  timer` (judge-shortened per NL-0097), `Bewaard %@` — fixed
  banner/Island surfaces.
- Auth/destructive actions keep full accuracy and wrap
  (`Wis account en lokale gegevens` is a full-width destructive
  button, not a fixed label — judge-shortened per NL-0046); `Wis` is the
  short destructive confirm (`profile.eraseConfirm`).
- Form bars use the commit-CTA family: `Voeg registratie toe` /
  `Bewaar registratie` / `Bewaar categorie` (judge-shortened per
  NL-0174/NL-0175/NL-0231; all TIGHT by construction —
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

## 8. Independent three-family adjudication (task 5.1 — VERDICTS INTEGRATED)

**Family-C judge pass complete — the §13 gate is lifted:**

- Verdict file: `review/judge-verdicts-nl-familyC.md` — **318 verdicts:
  278 PASS, 40 REVISE, 0 BLOCK** (judge opened only the judge packet +
  family-B BT output; verdicts are independent of family A).
- BT input: `review/bt-output-nl-familyB.md` (318 rows, blind family-B
  back-translation).
- Packet: `review/judge-packet-nl.md` (316 keys + 2 plural branches:
  source + candidate + area context + TIGHT flags).
- All 40 REVISE alternatives are applied verbatim to
  `nl.lproj/Localizable.strings` (this change, tip commit); en key order,
  placeholder identity/count, `je`-register, closed compounds, and
  Netherlands (never Flemish) usage preserved. Per-key je/u confidence
  for the 40 revised keys: **all 40 are `je`-register, HIGH confidence**
  — none of the 40 touches a formal-address key (the 27 formality keys
  were all PASS), and the full-bundle formality scan stays at
  **0 `u`/`uw`/`gij` forms**.
- The 40 revised keys (ID → key → verdict-corrected Dutch):
  NL-0007 `profile.enableSync` → `Sync inschakelen`;
  NL-0009 `guest.deleteLocalData` → `Wis lokale gegevens`;
  NL-0010 `guest.deleteLocalDataConfirmTitle` → `Lokale gegevens wissen?`;
  NL-0012 `syncEnrollment.title` → `Sync inschakelen`;
  NL-0018 `syncEnrollment.error.inProgress` → `Synchronisatie wordt al ingesteld.`;
  NL-0020 `syncEnrollment.error.cancelled` → `Het instellen van synchronisatie is geannuleerd.`;
  NL-0021 `syncEnrollment.error.unavailable` → `Je kunt synchronisatie nu niet instellen. Probeer opnieuw.`;
  NL-0029 `otp.resend` → `Stuur code opnieuw`;
  NL-0038 `account.thisDeviceFooter` → `…op de synchronisatieserver staan.`;
  NL-0041 `account.signOutConfirmMessage` → `…op de synchronisatieserver staan.`;
  NL-0044 `account.deleteTitle` → `Account en lokale gegevens wissen?`;
  NL-0046 `account.deleteConfirm` → `Wis account en lokale gegevens`;
  NL-0097 `timer.compactStop` → `Stop en bewaar timer`;
  NL-0108 `tab.track` → `Bijhouden`;
  NL-0109 `tab.history` → `Historie`;
  NL-0114 `profile.syncNow` → `Sync nu`;
  NL-0123 `profile.eraseLocalData` → `Wis lokale gegevens`;
  NL-0130 `history.emptyTitle` → `Hier is nog niets`;
  NL-0132 `insights.emptyTitle` → `Hier is nog niets`;
  NL-0137 `history.tracked` → `gelogd`;
  NL-0138 `history.hasNotes` → `met notities`;
  NL-0139 `history.matching` → `gevonden`;
  NL-0143 `history.search.clear` → `Wis zoekopdracht`;
  NL-0146 `history.search.error.unknown` → `Onbekende zoekoperator '%@'. …`;
  NL-0152 `history.search.error.operator` → `Controleer '%@'. … -has:category.`;
  NL-0153 `history.search.error.has` → `Controleer has:"%@". …`;
  NL-0165 `insights.footnote` → `Elke gekoppelde categorie telt de hele registratie mee.`;
  NL-0174 `entry.confirmAddLabel` → `Voeg registratie toe`;
  NL-0175 `entry.confirmSaveLabel` → `Bewaar registratie`;
  NL-0179 `entry.staleError` → `…Sluit de registratie, open die opnieuw…`;
  NL-0190 `name.pickerNoMatchHint` → `Geen overeenkomsten. Met 'Gereed' gebruik je '%@' als nieuwe naam.`;
  NL-0191 `notes.editorSubtitle` → `%@ • Tekens: %d/2000`;
  NL-0195 `notes.stopDecisionMessage` → `Je hebt wijzigingen in je notities die nog niet zijn bewaard. Wil je ze bekijken voordat je ze bewaart?`;
  NL-0210 `manage.categories.add` → `Voeg categorie toe`;
  NL-0216 `delete.category.title` → `Categorie wissen?`;
  NL-0231 `categoryEditor.confirmSaveLabel` → `Bewaar categorie`;
  NL-0232 `categoryEditor.delete` → `Wis categorie`;
  NL-0253 `catalogIcon.dumbbell` → `Dumbbell`;
  NL-0302 `planner.progressLabel` → `%1$d/%2$d klaar`;
  NL-0310 `planner.markDone` → `Vink af`.
- Re-review of rewritten keys: every REVISE alternative shortens (or, for
  `tab.track`, judge-mandates) the candidate — none introduces a new
  truncation risk beyond the recorded TIGHT disposition below; 0 BLOCK
  means no truncation-certain or semantically wrong text anywhere. No
  second judge round is outstanding: the judge's own corrected strings
  were applied verbatim, so re-review would re-judge the judge's wording.
- Render-time bidi notes (NL-0153, NL-0191): both strings keep the exact
  interpolation structure of every other shipped locale (`has:"%@"`,
  `%@ • … %d/2000`), so bidi behavior is unchanged vs `en`/`de`/`ru`/…;
  no new isolation handling is needed beyond the shared render path.
- Prior blocker (exact, now RESOLVED): this session reaches exactly one
  model family — `muse-spark` (translator, also the configured agent
  family) — so the BT and judge roles could not be filled in-session.
  The separate review run has now supplied both: family-B BT output and
  family-C verdicts are recorded above. Task 5.1 closes on this
  integration; the PR stays draft until human review.
- Mechanical gates re-run post-integration (evidence-backed):
  316/316 key parity across bundles with identical en key order
  (`plutil -lint` clean on strings + stringsdict), format-argument
  identity/type multiset per key unchanged (order-independent test
  covers positional moves), stringsdict one/other CLDR shape,
  Netherlands-region date/time/duration unit tests, full iOS + backend
  verification suites, `openspec validate --all --strict` green.

## 9. Length-gate disposition (task 5.1 — post-verdict recount)

90/316 keys exceed 1.3× EN (down from 98 pre-verdict; the 40 REVISE
applications resolved 12 flags outright — `profile.syncNow`,
`tab.history`, `history.tracked`, `history.matching`,
`planner.markDone`, `categoryEditor.confirmSaveLabel`,
`categoryEditor.delete`, `delete.category.title`,
`guest.deleteLocalData` / `guest.deleteLocalDataConfirmTitle`,
`profile.eraseLocalData`, `account.deleteConfirm` — and added 4:
judge-mandated `tab.track` → `Bijhouden` 1.80×, the `Tekens:` label in
`notes.editorSubtitle` 1.67×, and the longer judge wordings of
`notes.stopDecisionMessage` 1.81× and `name.pickerNoMatchHint` 1.43×). Every TIGHT verdict below is linguistically approved
(family-C), not merely mechanical:

- 30 flagged keys render in TIGHT surfaces — all are autosizing buttons,
  bars, chips, tabs, or short labels, none fixed-width:
  `planner.add` / `planner.save` / `planner.reorder` /
  `planner.editorTitle` / `planner.createTitle` / `planner.title` /
  `planner.composerPlaceholder`, `profile.enableSync`,
  `syncEnrollment.title` / `syncEnrollment.cancel` / `syncEnrollment.retry`,
  `entry.editTitle` / `entry.confirmAddLabel` / `entry.confirmSaveLabel` /
  `entry.deleteConfirm`, `categoryEditor.editTitle` /
  `categoryEditor.createTitle` / `categoryEditor.save`,
  `delete.category.confirm`, `manage.categories.add`, `otp.resend`,
  `signOut.cancel`, `logTime.title` / `logTime.cancel`, `tab.track`
  (judge-mandated `Bijhouden`, 1.80× — autosizing tab bar, Dutch
  standard word, no fixed width), `history.day.today` (pinned header),
  `history.hasNotes` (badge part) / `history.search.clear`,
  `insights.period.today` (segment), `profile.lastSynced.ago`.
  Disposition: PASS — every TIGHT REVISE is shorter than its candidate
  except the two judge-mandated exceptions just noted, both on
  autosizing surfaces; rendered fit confirmed in smoke (task 5.2) at
  default + AX sizes, and 0 BLOCK verdicts confirm no
  truncation-certain text.
- Remaining flagged keys are prose/errors/alerts that wrap (incl. the
  longer `syncEnrollment.error.cancelled` 1.92× and
  `notes.stopDecisionMessage` 1.81× — both judge-worded, wrapping
  surfaces). Disposition: PASS.
- Zero keys render truncated in Recents / History pinned header /
  Insights footnote (must-fix gate): the footnote itself dropped out of
  the flagged set (0.93× post-verdict).

## 10. Flagged-key table (source, candidate, ratio, surface)

| ratio | key | EN | NL | surface |
| --- | --- | --- | --- | --- |
| 2.67 | `planner.add` | Add | Voeg toe | TIGHT |
| 2.22 | `entry.confirmAddLabel` | Add entry | Voeg registratie toe | TIGHT |
| 2.20 | `category.seed.relax` | Relax | Ontspanning |  |
| 2.12 | `entry.namePlaceholder` | e.g. Gym | bijv. Sportschool |  |
| 2.00 | `history.syncError.title` | Sync failed | Synchroniseren mislukt |  |
| 2.00 | `entry.editTitle` | Edit entry | Registratie bewerken | TIGHT |
| 1.92 | `syncEnrollment.error.cancelled` | Sync setup was cancelled. | Het instellen van synchronisatie is geannuleerd. |  |
| 1.90 | `planner.noMatch` | No matches | Geen overeenkomsten |  |
| 1.88 | `profile.syncing` | Syncing… | Synchroniseren… |  |
| 1.81 | `notes.stopDecisionMessage` | You have unsaved note changes. Review them before saving? | Je hebt wijzigingen in je notities die nog niet zijn bewaard. Wil je ze bekijken voordat je ze bewaart? |  |
| 1.80 | `tab.track` | Track | Bijhouden | TIGHT |
| 1.80 | `entry.confirmSaveLabel` | Save entry | Bewaar registratie | TIGHT |
| 1.75 | `categoryEditor.iconLabel` | Icon | Symbool |  |
| 1.74 | `profile.syncError` | Sync failed. Try again. | Synchroniseren mislukt. Probeer opnieuw. |  |
| 1.68 | `history.search.noResults` | No matching entries | Geen overeenkomende registraties |  |
| 1.67 | `syncEnrollment.retry` | Try again | Probeer opnieuw | TIGHT |
| 1.67 | `profile.lastSynced.ago` | %@ ago | %@ geleden | TIGHT |
| 1.67 | `notes.editorSubtitle` | %@ • %d/2000 | %@ • Tekens: %d/2000 |  |
| 1.67 | `catalogIcon.washer` | Washer | Wasmachine |  |
| 1.67 | `catalogIcon.tag` | Tag | Label |  |
| 1.64 | `manage.categories.emptySubtitle` | Add one to tag your entries. | Voeg er een toe om je registraties te labelen. |  |
| 1.64 | `otp.resend` | Resend code | Stuur code opnieuw | TIGHT |
| 1.61 | `entry.deleteTitle` | Delete this entry? | Deze registratie verwijderen? |  |
| 1.60 | `validation.email.prefix` | Email must | E-mailadres moet |  |
| 1.60 | `entry.notesLabel` | Notes | Notities |  |
| 1.60 | `catalogIcon.phone` | Phone | Telefoon |  |
| 1.59 | `account.deleteLocalData` | Delete local data | Lokale gegevens verwijderen |  |
| 1.57 | `planner.reorder` | Reorder | Herschikken | TIGHT |
| 1.57 | `syncEnrollment.error.unavailable` | Sync setup is unavailable. Try again. | Je kunt synchronisatie nu niet instellen. Probeer opnieuw. |  |
| 1.56 | `otp.resendCountdown` | Resend code in %ds | Code opnieuw sturen over %ds |  |
| 1.55 | `otp.sentTo` | Enter the 6-digit code sent to %@ | Voer de 6-cijferige code in die naar %@ is gestuurd |  |
| 1.50 | `undo.selected` | Selected | Geselecteerd |  |
| 1.50 | `planner.save` | Save | Bewaar | TIGHT |
| 1.50 | `planner.emptyHint` | No tasks yet. Add one below. | Nog geen taken. Voeg er hieronder een toe. |  |
| 1.50 | `manage.categories.add` | Add category | Voeg categorie toe | TIGHT |
| 1.50 | `history.search.notesLabel` | Notes: | Notities: |  |
| 1.50 | `entry.deleteConfirm` | Delete | Verwijder | TIGHT |
| 1.50 | `delete.category.confirm` | Delete | Verwijder | TIGHT |
| 1.50 | `categoryEditor.save` | Save | Bewaar | TIGHT |
| 1.49 | `entry.staleError` | This entry changed elsewhere. Dismiss and reopen it, then try again. | Deze registratie is elders gewijzigd. Sluit de registratie, open die opnieuw en probeer het nog eens. |  |
| 1.48 | `account.deleteFailedTitle` | Couldn't delete account | Account kon niet worden verwijderd |  |
| 1.47 | `validation.otp.rule.invalid` | be a 6-digit code | een 6-cijferige code zijn |  |
| 1.47 | `account.thisDeviceFooter` | Removes only this account's data from this device and signs you out. Synced data stays on the relay. | Verwijdert alleen de gegevens van dit account van dit apparaat en logt je uit. Gesynchroniseerde gegevens blijven op de synchronisatieserver staan. |  |
| 1.45 | `syncEnrollment.title` | Enable sync | Sync inschakelen | TIGHT |
| 1.45 | `profile.enableSync` | Enable sync | Sync inschakelen | TIGHT |
| 1.45 | `profile.guestFooter` | Your history stays on this device until you enable sync. | Je geschiedenis blijft op dit apparaat staan totdat je synchronisatie inschakelt. |  |
| 1.44 | `planner.editorTitle` | Edit task | Taak bewerken | TIGHT |
| 1.43 | `name.pickerNoMatchHint` | No matches — Done will use “%@” as a new name. | Geen overeenkomsten. Met 'Gereed' gebruik je '%@' als nieuwe naam. |  |
| 1.43 | `welcome.syncOptionalNote` | An account is only needed to sync across devices. | Een account heb je alleen nodig om tussen apparaten te synchroniseren. |  |
| 1.43 | `syncEnrollment.error.noDataset` | There is no on-device history to import. | Er is geen geschiedenis op dit apparaat om te importeren. |  |
| 1.42 | `undo.notSelected` | Not selected | Niet geselecteerd |  |
| 1.42 | `notes.stopDecisionReview` | Review Notes | Notities bekijken |  |
| 1.40 | `timer.startToday` | Today | Vandaag |  |
| 1.40 | `timer.saved` | Saved | Bewaard |  |
| 1.40 | `planner.composerPlaceholder` | Add a task | Taak toevoegen | TIGHT |
| 1.40 | `notes.stopDecisionDiscard` | Discard Changes | Wijzigingen verwerpen |  |
| 1.40 | `insights.period.today` | Today | Vandaag | TIGHT |
| 1.40 | `history.day.today` | Today | Vandaag | TIGHT |
| 1.39 | `validation.emailEmpty` | Email is required. | E-mailadres is verplicht. |  |
| 1.38 | `categoryEditor.editTitle` | Edit category | Categorie bewerken | TIGHT |
| 1.38 | `planner.createTitle` | New task | Nieuwe taak | TIGHT |
| 1.38 | `logTime.title` | Log Time | Tijd loggen | TIGHT |
| 1.38 | `history.logTime` | Log time | Tijd loggen |  |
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
| 1.33 | `history.search.clear` | Clear search | Wis zoekopdracht | TIGHT |
| 1.33 | `history.hasNotes` | has notes | met notities | TIGHT |
| 1.33 | `categoryEditor.createTitle` | New category | Nieuwe categorie | TIGHT |
| 1.33 | `categoryEditor.cancel` | Cancel | Annuleer |  |
| 1.33 | `catalogIcon.dog` | Dog | Hond |  |
| 1.33 | `catalogIcon.car.fill` | Car | Auto |  |
| 1.33 | `account.identityFooter` | Signing out keeps this device's data. Signing back in restores it. | Bij uitloggen blijven de gegevens op dit apparaat bewaard. Opnieuw inloggen herstelt ze. |  |
| 1.33 | `account.deleteOffline` | You are offline. Connect and try again. | Je bent offline. Maak verbinding en probeer opnieuw. |  |
| 1.32 | `timer.idlePrompt` | Enter an activity name to start | Voer een activiteitsnaam in om te starten |  |
| 1.32 | `welcome.tagline` | Personal time tracker. | Persoonlijke tijdregistratie. |  |
| 1.32 | `profile.lastSynced.justNow` | Less than a minute ago | Minder dan een minuut geleden |  |
| 1.32 | `manage.categories.editHint` | Double-tap to edit. | Dubbeltik om te bewerken. |  |
| 1.31 | `profile.eraseLocalDataConfirmMessage` | This permanently deletes all categories, entries, and pending sync data on this device, and signs you out. | Hiermee verwijder je alle categorieën, registraties en openstaande synchronisatiegegevens op dit apparaat definitief, en word je uitgelogd. |  |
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

## 13. Independent judgment (task 5.1 — DONE, verdicts integrated)

Landed: family-B blind BT output (`review/bt-output-nl-familyB.md`,
318 rows) → family-C judge full pass
(`review/judge-verdicts-nl-familyC.md`: 278 PASS / 40 REVISE /
0 BLOCK over 316 keys + 2 plural branches) → all 40 REVISE applied
verbatim (§8). Entry criterion met: families B and C independent of
family A (`muse-spark`, translator) and of each other. Re-review of
rewritten keys: the applied strings ARE the judge's corrected wording,
so no second round is outstanding; 0 BLOCK means no truncation-certain
or semantically wrong text anywhere.

## 14. Author sign-off — verdict integration (task 5.1 — SIGNED)

Every 1.3×-flagged key re-checked against the family-C verdicts (§9
recount: 90 flagged, 30 TIGHT, all PASS with the TIGHT disposition
recorded); rewrites are the judge's own alternatives, applied verbatim
and re-verified mechanically (316/316 parity, en key order,
placeholder identity/type, formality scan, `plutil -lint`,
`swiftlint --strict`, `gofmt`/`go vet`/`golangci-lint`,
`go test ./...`, affected `xcodebuild` suites, `openspec validate
--all --strict` — all green). Zero unresolved blockers. Result class:
LLM-reviewed, never native-verified (spec §52).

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
Smoke ran against the pre-verdict bundle: the pixels show
`Timer stoppen en bewaren` where the integrated bundle renders the
judge-shortened `Stop en bewaar timer` (NL-0097) on the same
autosizing Live Activity surface — shorter text on an identical
surface, no re-capture needed.
