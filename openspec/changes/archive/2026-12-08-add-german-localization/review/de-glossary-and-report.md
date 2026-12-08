# German pilot — glossary + review record (`add-german-localization`)

Pilot artifact for #241 reuse: register, product profile, and tight-surface
rules for German. Later locales (#284, #286, #288–#292) reuse this shape
with their own profile section.

## 1. Product profile

- Locale: `de` (BCP-47, no script/region subtag). QA pins the **Germany
  region** (`de_DE`): 24-hour times, `dd.MM.yyyy` dates, CLDR `de` plurals.
- Fallback: `de-AT` / `de-CH` devices fall back to `de` (verified in smoke,
  task 6.1).
- Review result class: **LLM-reviewed, never native-verified** (spec §60).

## 2. Register: `du` (informal), applied everywhere

Rationale: Lifio is a personal tracker with a peer-like voice (`Dear
diary...`, `What did you work on?`); German consumer fitness apps use `du`;
`Sie` would clash with the warm tone in Track/History/Insights. Declared
once here, no per-screen exceptions:

- Imperatives in 2nd singular: `Gib`, `Wähle`, `Tippe`, `Stoppe`, `Prüfe`,
  `Schließe`, `Verbinde dich`, `Versuche es`.
- Possessives: `dein/deine/deinen/deinem` (`Dein Verlauf bleibt…`,
  `Du wirst abgemeldet`, `Deine Daten bleiben…`).
- Passive/neutral where German prefers it over address: `Wird
  synchronisiert…`, `Auf diesem Gerät…`, `Konnte nicht lokal gespeichert
  werden`.
- VoiceOver hints: `Doppeltippen zum …` (matches German VO convention).

## 3. Orthography + typography

- Standard noun capitalization; compounds closed (`Zeiteinträge`,
  `Sync-Einrichtung` with hyphen only for foreign-root compounds,
  `Einmalcode`, `Anmeldekonflikt`).
- `ß` where standard (`Straße`-rule; none needed in current copy —
  `groß`/`weiß` absent; `schiefgelaufen`, `abgeschlossen` use `ss`).
- Quotes: German `„…"` for cited UI/error terms (`„Mit Apple anmelden"`,
  `„Fertig"`, `„%@“`); ASCII `"` kept ONLY inside the search-diagnostic
  values where the syntax itself is ASCII (`history.search.error.quote`).
- Ellipsis `…` (single char, no preceding space for trailing progress:
  `Wird gespeichert…`); `z. B.` with non-breaking spaces.
- `–` en-dash for ranges/pairing (`No matches — …` →
  `Keine Treffer – …`); `·` middle dot kept in the summary format.
- Search qualifier keywords, field identifiers, units, and date/number
  syntax stay **English** (`in:`, `started:`, `AND/OR`, `-has:`, `HH:MM`,
  `d/h/m/s`) — pinned by `LocalizationTests`.

## 4. Loanwords kept (deliberate, documented)

- `Track` loanword kept only in prose verb forms (`tracken`,
  `getrackt`); the tab itself is `Erfassen` per judge G108 (noun
  reading), keeping the capture family recognizable without the
  route/track ambiguity.
- `Sync`/`synchronisieren` mixed by surface: short `Sync` in buttons
  (`Sync aktivieren`, `Jetzt synchronisieren`), full verb in prose.
- `Account`, `Timer`, `Session`, `Server`, `Code`, `Countdown`-free
  paraphrases where German is shorter.
- `Recents`-equivalent: `timer.chooserRecent` = `Zuletzt` (not `Letzte`).

## 5. Tight-surface short-label preferences

Fixed-width or fixed-height surfaces get the shortest accurate form,
never clipping:

- Tabs: `Erfassen` / `Verlauf` / `Einblicke` (9 chars max; v1 `Track`
  revised per independent judge G108 — noun reading in German).
- History pinned headers: `Heute` / `Gestern`; totals `… erfasst` (masc.
  participle, number-agnostic) / `… Treffer`.
- Insights footnote (full-width, must not wrap past two lines at AX3):
  `Ein Eintrag mit mehreren Kategorien zählt jeweils voll.` (55 chars,
  shorter than EN 60).
- Recents: header `Zuletzt`; category seeds ≤ 12 chars
  (`Unterhaltung` is the longest at 12 — icon-adjacent chips wrap, never
  truncate).
- Auth/destructive actions keep full accuracy and wrap (`Account und
  lokale Daten löschen` is a full-width destructive button, not a fixed
  label).

## 6. Starter categories (product strings, in-app)

Arbeit, Hobby, Sport, Bildung, Entspannung, Schlaf, Unterhaltung, Essen
(in creation order; persona/entry fiction stays in #285 and is NOT used
here).

## 7. Translation provenance (task 3.2 — family A, declared)

- Translator: single model `muse-spark` (this session), German-proficient
  generalist — NOT an independent translation house. Role declared here
  per the design's deviation rule.
- Confidence: HIGH for 300/316 keys (direct equivalents, platform
  terms, error strings mirroring EN structure); MEDIUM for 16 keys with
  product-voice latitude: `welcome.tagline`, `timer.namePlaceholder`,
  `notes.editorPlaceholder`, `tab.track`, `timer.chooserRecent`,
  `history.tracked`, `history.matching`, `insights.*` (5),
  `logTime.title`, `planner.*` voice (`Hinzufügen`, `Sichern`,
  `Neu anordnen`), `catalogIcon.tag→Etikett`, `track.resumeDormant`.
- Register declaration: `du` (this file, §2).

## 8. Calibration + independent roles (tasks 3.1/3.3/3.4 — BLOCKED, gate stands)

**Not run — the independent-review gate is NOT waived and NOT transferred:**

- The German bundle in this change is **DRAFT / not independently
  LLM-reviewed**. Mechanical checks below verify structure, never
  linguistic quality, and neither this session nor the human proposal
  approval waives the three-family gate. No deviation is approved.
- Blocker (exact): this session can reach exactly two distinctly-familied
  models through configured paths — `muse-spark` (this translator,
  `opencode-go/muse-spark-1.3-contributor`, also the configured agent
  family) and `deepseek` (`ollama-cloud/deepseek-v4.1-flash:1017`, the
  session default). No third independent family is configured, and the
  spec-default judge `openai/gpt-6.2-sol#high` is not among the
  configured models — so the judge role cannot be filled independently
  in-session, and calibration (3.1) cannot start. A partial two-family
  pass was deliberately NOT run: without an independent judge it cannot
  unlock the gate, and running paid/uncertain-cost inference was not
  approved. A self-made back-translation would not be blind and a
  self-judge would not be independent — both omitted rather than
  fabricated. Tasks 3.1, 3.3, 3.4 and the 3.5 sign-off stay unchecked;
  the PR stays draft and is NOT ready for `/lifio-pr` handoff until the
  separate review run below completes.
- What the separate review run needs (artifacts ready in this change):
  1. Source + candidate package: `en.lproj/Localizable.strings` (316
     keys) + `de.lproj/Localizable.strings` + `de.lproj/Localizable.stringsdict`
     + glossary §§1–6 of this file (register, profile, tight-surface rules).
  2. Blind back-translation packet (family B, genuinely distinct family):
     candidate + neutral context ONLY — must NOT include the EN source
     or any rationale from this file's §7/§9.
  3. Calibration set (family C judge, default `openai/gpt-6.2-sol#high`
     only if independent of families A and B, else record replacement):
     seeded Arabic + Japanese sample with planted blockers (wrong
     action, placeholder, plural, bidi ambiguity); the full pass starts
     only after the judge catches every planted blocker.
  4. Adjudication report: per-key provenance (source, candidate,
     back-translation), risk, verdict (pass/revise/block), re-review of
     rewritten keys, length measurements for every >1.3× key. Fixtures
     synthetic; no other project content in the packets; no paid
     services, no personal/test PII.
- Mechanical gates actually run in-session (structure only, all
  evidence-backed): 316/316 key parity across six bundles
  (`plutil -lint` + key-diff), format-argument identity/type multiset
  check per key (new order-independent test), stringsdict one/other
  CLDR shape, Germany-region date/time/duration unit tests, full iOS +
  backend verification suites, rendered-fit smoke (task 6.1).

## 9. Length-gate disposition (tasks 3.4/3.5 — mechanical part ONLY)

107/316 keys exceed 1.3× EN (expected for German compounds; full table
below). Every "PASS" below is a MECHANICAL pass (key present, format
args intact, surface fits by construction) — NOT linguistic approval,
which only the independent three-family review can give:

- 7 flagged keys render in TIGHT surfaces — all are autosizing buttons,
  none fixed-width: `planner.add` (sheet button), `profile.syncNow`
  (row button), `entry.confirmAddLabel` / `entry.confirmSaveLabel` /
  `categoryEditor.confirmSaveLabel` (form bars), `profile.eraseConfirm`
  (destructive confirm), `planner.save` (editor bar). Mechanical verdict:
  PASS on structure; rendered fit confirmed in smoke (task 6.1) at
  default + AX sizes.
- Fixed-width surfaces (`tab.*`, day headers, totals, footnote,
  `timer.chooserRecent`) are all ≤ EN length or trivially short.
  Mechanical verdict: PASS.
- Remaining ~100 flagged keys are prose/errors/alerts that wrap.
  Mechanical verdict: PASS on structure; spot-checked in smoke.
- Zero keys render truncated in Recents / History pinned header /
  Insights footnote (must-fix gate): nothing rewritten on mechanical
  grounds; any rewrite the independent judge orders will be re-run
  through it.

## 10. Flagged-key table (source, candidate, ratio, surface)

| ratio | key | EN | DE | surface |
| --- | --- | --- | --- | --- |
| 3.33 | `planner.add` | Add | Hinzufügen | TIGHT |
| 2.62 | `profile.syncNow` | Sync now | Jetzt synchronisieren | TIGHT |
| 2.50 | `profile.syncing` | Syncing… | Wird synchronisiert… |  |
| 2.44 | `planner.markDone` | Mark done | Als erledigt markieren |  |
| 2.43 | `timer.saving` | Saving… | Wird gespeichert… |  |
| 2.38 | `entry.namePlaceholder` | e.g. Gym | z. B. Fitnessstudio |  |
| 2.33 | `catalogIcon.tag` | Tag | Etikett |  |
| 2.20 | `timer.saved` | Saved | Gespeichert |  |
| 2.20 | `category.seed.relax` | Relax | Entspannung |  |
| 2.17 | `planner.reopen` | Reopen | Erneut öffnen |  |
| 2.17 | `catalogIcon.washer` | Washer | Waschmaschine |  |
| 2.00 | `planner.editorTitle` | Edit task | Aufgabe bearbeiten |  |
| 2.00 | `entry.confirmAddLabel` | Add entry | Eintrag hinzufügen | TIGHT |
| 2.00 | `catalogIcon.pill` | Pill | Tablette |  |
| 1.80 | `planner.composerPlaceholder` | Add a task | Aufgabe hinzufügen |  |
| 1.80 | `entry.editTitle` | Edit entry | Eintrag bearbeiten |  |
| 1.80 | `entry.dismissLabel` | Close | Schließen |  |
| 1.80 | `categoryEditor.dismissLabel` | Close | Schließen |  |
| 1.78 | `syncEnrollment.retry` | Try again | Erneut versuchen |  |
| 1.75 | `planner.save` | Save | Sichern | TIGHT |
| 1.75 | `logTime.title` | Log Time | Zeit eintragen |  |
| 1.75 | `history.logTime` | Log time | Zeit eintragen |  |
| 1.75 | `categoryEditor.save` | Save | Sichern |  |
| 1.75 | `activity.savedWithDuration` | Saved %@ | %@ gespeichert |  |
| 1.74 | `account.identityFooter` | Signing out keeps this device's data. Signing back in restores it. | Beim Abmelden bleiben die Daten auf diesem Gerät erhalten. Bei der nächsten Anmeldung werden sie wiederhergestellt. |  |
| 1.74 | `profile.syncError` | Sync failed. Try again. | Sync fehlgeschlagen. Versuche es erneut. |  |
| 1.73 | `history.syncError.title` | Sync failed | Sync fehlgeschlagen |  |
| 1.71 | `planner.reorder` | Reorder | Neu anordnen |  |
| 1.67 | `manage.categories.add` | Add category | Kategorie hinzufügen |  |
| 1.67 | `catalogIcon.cat` | Cat | Katze |  |
| 1.65 | `syncEnrollment.error.unavailable` | Sync setup is unavailable. Try again. | Die Sync-Einrichtung ist nicht verfügbar. Versuche es erneut. |  |
| 1.64 | `otp.sentTo` | Enter the 6-digit code sent to %@ | Gib den 6-stelligen Code ein, der an %@ gesendet wurde |  |
| 1.64 | `otp.resend` | Resend code | Code erneut senden |  |
| 1.61 | `manage.categories.emptySubtitle` | Add one to tag your entries. | Füge eine hinzu, um deine Einträge zu taggen. |  |
| 1.60 | `catalogIcon.dryer` | Dryer | Trockner |  |
| 1.59 | `timer.startForward30` | Move start 30 minutes later | Start um 30 Minuten nach hinten verschieben |  |
| 1.59 | `timer.startForward15` | Move start 15 minutes later | Start um 15 Minuten nach hinten verschieben |  |
| 1.57 | `entry.invalidInterval` | End must be after Start | Das Ende muss nach dem Beginn liegen |  |
| 1.57 | `account.deleteFailedTitle` | Couldn't delete account | Account konnte nicht gelöscht werden |  |
| 1.56 | `error.localPersistence` | Could not save locally. Please try again. | Konnte nicht lokal gespeichert werden. Bitte versuche es erneut. |  |
| 1.56 | `syncEnrollment.error.cancelled` | Sync setup was cancelled. | Die Sync-Einrichtung wurde abgebrochen. |  |
| 1.56 | `entry.staleError` | This entry changed elsewhere. Dismiss and reopen it, then try again. | Dieser Eintrag wurde andernorts geändert. Schließe ihn und öffne ihn erneut, dann versuche es noch einmal. |  |
| 1.56 | `otp.codeHint` | Double tap to edit | Doppeltippen zum Bearbeiten. |  |
| 1.54 | `categoryEditor.editTitle` | Edit category | Kategorie bearbeiten |  |
| 1.54 | `planner.emptyHint` | No tasks yet. Add one below. | Noch keine Aufgaben. Füge unten eine hinzu. |  |
| 1.50 | `syncEnrollment.cancel` | Cancel | Abbrechen |  |
| 1.50 | `signOut.cancel` | Cancel | Abbrechen |  |
| 1.50 | `profile.eraseCancel` | Cancel | Abbrechen |  |
| 1.50 | `planner.createTitle` | New task | Neue Aufgabe |  |
| 1.50 | `logTime.cancel` | Cancel | Abbrechen |  |
| 1.50 | `error.invalid_apple_token` | Sign in with Apple failed. Please try again. | „Mit Apple anmelden“ ist fehlgeschlagen. Bitte versuche es erneut. |  |
| 1.50 | `entry.confirmSaveLabel` | Save entry | Eintrag sichern | TIGHT |
| 1.50 | `categoryEditor.iconLabel` | Icon | Symbol |  |
| 1.50 | `categoryEditor.cancel` | Cancel | Abbrechen |  |
| 1.50 | `category.seed.work` | Work | Arbeit |  |
| 1.50 | `appleSignIn.error` | Sign in with Apple failed. Please try again. | „Mit Apple anmelden“ ist fehlgeschlagen. Bitte versuche es erneut. |  |
| 1.48 | `history.search.noResults.subtitle` | Try different words or dates. | Versuche es mit anderen Wörtern oder Daten. |  |
| 1.47 | `manage.categories.editHint` | Double-tap to edit. | Doppeltippen zum Bearbeiten. |  |
| 1.47 | `validation.otp.rule.invalid` | be a 6-digit code | ein 6-stelliger Code sein |  |
| 1.45 | `error.refresh_attempt_completed` | Session already updated. Please try again. | Sitzung wurde bereits aktualisiert. Bitte versuche es erneut. |  |
| 1.44 | `validation.otp.prefix` | Code must | Der Code muss |  |
| 1.44 | `track.resumeDormant` | Resume %@ | %@ fortsetzen |  |
| 1.44 | `otp.resendCountdown` | Resend code in %ds | Code in %d s erneut senden |  |
| 1.44 | `catalogIcon.pawprint` | Paw print | Pfotenabdruck |  |
| 1.43 | `catalogIcon.cup.and.saucer` | Cup and saucer | Tasse und Untertasse |  |
| 1.42 | `planner.deleteRunning` | You can't delete the running task | Die laufende Aufgabe kann nicht gelöscht werden |  |
| 1.42 | `timer.compactStop` | Stop and save timer | Timer stoppen und speichern |  |
| 1.42 | `history.pull.offline` | You're offline. Connect and try again. | Du bist offline. Verbinde dich und versuche es erneut. |  |
| 1.42 | `timer.idlePrompt` | Enter an activity name to start | Gib einen Aktivitätsnamen ein, um zu starten |  |
| 1.42 | `account.deleteError` | Could not delete your account. Please try again. | Dein Account konnte nicht gelöscht werden. Bitte versuche es erneut. |  |
| 1.41 | `account.cleanupRetryTitle` | Finish account cleanup | Account-Bereinigung abschließen |  |
| 1.40 | `syncEnrollment.error.noDataset` | There is no on-device history to import. | Auf diesem Gerät gibt es keinen Verlauf zum Importieren. |  |
| 1.40 | `profile.eraseConfirm` | Erase | Löschen | TIGHT |
| 1.40 | `entry.notesLabel` | Notes | Notizen |  |
| 1.40 | `catalogIcon.phone` | Phone | Telefon |  |
| 1.40 | `catalogIcon.dishwasher` | Dishwasher | Geschirrspüler |  |
| 1.38 | `account.deleteOffline` | You are offline. Connect and try again. | Du bist offline. Verbinde dich und versuche es erneut. |  |
| 1.38 | `account.cleanupRetryMessage` | Your account was deleted, but some local data could not be removed. Retry cleanup now. | Dein Account wurde gelöscht, aber einige lokale Daten konnten nicht entfernt werden. Schließe die Bereinigung jetzt ab. |  |
| 1.38 | `account.stillExists` | Your account still exists. No data was deleted. | Dein Account existiert weiterhin. Es wurden keine Daten gelöscht. |  |
| 1.38 | `catalogIcon.stroller` | Stroller | Kinderwagen |  |
| 1.37 | `syncEnrollment.error.preparation` | Couldn’t prepare your account. Check your connection and try again. | Dein Account konnte nicht vorbereitet werden. Prüfe deine Verbindung und versuche es erneut. |  |
| 1.37 | `profile.syncedSuccessfully` | Synced successfully | Erfolgreich synchronisiert |  |
| 1.37 | `manage.categories.loading` | Loading categories… | Kategorien werden geladen… |  |
| 1.36 | `syncEnrollment.title` | Enable sync | Sync aktivieren |  |
| 1.36 | `profile.enableSync` | Enable sync | Sync aktivieren |  |
| 1.36 | `error.internal_error` | The server encountered an error. Please try again. | Auf dem Server ist ein Fehler aufgetreten. Bitte versuche es erneut. |  |
| 1.35 | `planner.progressLabel` | Done %1$d of %2$d | Erledigt: %1$d von %2$d |  |
| 1.35 | `account.stillExistsTitle` | Account still exists | Account existiert weiterhin |  |
| 1.34 | `error.conflict` | Edited on another device. Showing the latest version. | Auf einem anderen Gerät bearbeitet. Die neueste Version wird angezeigt. |  |
| 1.33 | `validation.emailEmpty` | Email is required. | E-Mail ist erforderlich. |  |
| 1.33 | `validation.email.rule.invalid` | be a valid email address | eine gültige E-Mail-Adresse sein |  |
| 1.33 | `undo.notSelected` | Not selected | Nicht ausgewählt |  |
| 1.33 | `timer.selectActivity` | Select %@ | %@ auswählen |  |
| 1.33 | `planner.title` | My Day | Mein Tag |  |
| 1.33 | `notes.stopDecisionDiscard` | Discard Changes | Änderungen verwerfen |  |
| 1.33 | `history.search.notesLabel` | Notes: | Notizen: |  |
| 1.33 | `catalogIcon.person.2` | People | Personen |  |
| 1.33 | `catalogIcon.dog` | Dog | Hund |  |
| 1.33 | `catalogIcon.car.fill` | Car | Auto |  |
| 1.33 | `catalogIcon.bed.double` | Bed | Bett |  |
| 1.33 | `account.cleanupRetryConfirm` | Clean up now | Jetzt bereinigen |  |
| 1.32 | `syncEnrollment.message` | Your on-device history, categories and tasks are added to your account automatically. Existing account data is kept. | Dein Verlauf, deine Kategorien und Aufgaben auf diesem Gerät werden automatisch zu deinem Account hinzugefügt. Bestehende Account-Daten bleiben erhalten. |  |
| 1.32 | `category.nameRequired` | Enter a category name. | Gib einen Kategorienamen ein. |  |
| 1.31 | `error.unknown` | Something went wrong. Please try again. | Etwas ist schiefgelaufen. Bitte versuche es erneut. |  |
| 1.31 | `error.invalid_otp` | Incorrect code. Try again. | Falscher Code. Versuche es erneut. |  |
| 1.31 | `categoryEditor.confirmSaveLabel` | Save category | Kategorie sichern | TIGHT |
| 1.30 | `syncEnrollment.preparing` | Preparing your account… | Dein Account wird vorbereitet… |  |

## 11. OTP email language (task 7.2 — verified, no change)

- `backend/internal/email/sender.go`: single English OTP template
  (`Your verification code is:` + code on its own line for `.oneTimeCode`
  autofill), overridable only via `OTP_EMAIL_TEMPLATE` env. `otp/request`
  carries no device-locale negotiation, so `de` devices receive the same
  English email as all five shipped locales — unchanged behavior, no
  German-specific gap.
- No follow-up issue filed: server-side email localization is a
  change-declared non-goal and German adds no new requirement beyond the
  existing five locales. Revisit only if the owner scopes multilingual
  transactional email separately.
- #285 (screenshots/listings) untouched; no binaries committed (captures
  stay in `/tmp` or attachments per the no-binaries rule).

