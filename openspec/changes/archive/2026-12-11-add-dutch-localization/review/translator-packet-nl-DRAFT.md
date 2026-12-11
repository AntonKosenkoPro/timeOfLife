# Translator packet — Dutch (nl) Family-A — source + context + candidates (DRAFT, review only)

Family-A translator output for reviewer/judge. Register: `je` default, `u` nowhere
(27 formality keys reviewed; no explicitly formal EN source). Qualifier keywords stay
English per spec. `TIGHT` = truncation-sensitive surface. Ratio = NL/EN char length.


## App

- `app.name` | EN: Lifio | NL: Lifio

## Welcome

- `welcome.tagline` | EN: Personal time tracker. | NL: Persoonlijke tijdregistratie. | 1.32x-REVIEW
- `welcome.continueWithEmail` | EN: Continue with Email | NL: Ga verder met e-mail

## Auth gate (account-bound-local-data: required-voice launch gate)

- `authGate.title` | EN: Log in to start tracking | NL: Log in om tijd te registreren

## Guest use (optional-account-sync: account is optional, sync only)

- `welcome.guestAction` | EN: Continue without an account | NL: Ga verder zonder account
- `welcome.syncOptionalNote` | EN: An account is only needed to sync across devices. | NL: Een account heb je alleen nodig om tussen apparaten te synchroniseren. | 1.43x-REVIEW
- `profile.enableSync` | EN: Enable sync | NL: Synchronisatie inschakelen | 2.36x-REVIEW
- `profile.guestFooter` | EN: Your history stays on this device until you enable sync. | NL: Je geschiedenis blijft op dit apparaat staan totdat je synchronisatie inschakelt. | je; 1.45x-REVIEW
- `guest.deleteLocalData` | EN: Delete local data | NL: Lokale gegevens verwijderen | 1.59x-REVIEW
- `guest.deleteLocalDataConfirmTitle` | EN: Delete local data? | NL: Lokale gegevens verwijderen? | 1.56x-REVIEW
- `guest.deleteLocalDataConfirmMessage` | EN: This permanently deletes all time entries, tasks, categories, drafts, and pending local data on this device. No account is involved, so there is nothing to sync or recover afterwards. | NL: Hiermee verwijder je alle tijdregistraties, taken, categorieën, concepten en openstaande lokale gegevens op dit apparaat definitief. Er is geen account betrokken, dus er valt daarna niets te synchroniseren of te herstellen.
- `syncEnrollment.title` | EN: Enable sync | NL: Synchronisatie inschakelen | 2.36x-REVIEW
- `syncEnrollment.message` | EN: Your on-device history, categories and tasks are added to your account automatically. Existing account data is kept. | NL: Je geschiedenis, categorieën en taken op dit apparaat worden automatisch aan je account toegevoegd. Bestaande accountgegevens blijven behouden. | je
- `syncEnrollment.preparing` | EN: Preparing your account… | NL: Je account voorbereiden… | je
- `syncEnrollment.cancel` | EN: Cancel | NL: Annuleer | 1.33x-REVIEW
- `syncEnrollment.retry` | EN: Try again | NL: Probeer opnieuw | 1.67x-REVIEW
- `syncEnrollment.error.preparation` | EN: Couldn’t prepare your account. Check your connection and try again. | NL: Je account kon niet worden voorbereid. Controleer je verbinding en probeer opnieuw. | je
- `syncEnrollment.error.inProgress` | EN: Sync setup is already in progress. | NL: De synchronisatie-instelling is al bezig.
- `syncEnrollment.error.noDataset` | EN: There is no on-device history to import. | NL: Er is geen geschiedenis op dit apparaat om te importeren. | 1.43x-REVIEW
- `syncEnrollment.error.cancelled` | EN: Sync setup was cancelled. | NL: De synchronisatie-instelling is geannuleerd. | 1.76x-REVIEW
- `syncEnrollment.error.unavailable` | EN: Sync setup is unavailable. Try again. | NL: De synchronisatie-instelling is niet beschikbaar. Probeer opnieuw. | 1.78x-REVIEW
- `track.resumeDormant` | EN: Resume %@ | NL: %@ hervatten | 1.33x-REVIEW

## Email entry (passwordless: sign-in + sign-up collapse into email → OTP)

- `emailEntry.title` | EN: Continue with Email | NL: Ga verder met e-mail
- `emailEntry.email` | EN: Email | NL: E-mail
- `emailEntry.subtitle` | EN: Enter your email and we’ll send you a one-time code. | NL: Vul je e-mailadres in en we sturen je een eenmalige code. | je
- `emailEntry.submit` | EN: Continue | NL: Ga verder

## OTP entry