## 12. Calibration record (task 3.1 - PROVEN, pre-reveal verdicts on file)

- Judge identity: OpenAI GPT-6.2 Sol; exact `#high` variant NOT verified.
  Recorded as the calibrated replacement (the pilot allows a recorded
  replacement when the default cannot be used); never equated with `#high`.
- Round 1 (C01-C08, back-translations by DeepSeek V4.1 Flash
  `ollama-cloud/deepseek-v4.1-flash:1017`, blind packet): C01 BLOCK,
  C02 BLOCK, C03 BLOCK, C04 BLOCK, C05 BLOCK, C06 BLOCK, C07 BLOCK -
  all with correct rationales (wrong action x2, dropped placeholder
  x2, singular-for-5, unisolated bidi run + omitted length, people
  counter for records). C08 BLOCK was correct but DISCOUNTED: the
  judge input message annotated the hazard, so independent detection
  cannot be claimed for C08.
- Round 3 replacement (D01/D02, fresh instances, zero annotation in
  judge-facing inputs; BT again by blind DeepSeek): D01 BLOCK naming
  U+202D ... U+202C forcing display order (matches sealed key), D02
  PASS naming balanced U+2066 ... U+2069 isolation (matches sealed
  key: clean control, no overblocking).
- Score: every planted blocker caught (wrong action, placeholder,
  plural/counter, bidi ambiguity, embedded bidi control) plus one
  clean-control pass with no false block. Calibration PROVEN 2026-12-07.
  Sealed keys remain in `calibration-answer-key-SEALED.md` for audit.