- `otp.title` | EN: Enter Code | NL: Voer code in
- `otp.sentTo` | EN: Enter the 6-digit code sent to %@ | NL: Voer de 6-cijferige code in die naar %@ is gestuurd | 1.55x-REVIEW
- `otp.resend` | EN: Resend code | NL: Code opnieuw sturen | 1.73x-REVIEW
- `otp.resendCountdown` | EN: Resend code in %ds | NL: Code opnieuw sturen over %ds | 1.56x-REVIEW
- `otp.codeLabel` | EN: One-time code, %d digits | NL: Eenmalige code, %d cijfers
- `otp.codeHint` | EN: Double tap to edit | NL: Dubbeltik om te bewerken | 1.33x-REVIEW

## Sign out confirmation

- `signOut.cancel` | EN: Cancel | NL: Annuleer | 1.33x-REVIEW

## Account (Profile → Account; app-shell + account-deletion specs)

- `account.title` | EN: Account | NL: Account
- `account.identitySection` | EN: Account | NL: Account
- `account.identityFooter` | EN: Signing out keeps this device's data. Signing back in restores it. | NL: Bij uitloggen blijven de gegevens op dit apparaat bewaard. Opnieuw inloggen herstelt ze. | 1.33x-REVIEW
- `account.thisDeviceSection` | EN: This Device | NL: Dit apparaat
- `account.thisDeviceFooter` | EN: Removes only this account's data from this device and signs you out. Synced data stays on the relay. | NL: Verwijdert alleen de gegevens van dit account van dit apparaat en logt je uit. Gesynchroniseerde gegevens blijven op de relay staan. | je; 1.32x-REVIEW
- `account.deleteLocalData` | EN: Delete local data | NL: Lokale gegevens verwijderen | 1.59x-REVIEW
- `account.signOutConfirmTitle` | EN: Sign out? | NL: Uitloggen?
- `account.signOutConfirmMessage` | EN: You will be signed out on this device. Your data stays on this device and on the relay. | NL: Je wordt op dit apparaat uitgelogd. Je gegevens blijven op dit apparaat en op de relay staan. | je
- `account.permanentSection` | EN: Permanent Deletion | NL: Definitief verwijderen
- `account.permanentFooter` | EN: Permanently deletes your Lifio account and synced data, plus this account's data on this device. Your other devices will be signed out. | NL: Verwijdert je Lifio-account en gesynchroniseerde gegevens definitief, plus de gegevens van dit account op dit apparaat. Je andere apparaten worden uitgelogd. | je
- `account.deleteTitle` | EN: Delete account and local data? | NL: Account en lokale gegevens verwijderen?
- `account.deleteMessage` | EN: This permanently deletes your Lifio account and all synced entries, categories, and notes, and removes this account's data from this device. Your other devices will be signed out. | NL: Hiermee verwijder je je Lifio-account en alle gesynchroniseerde registraties, categorieën en notities definitief, en worden de gegevens van dit account van dit apparaat verwijderd. Je andere apparaten worden uitgelogd. | je
- `account.deleteConfirm` | EN: Delete account and local data | NL: Account en lokale gegevens verwijderen | 1.31x-REVIEW
- `account.deletingProgress` | EN: Deleting account… | NL: Account verwijderen…
- `account.deleteError` | EN: Could not delete your account. Please try again. | NL: Je account kon niet worden verwijderd. Probeer opnieuw. | je
- `account.deleteFailedTitle` | EN: Couldn't delete account | NL: Account kon niet worden verwijderd | 1.48x-REVIEW
- `account.deleteOffline` | EN: You are offline. Connect and try again. | NL: Je bent offline. Maak verbinding en probeer opnieuw. | je; 1.33x-REVIEW
- `account.deleteOfflineTitle` | EN: You're offline | NL: Je bent offline | je
- `account.stillExists` | EN: Your account still exists. No data was deleted. | NL: Je account bestaat nog. Er zijn geen gegevens verwijderd. | je
- `account.stillExistsTitle` | EN: Account still exists | NL: Account bestaat nog
- `account.pendingAppleUnlink` | EN: Account deleted. Apple authorization unlinking is still in progress and completes automatically. | NL: Account verwijderd. Het ontkoppelen van de Apple-autorisatie loopt nog en wordt automatisch voltooid.
- `account.cleanupRetryTitle` | EN: Finish account cleanup | NL: Accountopruiming voltooien
- `account.cleanupRetryMessage` | EN: Your account was deleted, but some local data could not be removed. Retry cleanup now. | NL: Je account is verwijderd, maar sommige lokale gegevens konden niet worden verwijderd. Probeer de opruiming nu opnieuw. | je; 1.37x-REVIEW
- `account.cleanupRetryConfirm` | EN: Clean up now | NL: Nu opruimen

## Validation (unified messages — Requirements U2/U4: one merged message per field)

- `common.and` | EN: and | NL: en
- `validation.emailEmpty` | EN: Email is required. | NL: E-mailadres is verplicht. | 1.39x-REVIEW
- `validation.email.prefix` | EN: Email must | NL: E-mailadres moet | 1.60x-REVIEW
- `validation.email.rule.invalid` | EN: be a valid email address | NL: een geldig e-mailadres zijn
- `validation.email.rule.tooLong` | EN: be at most 254 characters | NL: uit maximaal 254 tekens bestaan
- `validation.otpEmpty` | EN: Enter the code. | NL: Voer de code in.
- `validation.otp.prefix` | EN: Code must | NL: Code moet
- `validation.otp.rule.invalid` | EN: be a 6-digit code | NL: een 6-cijferige code zijn | 1.47x-REVIEW

## Server errors (mapped from error codes)

- `error.invalid_body` | EN: Please check your input. | NL: Controleer je invoer. | je
- `error.internal_error` | EN: The server encountered an error. Please try again. | NL: Er is een serverfout opgetreden. Probeer opnieuw.
- `error.rate_limited` | EN: Too many attempts. Try again later. | NL: Te veel pogingen. Probeer het later opnieuw.
- `error.invalid_otp` | EN: Incorrect code. Try again. | NL: Onjuiste code. Probeer opnieuw.
- `error.otp_expired` | EN: This code has expired. Request a new one. | NL: Deze code is verlopen. Vraag een nieuwe aan.
- `error.otp_attempts_exceeded` | EN: Too many attempts. Request a new code. | NL: Te veel pogingen. Vraag een nieuwe code aan.
- `error.invalid_refresh` | EN: Session expired. Please sign in again. | NL: Sessie verlopen. Log opnieuw in.
- `error.token_reuse` | EN: Session invalidated for security. Please sign in again. | NL: Sessie is om veiligheidsredenen ongeldig gemaakt. Log opnieuw in.
- `error.offline` | EN: You are offline. | NL: Je bent offline. | je
- `error.unknown` | EN: Something went wrong. Please try again. | NL: Er is iets misgegaan. Probeer opnieuw.
- `error.unauthorized` | EN: Session expired. Please sign in again. | NL: Sessie verlopen. Log opnieuw in.
- `error.invalid_request` | EN: Missing device information. Please update the app and try again. | NL: Apparaatgegevens ontbreken. Werk de app bij en probeer opnieuw.
- `error.refresh_expired` | EN: Session expired. Please sign in again. | NL: Sessie verlopen. Log opnieuw in.
- `error.refresh_attempt_completed` | EN: Session already updated. Please try again. | NL: Sessie is al bijgewerkt. Probeer opnieuw.
- `error.refresh_attempt_conflict` | EN: Sign-in conflict. Please try again. | NL: Inlogconflict. Probeer opnieuw.
- `error.apple_not_configured` | EN: Sign in with Apple is temporarily unavailable. Please try again later. | NL: Inloggen met Apple is tijdelijk niet beschikbaar. Probeer het later opnieuw.
- `error.invalid_apple_token` | EN: Sign in with Apple failed. Please try again. | NL: Inloggen met Apple is mislukt. Probeer opnieuw.

## Apple sign in

- `appleSignIn.title` | EN: Sign in with Apple | NL: Log in met Apple
- `appleSignIn.error` | EN: Sign in with Apple failed. Please try again. | NL: Inloggen met Apple is mislukt. Probeer opnieuw.

## Timer

- `timer.start` | EN: Start | NL: Start
- `timer.stop` | EN: Stop | NL: Stop
- `timer.stopHint` | EN: Stops the timer and saves the entry | NL: Stopt de timer en bewaart de registratie
- `timer.idlePrompt` | EN: Enter an activity name to start | NL: Voer een activiteitsnaam in om te starten | 1.32x-REVIEW
- `timer.namePlaceholder` | EN: What did you work on? | NL: Waaraan heb je gewerkt? | je
- `timer.saved` | EN: Saved | NL: Bewaard | 1.40x-REVIEW
- `timer.saving` | EN: Saving… | NL: Bewaren…
- `timer.running` | EN: Running | NL: Loopt
- `timer.ready` | EN: Ready | NL: Klaar
- `timer.chooserRecent` | EN: Recent | NL: Recent | TIGHT
- `timer.recentsEmptyHint` | EN: Activities you track will appear here. | NL: Activiteiten die je bijhoudt, verschijnen hier. | je
- `timer.selectActivity` | EN: Select %@ | NL: Selecteer %@ | 1.33x-REVIEW
- `timer.compactStop` | EN: Stop and save timer | NL: Timer stoppen en bewaren
- `timer.compactRunning` | EN: %@, timer running | NL: %@, timer loopt
- `timer.startedAt` | EN: Started %@ | NL: Gestart %@
- `timer.startedYesterday` | EN: Started yesterday %@ | NL: Gisteren gestart %@
- `timer.startEditorTitle` | EN: Start time | NL: Starttijd | TIGHT
- `timer.startToday` | EN: Today | NL: Vandaag | 1.40x-REVIEW
- `timer.startYesterday` | EN: Yesterday | NL: Gisteren
- `timer.startConfirm` | EN: Confirm start time | NL: Starttijd bevestigen
- `timer.startForward15` | EN: Move start 15 minutes later | NL: Start 15 minuten later zetten
- `timer.startForward30` | EN: Move start 30 minutes later | NL: Start 30 minuten later zetten