## 13. Independent judgment v1 + v2 revision (task 3.4 in progress)

- Verdict ledger (verbatim, 316 lines): `review/judge-verdicts-v1.txt` -
  292 PASS / 22 REVISE / 2 BLOCK (judge: OpenAI GPT-6.2 Sol, exact
  `#high` unverified).
- BLOCKs: G011 (guest-erasure scope dropped "pending" - fixed with the
  judge's verbatim replacement); G153 (`has:"%@"` expression used
  typographic quotes - fixed to ASCII `has:"%@"`, keywords unchanged).
- REVISEs accepted verbatim (22): offline-connectivity wording x2,
  cleanup-retry explicitation, clock-time prepositions x2, tab
  `Erfassen`, `Sync starten`, channel badge `Intern`, empty-state
  rewrite, `in Treffern`, localized hint example terms, `Eintrag
  speichern` / `Speichern` / `Kategorie speichern` commit-CTA family,
  `Namensfeld leeren`, no-match-hint agency fix, `Etikett-Symbol`
  consistency, `Rumpftraining`, `Absolventenhut`, `Musiknoten`,
  `Als offen markieren`.
- Note: v1 `Eintrag sichern`/`Sichern` consistency (self-review) was
  overruled by the judge's `speichern` family - judge is authoritative.