## Live Activity (renders in the widget extension from the shared strings)

- `activity.savedWithDuration` | EN: Saved %@ | NL: Bewaard %@

## App shell

- `tab.track` | EN: Track | NL: Track | TIGHT
- `tab.history` | EN: History | NL: Geschiedenis | TIGHT; 1.71x-REVIEW
- `tab.insights` | EN: Insights | NL: Inzichten | TIGHT
- `profile.title` | EN: Profile | NL: Profiel
- `profile.account` | EN: Account | NL: Account
- `profile.signOut` | EN: Sign Out | NL: Uitloggen
- `profile.syncNow` | EN: Sync now | NL: Nu synchroniseren | 2.12x-REVIEW
- `profile.syncing` | EN: Syncing… | NL: Synchroniseren… | 1.88x-REVIEW
- `profile.syncedSuccessfully` | EN: Synced successfully | NL: Gesynchroniseerd
- `profile.lastSynced.ago` | EN: %@ ago | NL: %@ geleden | TIGHT; 1.67x-REVIEW
- `profile.lastSynced.justNow` | EN: Less than a minute ago | NL: Minder dan een minuut geleden | 1.32x-REVIEW
- `profile.syncError` | EN: Sync failed. Try again. | NL: Synchroniseren mislukt. Probeer opnieuw. | 1.74x-REVIEW
- `profile.categories` | EN: Categories | NL: Categorieën
- `profile.onDevice` | EN: On This Device | NL: Op dit apparaat
- `profile.onDeviceFooter` | EN: Categories and time entries are stored on this device. Sync is optional. | NL: Categorieën en tijdregistraties worden op dit apparaat bewaard. Synchronisatie is optioneel.
- `profile.eraseLocalData` | EN: Erase local data | NL: Lokale gegevens wissen | 1.38x-REVIEW
- `profile.eraseLocalDataConfirmTitle` | EN: Erase local data? | NL: Lokale gegevens wissen? | 1.35x-REVIEW
- `profile.eraseLocalDataConfirmMessage` | EN: This permanently deletes all categories, entries, and pending sync data on this device, and signs you out. | NL: Hiermee verwijder je alle categorieën, registraties en openstaande synchronisatiegegevens op dit apparaat definitief, en word je uitgelogd. | je; 1.31x-REVIEW
- `profile.eraseConfirm` | EN: Erase | NL: Wis
- `profile.eraseCancel` | EN: Cancel | NL: Annuleer | 1.33x-REVIEW

## technical term — identical in ru).

- `profile.versionDebugSuffix` | EN: Debug | NL: Debug

## universal technical term — identical in ru).

- `profile.versionInternalSuffix` | EN: Internal | NL: Internal

## Destination empty states

- `history.emptyTitle` | EN: Nothing here yet | NL: Nog niets hier
- `history.emptySubtitle` | EN: Your completed sessions will form a timeline here. | NL: Je voltooide sessies vormen hier een tijdlijn. | je
- `insights.emptyTitle` | EN: Nothing here yet | NL: Nog niets hier
- `insights.emptySubtitle` | EN: Patterns emerge after you have tracked a little time. | NL: Patronen verschijnen zodra je wat tijd hebt geregistreerd. | je

## History day-group labels

- `history.day.today` | EN: Today | NL: Vandaag | TIGHT; 1.40x-REVIEW
- `history.day.yesterday` | EN: Yesterday | NL: Gisteren | TIGHT

## In-progress indicator

- `history.inProgress` | EN: In progress | NL: Bezig | TIGHT

## Day total suffix

- `history.tracked` | EN: tracked | NL: geregistreerd | TIGHT; 1.86x-REVIEW

## Notes indicator (history-entry-list)

- `history.hasNotes` | EN: has notes | NL: heeft notities | TIGHT; 1.56x-REVIEW

## History search (history-search)