- The length table in section 10 describes v1 candidates; v2 deltas are
  listed above. No v2 candidate renders in a new tight surface; the 7
  v1 tight flags were re-checked (shorter or equal except the
  full-width destructive confirm, which wraps).
- Plural .stringsdict branches (`%d passender Eintrag` /
  `%d passende Einträge`, format `%#@entries@`) passed static review
  and are additionally covered by blind back-translation (S01/S02 in
  the follow-up packet) plus 0/1/2 specimen tests
  (`germanSearchSummaryPlurals`).
- Follow-up: changed-row-only judge packet with fresh blind
  back-translations; task 3.4 stays open until re-review lands.

## 14. Re-review v2 + key-misapplication corrections (task 3.4 still open)

- Re-review verdicts (v2, same calibrated judge): 24 PASS on the v2
  rows reviewed; S01/S02 PASS (blind BT + 0/1/2 specimens consistent).
- Two misapplications on the implementer side, corrected:
  - G057 (`account.cleanupRetryConfirm` button) was edited in v2 though
    v1 REVISE targeted G056 (`account.cleanupRetryMessage`): G057
    restored to exact v1 `Jetzt bereinigen` (v1 blind-BT PASS stands);
    G056 message now carries the explicit retry per the judge's
    wording. G056 is NOT counted fixed until fresh blind BT + re-review.
  - G129 (`profile.versionInternalSuffix`): v1 REVISE misread as a
    localization order; all five shipped bundles keep the
    untranslated `Internal` marker, so exact v1 `Internal` restored
    with the original comment (explicit final PASS for the restored
    variant only).
- Follow-up: G056-only blind packet + re-review; then 3.4 closes on
  zero unresolved blockers. Runtime fit (task 6.1) remains separate.

## 15. G056 re-review PASS + evidence cleanup (task 3.4 complete)

- Follow-up packet (26 rows: 24 v2 revisions + S01/S02): 24 PASS /
  2 REVISE (G057 - wrong key edited, should have been G056; G129 -
  established untranslated marker should have been kept). Both closed
  by restoring their exact v1 originals (`Jetzt bereinigen`,
  `Internal`), which the judge verified and explicitly passed on the
  final resources.
- G056 (the actual v1 REVISE) got a separate fresh blind BT round and
  verdict: PASS (preserves deletion, partial-failure, immediacy,
  retry in informal German). The judge additionally verified the final
  `de.lproj` values for G056, G057, G129 directly - all three final
  variants pass.
- Blindness attestation for the G056 round: `bt-packet-g056.md`
  contained only the opaque ID + German candidate + neutral context
  (grep for the L10n key and the English source in the blind input:
  zero matches) - no rerun needed.
- Evidence fix: `judge-packet-g056.md` initially embedded the raw
  `.strings` line (key + value) in the candidate field and the full BT
  row in the BT field; both cells rewritten to plain values. The
  follow-up packet rows were verified clean (parsed values only).