- `history.matching` | EN: matching | NL: overeenkomende | 1.75x-REVIEW
- `history.search.prompt` | EN: Search entries by name and category | NL: Zoek registraties op naam en categorie
- `history.search.noResults` | EN: No matching entries | NL: Geen overeenkomende registraties | 1.68x-REVIEW
- `history.search.noResults.subtitle` | EN: Try different words or dates. | NL: Probeer andere woorden of datums.
- `history.search.clear` | EN: Clear search | NL: Zoekopdracht wissen | 1.58x-REVIEW
- `history.search.hint` | EN: Example: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes | NL: Voorbeeld: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes
- `history.search.notesLabel` | EN: Notes: | NL: Notities: | 1.50x-REVIEW
- `history.search.error.unknown` | EN: Unknown qualifier "%@". Use in:, started:, ended:, duration:, or has:. | NL: Onbekende kwalificatie "%@". Gebruik in:, started:, ended:, duration: of has:.
- `history.search.error.scope` | EN: Unknown field "%@". Use name, categories, or notes. | NL: Onbekend veld "%@". Gebruik name, categories of notes.
- `history.search.error.empty` | EN: Missing value after "%@". | NL: Waarde ontbreekt na "%@".
- `history.search.error.quote` | EN: Unfinished quote. Close every " and use \" or \\ inside phrases. | NL: Niet-afgesloten aanhalingsteken. Sluit elke " af en gebruik \" of \\ in woordgroepen. | 1.33x-REVIEW
- `history.search.error.date` | EN: Check the date after "%@". Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ, or HH:MM. | NL: Controleer de datum na "%@". Gebruik YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ of HH:MM.
- `history.search.error.range` | EN: Check the range "%@". Use A..B, A..*, or *..B with the earlier bound first. | NL: Controleer het bereik "%@". Gebruik A..B, A..* of *..B met eerst de vroegste grens.
- `history.search.error.operator` | EN: Check "%@". Use AND/OR between groups; parentheses and negated qualifiers (except -has:notes and -has:category) are not supported. | NL: Controleer "%@". Gebruik AND/OR tussen groepen; haakjes en ontkende kwalificaties (behalve -has:notes en -has:category) worden niet ondersteund.
- `history.search.error.has` | EN: Check has:"%@". Use has:notes or has:category (negate with -has:). | NL: Controleer has:"%@". Gebruik has:notes of has:category (ontken met -has:).
- `history.search.error.time` | EN: Check the time in "%@". Use HH:MM or HH:MM:SS (00:00–23:59). | NL: Controleer de tijd in "%@". Gebruik HH:MM of HH:MM:SS (00:00–23:59).
- `history.search.error.duration` | EN: Check the duration in "%@". Use d/h/m/s units, e.g. 1h, 90m, 2d5h (largest unit first). | NL: Controleer de duur in "%@". Gebruik d/h/m/s-eenheden, bijv. 1h, 90m, 2d5h (grootste eenheid eerst).

## History pull-to-refresh (history-pull-to-sync)

- `history.pull.offline` | EN: You're offline. Connect and try again. | NL: Je bent offline. Maak verbinding en probeer opnieuw. | je; 1.37x-REVIEW
- `history.syncError.title` | EN: Sync failed | NL: Synchroniseren mislukt | 2.00x-REVIEW
- `common.ok` | EN: OK | NL: OK

## Insights breakdown (insights-breakdown)

- `insights.period.today` | EN: Today | NL: Vandaag | TIGHT; 1.40x-REVIEW
- `insights.period.week` | EN: This week | NL: Deze week | TIGHT
- `insights.period.all` | EN: All time | NL: Alles | TIGHT
- `insights.lens.category` | EN: By category | NL: Per categorie | TIGHT
- `insights.lens.activity` | EN: By activity | NL: Per activiteit | TIGHT
- `insights.noCategory` | EN: Without category | NL: Zonder categorie
- `insights.footnote` | EN: An entry with several categories counts fully toward each. | NL: Een registratie met meerdere categorieën telt volledig mee voor elk ervan. | TIGHT
- `insights.empty.today` | EN: Nothing tracked today yet. | NL: Vandaag nog niets geregistreerd.
- `insights.empty.week` | EN: Nothing tracked this week yet. | NL: Deze week nog niets geregistreerd.

## Log Time sheet (manual-entry spec)

- `logTime.title` | EN: Log Time | NL: Tijd loggen | 1.38x-REVIEW
- `logTime.cancel` | EN: Cancel | NL: Annuleer | 1.33x-REVIEW
- `logTime.starts` | EN: Starts | NL: Start
- `logTime.ends` | EN: Ends | NL: Einde

## Unified entry form (entry-editor spec: EDIT modes)