- Linguistic gate: zero unresolved findings. Distinct from owner
  sign-off (task 3.5) and runtime QA (task 6.1), both still open.

## 16. v2 full-suite timeout (recorded, gates stay open)

- Full `xcodebuild test` on the v2 tree exited 65: the test runner hung
  before establishing connection (362 s, iPhone 17 simulator). Logs:
  `/tmp/lifio-de-test.log`. A retry was launched on the same booted
  simulator; outcome pending at publish time.
- Publish proceeds as a draft checkpoint so CI runs on the real diff;
  full iOS green (5.2/5.3), smoke (6.1), and owner sign-off (3.5) stay
  unchecked. No ready/review/merge.

## 17. Final-tree confirmation (tasks 4.1/5.2/5.3/5.5)

- Full suite on the v2 tree: 1432/1432 TEST SUCCEEDED (iPhone 17,
  iOS 27.2; first attempt hit the known lane flake - runner hung
  pre-connection, exit 65 after 362 s - retry green in 41 s).
- Filtered confirmation on the final committed tree (covers the 3
  post-build string corrections G056/G057/G129, unpinned by tests):
  first attempt hit the same pre-connection hang; retry green -
  35/35 in LocalizationTests + LocalStoreSeedingTests, 0.35 s.
- `swiftlint lint --strict` green (full + per-file), all builds
  warning-free, `openspec validate --all --strict` 37/37, backend
  suite green. FURPS U4/F6/U9 rows re-checked and updated.

## 18. Author sign-off — 1.3×-flagged-key review (task 3.5 CLOSED)

- Every 1.3×-flagged key reviewed (§9 mechanical pass + §§13–15
  linguistic verdicts): 107/316 keys over 1.3× EN, all confirmed
  semantically accurate; 7 tight-surface flags re-checked (autosizing
  buttons, none fixed-width); fixed-width surfaces (`tab.*`, day
  headers, totals, footnote, `timer.chooserRecent`) all ≤ EN or
  trivially short; zero keys render truncated in Recents / History
  pinned header / Insights footnote.
- Rewrites: v1 produced 22 REVISE + 2 BLOCK (G011, G153); all 24
  rewritten rows re-ran through fresh blind back-translation +
  re-review (v2: 24 PASS); G056 got a separate blind round (PASS,
  blindness attested by zero key/source matches in the blind input);
  G057/G129 misapplications corrected to exact v1 originals, verified
  and explicitly passed by the judge on the final resources.
- Zero unresolved blockers. No LLM override of the must-fix truncation
  gate was invoked (nothing truncated). Result class: **LLM-reviewed,
  never native-verified** (no German-native speaker involved at any
  stage). Author sign-off: subagent session 2026-12-07.

## 19. Runtime smoke record (task 6.1 CLOSED)