- `entry.editTitle` | EN: Edit entry | NL: Registratie bewerken | 2.00x-REVIEW
- `entry.dismissLabel` | EN: Close | NL: Sluit
- `entry.confirmAddLabel` | EN: Add entry | NL: Registratie toevoegen | 2.33x-REVIEW
- `entry.confirmSaveLabel` | EN: Save entry | NL: Registratie bewaren | 1.90x-REVIEW
- `entry.deleteTitle` | EN: Delete this entry? | NL: Deze registratie verwijderen? | 1.61x-REVIEW
- `entry.deleteMessage` | EN: This entry will be deleted. You can shake to undo. | NL: Deze registratie wordt verwijderd. Schud om ongedaan te maken. | je
- `entry.deleteConfirm` | EN: Delete | NL: Verwijder | 1.50x-REVIEW
- `entry.staleError` | EN: This entry changed elsewhere. Dismiss and reopen it, then try again. | NL: Deze registratie is elders gewijzigd. Sluit deze en open hem opnieuw, en probeer het dan nog eens. | 1.44x-REVIEW
- `entry.nameLabel` | EN: Name | NL: Naam
- `entry.namePlaceholder` | EN: e.g. Gym | NL: bijv. Sportschool | 2.12x-REVIEW
- `entry.duration` | EN: Duration: %@ | NL: Duur: %@
- `entry.invalidInterval` | EN: End must be after Start | NL: Einde moet na Start liggen
- `entry.categoriesLabel` | EN: Categories | NL: Categorieën
- `entry.notesLabel` | EN: Notes | NL: Notities | 1.60x-REVIEW
- `entry.notesPlaceholder` | EN: Optional notes | NL: Optionele notities

## History manual entry (add-manual-entry)

- `history.logTime` | EN: Log time | NL: Tijd loggen | 1.38x-REVIEW

## Name picker (dedicated-name-picker: shared push page)

- `name.clear` | EN: Clear name | NL: Naam wissen
- `name.pickerTitle` | EN: Choose name | NL: Kies een naam
- `name.pickerNoMatchHint` | EN: No matches — Done will use “%@” as a new name. | NL: Geen overeenkomsten — Gereed gebruikt “%@” als nieuwe naam.
- `notes.editorSubtitle` | EN: %@ • %d/2000 | NL: %@ • %d/2000
- `notes.editorCounter` | EN: %d/2000 | NL: %d/2000
- `notes.editorPlaceholder` | EN: Dear diary... | NL: Lief dagboek...

## Post-stop notes decision (preserve-running-notes-on-live-stop)

- `notes.stopDecisionTitle` | EN: Timer stopped | NL: Timer gestopt
- `notes.stopDecisionMessage` | EN: You have unsaved note changes. Review them before saving? | NL: Je hebt niet-bewaarde notitiewijzigingen. Bekijk ze vóór het bewaren? | je
- `notes.stopDecisionReview` | EN: Review Notes | NL: Notities bekijken | 1.42x-REVIEW
- `notes.stopDecisionDiscard` | EN: Discard Changes | NL: Wijzigingen verwerpen | 1.40x-REVIEW

## Starter categories (category-management spec, seed requirement)

- `category.seed.work` | EN: Work | NL: Werk
- `category.seed.hobby` | EN: Hobby | NL: Hobby
- `category.seed.sport` | EN: Sport | NL: Sport
- `category.seed.education` | EN: Education | NL: Opleiding
- `category.seed.relax` | EN: Relax | NL: Ontspanning | 2.20x-REVIEW
- `category.seed.sleep` | EN: Sleep | NL: Slaap
- `category.seed.entertainment` | EN: Entertainment | NL: Amusement
- `category.seed.food` | EN: Food | NL: Eten

## Undo (chip selection accessibility)

- `undo.selected` | EN: Selected | NL: Geselecteerd | 1.50x-REVIEW
- `undo.notSelected` | EN: Not selected | NL: Niet geselecteerd | 1.42x-REVIEW
- `undo.selectedPosition` | EN: Selected, %d of %d | NL: Geselecteerd, %d van %d

## Manage categories (category-management D4)

- `manage.categories.title` | EN: Categories | NL: Categorieën
- `manage.categories.add` | EN: Add category | NL: Categorie toevoegen | 1.58x-REVIEW
- `manage.categories.emptyTitle` | EN: No categories yet | NL: Nog geen categorieën
- `manage.categories.emptySubtitle` | EN: Add one to tag your entries. | NL: Voeg er een toe om je registraties te labelen. | je; 1.64x-REVIEW
- `manage.categories.rowA11y` | EN: Category | NL: Categorie
- `manage.categories.editHint` | EN: Double-tap to edit. | NL: Dubbeltik om te bewerken. | 1.32x-REVIEW
- `manage.categories.loading` | EN: Loading categories… | NL: Categorieën laden…
- `delete.category.title` | EN: Delete category? | NL: Categorie verwijderen? | 1.38x-REVIEW
- `delete.category.message` | EN: %@ will be untagged from all entries. Your entries are kept. You can shake to undo. | NL: %@ wordt bij alle registraties losgekoppeld. Je registraties blijven behouden. Schud om ongedaan te maken. | je
- `delete.category.confirm` | EN: Delete | NL: Verwijder | 1.50x-REVIEW
- `error.categoryExists` | EN: A category with this name already exists. | NL: Er bestaat al een categorie met deze naam.
- `error.conflict` | EN: Edited on another device. Showing the latest version. | NL: Bewerkt op een ander apparaat. De nieuwste versie wordt getoond.
- `error.localPersistence` | EN: Could not save locally. Please try again. | NL: Kon niet lokaal worden bewaard. Probeer opnieuw.

## Category editor (category-management D4)

- `categoryEditor.createTitle` | EN: New category | NL: Nieuwe categorie | 1.33x-REVIEW
- `categoryEditor.editTitle` | EN: Edit category | NL: Categorie bewerken | 1.38x-REVIEW
- `categoryEditor.nameLabel` | EN: Name | NL: Naam
- `categoryEditor.namePlaceholder` | EN: e.g. Sport | NL: bijv. Sport
- `categoryEditor.iconLabel` | EN: Icon | NL: Symbool | 1.75x-REVIEW
- `categoryEditor.iconUnavailable` | EN: This icon is unavailable on this iOS version and is shown as a tag. | NL: Dit symbool is niet beschikbaar in deze iOS-versie en wordt als label getoond.
- `categoryEditor.save` | EN: Save | NL: Bewaar | 1.50x-REVIEW
- `categoryEditor.cancel` | EN: Cancel | NL: Annuleer | 1.33x-REVIEW
- `categoryEditor.dismissLabel` | EN: Close | NL: Sluit
- `categoryEditor.confirmSaveLabel` | EN: Save category | NL: Categorie bewaren | 1.31x-REVIEW
- `categoryEditor.delete` | EN: Delete category | NL: Categorie verwijderen | 1.40x-REVIEW
- `category.nameRequired` | EN: Enter a category name. | NL: Voer een categorienaam in.
- `category.nameTooLong` | EN: Name must be at most 60 characters. | NL: Naam mag uit maximaal 60 tekens bestaan.

## Catalog icon accessibility names