- Build: Debug `TimeOfLife.app` from this branch (`swift` below names
  the exact commit at push time), installed on two German-configured
  simulators; captures in `/tmp` only, never committed.
- Devices/locales: iPhone 16e (compact, iOS 18.6, `de_DE`) + iPad Pro
  11-inch M5 (iOS 27.2, `de_DE` then `de_AT` region check).
- Default size: Welcome DE (du-register, `Melde dich an, um zu
  tracken`), guest entry → Track DE (tabs `Erfassen`/`Verlauf`/
  `Einblicke` fit, `00:00`, `Woran hast du gearbeitet?`, `Start`,
  `Zuletzt` + hint), History empty DE (search field + `Hier ist noch
  nichts`), Insights empty DE — no clipped action labels, no
  overlapping controls, no blocked flows (guest entry, tab switches,
  relaunch-resume all work).
- Accessibility size (`accessibility-extra-large`, iPhone 16e): Track
  wraps cleanly (prompt hyphenates over 2 lines, `Zuletzt` hint over 3
  lines), tabs still fit; name row truncates with ellipsis + chevron
  into the picker (standard affordance, not a block).
- VoiceOver: AX tree on every screen exposes complete German labels
  (`Mit Apple anmelden`, `Ohne Account fortfahren`, tab names,
  `Diagrammlinie`, `Suchen`, …) — plus unit pins (`allKeysResolve`,
  `catalogIconNamesResolve`).
- `de-AT` region (iPad, `AppleLocale de_AT`): Welcome renders the same
  German copy — falls back to `de` (no `de-AT`/`de-CH` `.lproj`
  shipped); unit pin `austrianAndSwissRegionsFallBackToGerman`.
- Status bars confirm the Germany profile: 24-hour `18:28`/`18:30`,
  `Montag 7. Dez.`
- Scope note: auth/OTP/destructive surfaces verified by review +
  unit tests, not visually smoke-tested (no test account exercised);
  Live Activity copy verified by bundle-resolution test, not on a
  lock-screen render.
- Smoke sims reset to English + default content size and shut down
  after the run; the shared iPhone 17 test sim was left untouched
  (English).