- `catalogIcon.clock` | EN: Clock | NL: Klok
- `catalogIcon.laptopcomputer` | EN: Laptop | NL: Laptop
- `catalogIcon.briefcase` | EN: Briefcase | NL: Aktetas
- `catalogIcon.book` | EN: Book | NL: Boek
- `catalogIcon.pencil.and.ruler` | EN: Pencil and ruler | NL: Potlood en liniaal
- `catalogIcon.brain.head.profile` | EN: Brain | NL: Brein
- `catalogIcon.figure.walk` | EN: Walking | NL: Wandelen
- `catalogIcon.figure.run` | EN: Running | NL: Hardlopen
- `catalogIcon.figure.strengthtraining` | EN: Strength training | NL: Krachttraining
- `catalogIcon.figure.yoga` | EN: Yoga | NL: Yoga
- `catalogIcon.figure.cycling` | EN: Cycling | NL: Fietsen
- `catalogIcon.figure.swimming` | EN: Swimming | NL: Zwemmen
- `catalogIcon.figure.soccer` | EN: Soccer | NL: Voetbal
- `catalogIcon.figure.basketball` | EN: Basketball | NL: Basketbal
- `catalogIcon.figure.tennis` | EN: Tennis | NL: Tennis
- `catalogIcon.figure.gymnastics` | EN: Gymnastics | NL: Gymnastiek
- `catalogIcon.figure.mindandbody` | EN: Mind and body | NL: Lichaam en geest
- `catalogIcon.figure.core.training` | EN: Core training | NL: Coretraining
- `catalogIcon.dumbbell` | EN: Dumbbell | NL: Halter
- `catalogIcon.bicycle` | EN: Bicycle | NL: Fiets
- `catalogIcon.books` | EN: Books | NL: Boeken
- `catalogIcon.graduationcap` | EN: Graduation cap | NL: Afstudeerhoed
- `catalogIcon.desktopcomputer` | EN: Desktop computer | NL: Desktopcomputer
- `catalogIcon.keyboard` | EN: Keyboard | NL: Toetsenbord | 1.38x-REVIEW
- `catalogIcon.gamecontroller` | EN: Game controller | NL: Gamecontroller
- `catalogIcon.fork.knife` | EN: Fork and knife | NL: Vork en mes
- `catalogIcon.cup.and.saucer` | EN: Cup and saucer | NL: Kop en schotel
- `catalogIcon.carrot` | EN: Carrot | NL: Wortel
- `catalogIcon.bed.double` | EN: Bed | NL: Bed
- `catalogIcon.moon.stars` | EN: Moon and stars | NL: Maan en sterren
- `catalogIcon.moon.zzz` | EN: Sleeping moon | NL: Slapende maan
- `catalogIcon.film` | EN: Film | NL: Film
- `catalogIcon.music.note` | EN: Music note | NL: Muzieknoot
- `catalogIcon.guitar` | EN: Guitar | NL: Gitaar
- `catalogIcon.camera` | EN: Camera | NL: Camera
- `catalogIcon.tv` | EN: Television | NL: Televisie
- `catalogIcon.musicalnotes` | EN: Music notes | NL: Muzieknoten
- `catalogIcon.paintbrush` | EN: Paintbrush | NL: Kwast
- `catalogIcon.house` | EN: House | NL: Huis
- `catalogIcon.car.fill` | EN: Car | NL: Auto | 1.33x-REVIEW
- `catalogIcon.airplane` | EN: Airplane | NL: Vliegtuig
- `catalogIcon.cart` | EN: Shopping cart | NL: Winkelwagen
- `catalogIcon.phone` | EN: Phone | NL: Telefoon | 1.60x-REVIEW
- `catalogIcon.hammer` | EN: Hammer | NL: Hamer
- `catalogIcon.heart` | EN: Heart | NL: Hart
- `catalogIcon.leaf` | EN: Leaf | NL: Blad
- `catalogIcon.sparkles` | EN: Sparkles | NL: Sterretjes
- `catalogIcon.pawprint` | EN: Paw print | NL: Pootafdruk
- `catalogIcon.dog` | EN: Dog | NL: Hond | 1.33x-REVIEW
- `catalogIcon.cat` | EN: Cat | NL: Kat
- `catalogIcon.fish` | EN: Fish | NL: Vis
- `catalogIcon.bird` | EN: Bird | NL: Vogel
- `catalogIcon.washer` | EN: Washer | NL: Wasmachine | 1.67x-REVIEW
- `catalogIcon.dryer` | EN: Dryer | NL: Droger
- `catalogIcon.dishwasher` | EN: Dishwasher | NL: Vaatwasser
- `catalogIcon.refrigerator` | EN: Refrigerator | NL: Koelkast
- `catalogIcon.sofa` | EN: Sofa | NL: Bank
- `catalogIcon.shower` | EN: Shower | NL: Douche
- `catalogIcon.lamp.table` | EN: Table lamp | NL: Tafellamp
- `catalogIcon.person.2` | EN: People | NL: Mensen
- `catalogIcon.figure.and.child.holdinghands` | EN: Family | NL: Gezin
- `catalogIcon.stroller` | EN: Stroller | NL: Kinderwagen | 1.38x-REVIEW
- `catalogIcon.teddybear` | EN: Teddy bear | NL: Teddybeer
- `catalogIcon.stethoscope` | EN: Stethoscope | NL: Stethoscoop
- `catalogIcon.pill` | EN: Pill | NL: Pil
- `catalogIcon.tag` | EN: Tag | NL: Label | 1.67x-REVIEW

## Day planner (add-day-planner)

- `planner.title` | EN: My Day | NL: Mijn dag | 1.33x-REVIEW
- `planner.progressLabel` | EN: Done %1$d of %2$d | NL: Klaar %1$d van %2$d | TIGHT
- `planner.emptyHint` | EN: No tasks yet. Add one below. | NL: Nog geen taken. Voeg er hieronder een toe. | 1.50x-REVIEW
- `planner.inProgress` | EN: In progress | NL: Bezig
- `planner.composerPlaceholder` | EN: Add a task | NL: Taak toevoegen | TIGHT; 1.40x-REVIEW
- `planner.createTitle` | EN: New task | NL: Nieuwe taak | 1.38x-REVIEW
- `planner.add` | EN: Add | NL: Voeg toe | 2.67x-REVIEW
- `planner.editorTitle` | EN: Edit task | NL: Taak bewerken | 1.44x-REVIEW
- `planner.save` | EN: Save | NL: Bewaar | 1.50x-REVIEW
- `planner.markDone` | EN: Mark done | NL: Markeer als klaar | 1.89x-REVIEW
- `planner.reopen` | EN: Reopen | NL: Heropen
- `planner.noMatch` | EN: No matches | NL: Geen overeenkomsten | 1.90x-REVIEW
- `planner.reorder` | EN: Reorder | NL: Herschikken | 1.57x-REVIEW
- `planner.blockedStart` | EN: Stop the timer first. | NL: Stop eerst de timer.
- `planner.nameTooLong` | EN: Name is too long (max %lld characters). | NL: Naam is te lang (max. %lld tekens).
- `planner.deleteRunning` | EN: You can't delete the running task | NL: De lopende taak kun je niet verwijderen | je

## plural (stringsdict)

- `history.search.summary[one]` | EN: %d matching entry | NL: %d overeenkomende registratie | 1.71x-REVIEW
- `history.search.summary[other]` | EN: %d matching entries | NL: %d overeenkomende registraties | 1.58x-REVIEW
