# Judge packet — full Dutch pass (family C input, 316 keys + 2 plural branches)

Product: Lifio, a personal time-tracking iOS app. Target locale: Netherlands Dutch (nl-NL).
For EACH row: compare SOURCE (English) vs CANDIDATE (Dutch), using BACK-TRANSLATION as a cross-check, and return verdict PASS / REVISE / BLOCK plus a one-line rationale.
Review criteria:
1. Semantic accuracy: the candidate must mean the same as the source, including the exact action, counts, and conditions.
2. Register consistency: informal je throughout (imperatives like Ga/Vul/Probeer, possessives je/jouw, never u/uw). Flag any formal-address slip.
3. Placeholders and technical tokens preserved exactly in identity and count: %@, %d, %lld, %1$d, %2$d, and untranslated tokens (in:, started:, ended:, duration:, has:, AND/OR, -has:, HH:MM, d/h/m/s units, YYYY-MM-DD). Positional reordering of placeholders is ALLOWED for Dutch word order; added/dropped/changed placeholders are defects.
4. Netherlands Dutch orthography: closed compounds for multi-word labels, no Flemish (nl-BE) usage, Dutch quotes for cited UI terms only where the source cites a term.
5. Tight-surface fit: rows marked TIGHT render in fixed-size UI (tabs, buttons, day headers, Live Activity). An accurate but needlessly long candidate should be REVISE with a shorter accurate alternative; BLOCK only truncation-certain or semantically wrong text.
6. Flag any bidirectional-text hazard (wrong order, unisolated Latin runs, invisible controls).
Output: one line per ID - `ID | verdict | rationale`. No other text.

| ID | L10n key | Tight | Area context | Element | Source (EN) | Candidate (NL) | Back-translation (EN) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| NL-0001 | app.name |  | Application identity: the product name as shown by the operating system. | interface text | Lifio | Lifio |  |
| NL-0002 | welcome.tagline |  | First-run greeting screen: product tagline and the entry points for email sign-in and guest use. | interface text | Personal time tracker. | Persoonlijke tijdregistratie. |  |
| NL-0003 | welcome.continueWithEmail |  | First-run greeting screen: product tagline and the entry points for email sign-in and guest use. | button or action label | Continue with Email | Ga verder met e-mail |  |
| NL-0004 | authGate.title |  | Access gate heading shown when authentication is required before tracking. | heading text | Log in to start tracking | Log in om tijd te registreren |  |
| NL-0005 | welcome.guestAction |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | Continue without an account | Ga verder zonder account |  |
| NL-0006 | welcome.syncOptionalNote |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | explanatory body text | An account is only needed to sync across devices. | Een account heb je alleen nodig om tussen apparaten te synchroniseren. |  |
| NL-0007 | profile.enableSync | TIGHT | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | Enable sync | Synchronisatie inschakelen |  |
| NL-0008 | profile.guestFooter |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | explanatory body text | Your history stays on this device until you enable sync. | Je geschiedenis blijft op dit apparaat staan totdat je synchronisatie inschakelt. |  |
| NL-0009 | guest.deleteLocalData | TIGHT | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | Delete local data | Lokale gegevens verwijderen |  |
| NL-0010 | guest.deleteLocalDataConfirmTitle | TIGHT | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | heading text | Delete local data? | Lokale gegevens verwijderen? |  |
| NL-0011 | guest.deleteLocalDataConfirmMessage |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | explanatory body text | This permanently deletes all time entries, tasks, categories, drafts, and pending local data on this device. No account is involved, so there is nothing to sync or recover afterwards. | Hiermee verwijder je alle tijdregistraties, taken, categorieën, concepten en openstaande lokale gegevens op dit apparaat definitief. Er is geen account betrokken, dus er valt daarna niets te synchroniseren of te herstellen. |  |
| NL-0012 | syncEnrollment.title | TIGHT | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | heading text | Enable sync | Synchronisatie inschakelen |  |
| NL-0013 | syncEnrollment.message |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | explanatory body text | Your on-device history, categories and tasks are added to your account automatically. Existing account data is kept. | Je geschiedenis, categorieën en taken op dit apparaat worden automatisch aan je account toegevoegd. Bestaande accountgegevens blijven behouden. |  |
| NL-0014 | syncEnrollment.preparing |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | Preparing your account… | Je account voorbereiden… |  |
| NL-0015 | syncEnrollment.cancel | TIGHT | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | Cancel | Annuleer |  |
| NL-0016 | syncEnrollment.retry | TIGHT | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | Try again | Probeer opnieuw |  |
| NL-0017 | syncEnrollment.error.preparation |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | Couldn’t prepare your account. Check your connection and try again. | Je account kon niet worden voorbereid. Controleer je verbinding en probeer opnieuw. |  |
| NL-0018 | syncEnrollment.error.inProgress |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | Sync setup is already in progress. | De synchronisatie-instelling is al bezig. |  |
| NL-0019 | syncEnrollment.error.noDataset |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | There is no on-device history to import. | Er is geen geschiedenis op dit apparaat om te importeren. |  |
| NL-0020 | syncEnrollment.error.cancelled |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | Sync setup was cancelled. | De synchronisatie-instelling is geannuleerd. |  |
| NL-0021 | syncEnrollment.error.unavailable |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | Sync setup is unavailable. Try again. | De synchronisatie-instelling is niet beschikbaar. Probeer opnieuw. |  |
| NL-0022 | track.resumeDormant |  | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | Resume %@ | %@ hervatten |  |
| NL-0023 | emailEntry.title |  | Email entry screen: title, field label, explanatory subtitle, and the continue action. | heading text | Continue with Email | Ga verder met e-mail |  |
| NL-0024 | emailEntry.email |  | Email entry screen: title, field label, explanatory subtitle, and the continue action. | interface text | Email | E-mail |  |
| NL-0025 | emailEntry.subtitle |  | Email entry screen: title, field label, explanatory subtitle, and the continue action. | heading text | Enter your email and we’ll send you a one-time code. | Vul je e-mailadres in en we sturen je een eenmalige code. |  |
| NL-0026 | emailEntry.submit | TIGHT | Email entry screen: title, field label, explanatory subtitle, and the continue action. | button or action label | Continue | Ga verder |  |
| NL-0027 | otp.title |  | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | heading text | Enter Code | Voer code in |  |
| NL-0028 | otp.sentTo |  | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | interface text | Enter the 6-digit code sent to %@ | Voer de 6-cijferige code in die naar %@ is gestuurd |  |
| NL-0029 | otp.resend | TIGHT | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | button or action label | Resend code | Code opnieuw sturen |  |
| NL-0030 | otp.resendCountdown |  | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | button or action label | Resend code in %ds | Code opnieuw sturen over %ds |  |
| NL-0031 | otp.codeLabel |  | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | label text | One-time code, %d digits | Eenmalige code, %d cijfers |  |
| NL-0032 | otp.codeHint |  | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | explanatory body text | Double tap to edit | Dubbeltik om te bewerken |  |
| NL-0033 | signOut.cancel | TIGHT | Sign-out confirmation sheet: cancel action. | button or action label | Cancel | Annuleer |  |
| NL-0034 | account.title |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Account | Account |  |
| NL-0035 | account.identitySection |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | Account | Account |  |
| NL-0036 | account.identityFooter |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Signing out keeps this device's data. Signing back in restores it. | Bij uitloggen blijven de gegevens op dit apparaat bewaard. Opnieuw inloggen herstelt ze. |  |
| NL-0037 | account.thisDeviceSection |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | This Device | Dit apparaat |  |
| NL-0038 | account.thisDeviceFooter |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Removes only this account's data from this device and signs you out. Synced data stays on the relay. | Verwijdert alleen de gegevens van dit account van dit apparaat en logt je uit. Gesynchroniseerde gegevens blijven op de relay staan. |  |
| NL-0039 | account.deleteLocalData |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | button or action label | Delete local data | Lokale gegevens verwijderen |  |
| NL-0040 | account.signOutConfirmTitle |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Sign out? | Uitloggen? |  |
| NL-0041 | account.signOutConfirmMessage |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | You will be signed out on this device. Your data stays on this device and on the relay. | Je wordt op dit apparaat uitgelogd. Je gegevens blijven op dit apparaat en op de relay staan. |  |
| NL-0042 | account.permanentSection |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | Permanent Deletion | Definitief verwijderen |  |
| NL-0043 | account.permanentFooter |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Permanently deletes your Lifio account and synced data, plus this account's data on this device. Your other devices will be signed out. | Verwijdert je Lifio-account en gesynchroniseerde gegevens definitief, plus de gegevens van dit account op dit apparaat. Je andere apparaten worden uitgelogd. |  |
| NL-0044 | account.deleteTitle | TIGHT | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Delete account and local data? | Account en lokale gegevens verwijderen? |  |
| NL-0045 | account.deleteMessage |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | This permanently deletes your Lifio account and all synced entries, categories, and notes, and removes this account's data from this device. Your other devices will be signed out. | Hiermee verwijder je je Lifio-account en alle gesynchroniseerde registraties, categorieën en notities definitief, en worden de gegevens van dit account van dit apparaat verwijderd. Je andere apparaten worden uitgelogd. |  |
| NL-0046 | account.deleteConfirm | TIGHT | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | button or action label | Delete account and local data | Account en lokale gegevens verwijderen |  |
| NL-0047 | account.deletingProgress |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | Deleting account… | Account verwijderen… |  |
| NL-0048 | account.deleteError |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Could not delete your account. Please try again. | Je account kon niet worden verwijderd. Probeer opnieuw. |  |
| NL-0049 | account.deleteFailedTitle |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Couldn't delete account | Account kon niet worden verwijderd |  |
| NL-0050 | account.deleteOffline |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | button or action label | You are offline. Connect and try again. | Je bent offline. Maak verbinding en probeer opnieuw. |  |
| NL-0051 | account.deleteOfflineTitle |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | You're offline | Je bent offline |  |
| NL-0052 | account.stillExists |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | Your account still exists. No data was deleted. | Je account bestaat nog. Er zijn geen gegevens verwijderd. |  |
| NL-0053 | account.stillExistsTitle |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Account still exists | Account bestaat nog |  |
| NL-0054 | account.pendingAppleUnlink |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | Account deleted. Apple authorization unlinking is still in progress and completes automatically. | Account verwijderd. Het ontkoppelen van de Apple-autorisatie loopt nog en wordt automatisch voltooid. |  |
| NL-0055 | account.cleanupRetryTitle |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Finish account cleanup | Accountopruiming voltooien |  |
| NL-0056 | account.cleanupRetryMessage |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Your account was deleted, but some local data could not be removed. Retry cleanup now. | Je account is verwijderd, maar sommige lokale gegevens konden niet worden verwijderd. Probeer de opruiming nu opnieuw. |  |
| NL-0057 | account.cleanupRetryConfirm |  | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | button or action label | Clean up now | Nu opruimen |  |
| NL-0058 | common.and |  | Inline validation fragments shown beneath editor fields. | interface text | and | en |  |
| NL-0059 | validation.emailEmpty |  | Inline validation fragments shown beneath editor fields. | interface text | Email is required. | E-mailadres is verplicht. |  |
| NL-0060 | validation.email.prefix |  | Inline validation fragments shown beneath editor fields. | label text | Email must | E-mailadres moet |  |
| NL-0061 | validation.email.rule.invalid |  | Inline validation fragments shown beneath editor fields. | interface text | be a valid email address | een geldig e-mailadres zijn |  |
| NL-0062 | validation.email.rule.tooLong |  | Inline validation fragments shown beneath editor fields. | interface text | be at most 254 characters | uit maximaal 254 tekens bestaan |  |
| NL-0063 | validation.otpEmpty |  | Inline validation fragments shown beneath editor fields. | interface text | Enter the code. | Voer de code in. |  |
| NL-0064 | validation.otp.prefix |  | Inline validation fragments shown beneath editor fields. | label text | Code must | Code moet |  |
| NL-0065 | validation.otp.rule.invalid |  | Inline validation fragments shown beneath editor fields. | interface text | be a 6-digit code | een 6-cijferige code zijn |  |
| NL-0066 | error.invalid_body |  | Server error banners mapped from API error codes. | interface text | Please check your input. | Controleer je invoer. |  |
| NL-0067 | error.internal_error |  | Server error banners mapped from API error codes. | explanatory body text | The server encountered an error. Please try again. | Er is een serverfout opgetreden. Probeer opnieuw. |  |
| NL-0068 | error.rate_limited |  | Server error banners mapped from API error codes. | interface text | Too many attempts. Try again later. | Te veel pogingen. Probeer het later opnieuw. |  |
| NL-0069 | error.invalid_otp |  | Server error banners mapped from API error codes. | interface text | Incorrect code. Try again. | Onjuiste code. Probeer opnieuw. |  |
| NL-0070 | error.otp_expired |  | Server error banners mapped from API error codes. | interface text | This code has expired. Request a new one. | Deze code is verlopen. Vraag een nieuwe aan. |  |
| NL-0071 | error.otp_attempts_exceeded |  | Server error banners mapped from API error codes. | interface text | Too many attempts. Request a new code. | Te veel pogingen. Vraag een nieuwe code aan. |  |
| NL-0072 | error.invalid_refresh |  | Server error banners mapped from API error codes. | interface text | Session expired. Please sign in again. | Sessie verlopen. Log opnieuw in. |  |
| NL-0073 | error.token_reuse |  | Server error banners mapped from API error codes. | interface text | Session invalidated for security. Please sign in again. | Sessie is om veiligheidsredenen ongeldig gemaakt. Log opnieuw in. |  |
| NL-0074 | error.offline |  | Server error banners mapped from API error codes. | interface text | You are offline. | Je bent offline. |  |
| NL-0075 | error.unknown |  | Server error banners mapped from API error codes. | interface text | Something went wrong. Please try again. | Er is iets misgegaan. Probeer opnieuw. |  |
| NL-0076 | error.unauthorized |  | Server error banners mapped from API error codes. | interface text | Session expired. Please sign in again. | Sessie verlopen. Log opnieuw in. |  |
| NL-0077 | error.invalid_request |  | Server error banners mapped from API error codes. | interface text | Missing device information. Please update the app and try again. | Apparaatgegevens ontbreken. Werk de app bij en probeer opnieuw. |  |
| NL-0078 | error.refresh_expired |  | Server error banners mapped from API error codes. | interface text | Session expired. Please sign in again. | Sessie verlopen. Log opnieuw in. |  |
| NL-0079 | error.refresh_attempt_completed |  | Server error banners mapped from API error codes. | interface text | Session already updated. Please try again. | Sessie is al bijgewerkt. Probeer opnieuw. |  |
| NL-0080 | error.refresh_attempt_conflict |  | Server error banners mapped from API error codes. | interface text | Sign-in conflict. Please try again. | Inlogconflict. Probeer opnieuw. |  |
| NL-0081 | error.apple_not_configured |  | Server error banners mapped from API error codes. | interface text | Sign in with Apple is temporarily unavailable. Please try again later. | Inloggen met Apple is tijdelijk niet beschikbaar. Probeer het later opnieuw. |  |
| NL-0082 | error.invalid_apple_token |  | Server error banners mapped from API error codes. | interface text | Sign in with Apple failed. Please try again. | Inloggen met Apple is mislukt. Probeer opnieuw. |  |
| NL-0083 | appleSignIn.title |  | Sign in with Apple button and its error state. | heading text | Sign in with Apple | Log in met Apple |  |
| NL-0084 | appleSignIn.error |  | Sign in with Apple button and its error state. | explanatory body text | Sign in with Apple failed. Please try again. | Inloggen met Apple is mislukt. Probeer opnieuw. |  |
| NL-0085 | timer.start |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Start | Start |  |
| NL-0086 | timer.stop | TIGHT | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Stop | Stop |  |
| NL-0087 | timer.stopHint |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | explanatory body text | Stops the timer and saves the entry | Stopt de timer en bewaart de registratie |  |
| NL-0088 | timer.idlePrompt |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | Enter an activity name to start | Voer een activiteitsnaam in om te starten |  |
| NL-0089 | timer.namePlaceholder |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | input placeholder text | What did you work on? | Waaraan heb je gewerkt? |  |
| NL-0090 | timer.saved |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Saved | Bewaard |  |
| NL-0091 | timer.saving |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | Saving… | Bewaren… |  |
| NL-0092 | timer.running |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | Running | Loopt |  |
| NL-0093 | timer.ready |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | Ready | Klaar |  |
| NL-0094 | timer.chooserRecent | TIGHT | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | Recent | Recent \| TIGHT |  |
| NL-0095 | timer.recentsEmptyHint |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | explanatory body text | Activities you track will appear here. | Activiteiten die je bijhoudt, verschijnen hier. |  |
| NL-0096 | timer.selectActivity |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Select %@ | Selecteer %@ |  |
| NL-0097 | timer.compactStop | TIGHT | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Stop and save timer | Timer stoppen en bewaren |  |
| NL-0098 | timer.compactRunning |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | %@, timer running | %@, timer loopt |  |
| NL-0099 | timer.startedAt |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Started %@ | Gestart %@ |  |
| NL-0100 | timer.startedYesterday |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Started yesterday %@ | Gisteren gestart %@ |  |
| NL-0101 | timer.startEditorTitle |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | heading text | Start time | Starttijd \| TIGHT |  |
| NL-0102 | timer.startToday |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Today | Vandaag |  |
| NL-0103 | timer.startYesterday |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Yesterday | Gisteren |  |
| NL-0104 | timer.startConfirm |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Confirm start time | Starttijd bevestigen |  |
| NL-0105 | timer.startForward15 |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Move start 15 minutes later | Start 15 minuten later zetten |  |
| NL-0106 | timer.startForward30 |  | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Move start 30 minutes later | Start 30 minuten later zetten |  |
| NL-0107 | activity.savedWithDuration | TIGHT | Live Activity copy rendered by the widget extension: stop action and saved confirmation. | button or action label | Saved %@ | Bewaard %@ |  |
| NL-0108 | tab.track | TIGHT | Tab bar and shared chrome labels. | interface text | Track | Track \| TIGHT |  |
| NL-0109 | tab.history | TIGHT | Tab bar and shared chrome labels. | interface text | History | Geschiedenis \| TIGHT; 1.71x-REVIEW |  |
| NL-0110 | tab.insights | TIGHT | Tab bar and shared chrome labels. | interface text | Insights | Inzichten \| TIGHT |  |
| NL-0111 | profile.title |  | Tab bar and shared chrome labels. | heading text | Profile | Profiel |  |
| NL-0112 | profile.account |  | Tab bar and shared chrome labels. | interface text | Account | Account |  |
| NL-0113 | profile.signOut |  | Tab bar and shared chrome labels. | button or action label | Sign Out | Uitloggen |  |
| NL-0114 | profile.syncNow | TIGHT | Tab bar and shared chrome labels. | button or action label | Sync now | Nu synchroniseren |  |
| NL-0115 | profile.syncing |  | Tab bar and shared chrome labels. | interface text | Syncing… | Synchroniseren… |  |
| NL-0116 | profile.syncedSuccessfully |  | Tab bar and shared chrome labels. | interface text | Synced successfully | Gesynchroniseerd |  |
| NL-0117 | profile.lastSynced.ago |  | Tab bar and shared chrome labels. | interface text | %@ ago | %@ geleden \| TIGHT; 1.67x-REVIEW |  |
| NL-0118 | profile.lastSynced.justNow |  | Tab bar and shared chrome labels. | interface text | Less than a minute ago | Minder dan een minuut geleden |  |
| NL-0119 | profile.syncError |  | Tab bar and shared chrome labels. | explanatory body text | Sync failed. Try again. | Synchroniseren mislukt. Probeer opnieuw. |  |
| NL-0120 | profile.categories |  | Tab bar and shared chrome labels. | interface text | Categories | Categorieën |  |
| NL-0121 | profile.onDevice |  | Tab bar and shared chrome labels. | interface text | On This Device | Op dit apparaat |  |
| NL-0122 | profile.onDeviceFooter |  | Tab bar and shared chrome labels. | explanatory body text | Categories and time entries are stored on this device. Sync is optional. | Categorieën en tijdregistraties worden op dit apparaat bewaard. Synchronisatie is optioneel. |  |
| NL-0123 | profile.eraseLocalData | TIGHT | Tab bar and shared chrome labels. | button or action label | Erase local data | Lokale gegevens wissen |  |
| NL-0124 | profile.eraseLocalDataConfirmTitle |  | Tab bar and shared chrome labels. | heading text | Erase local data? | Lokale gegevens wissen? |  |
| NL-0125 | profile.eraseLocalDataConfirmMessage |  | Tab bar and shared chrome labels. | explanatory body text | This permanently deletes all categories, entries, and pending sync data on this device, and signs you out. | Hiermee verwijder je alle categorieën, registraties en openstaande synchronisatiegegevens op dit apparaat definitief, en word je uitgelogd. |  |
| NL-0126 | profile.eraseConfirm | TIGHT | Tab bar and shared chrome labels. | button or action label | Erase | Wis |  |
| NL-0127 | profile.eraseCancel |  | Tab bar and shared chrome labels. | button or action label | Cancel | Annuleer |  |
| NL-0128 | profile.versionDebugSuffix |  | Shared technical term kept identical across locales. | label text | Debug | Debug |  |
| NL-0129 | profile.versionInternalSuffix |  | Shared universal term kept identical across locales. | label text | Internal | Internal |  |
| NL-0130 | history.emptyTitle |  | Empty-state titles and subtitles for main destinations. | heading text | Nothing here yet | Nog niets hier |  |
| NL-0131 | history.emptySubtitle |  | Empty-state titles and subtitles for main destinations. | heading text | Your completed sessions will form a timeline here. | Je voltooide sessies vormen hier een tijdlijn. |  |
| NL-0132 | insights.emptyTitle |  | Empty-state titles and subtitles for main destinations. | heading text | Nothing here yet | Nog niets hier |  |
| NL-0133 | insights.emptySubtitle |  | Empty-state titles and subtitles for main destinations. | heading text | Patterns emerge after you have tracked a little time. | Patronen verschijnen zodra je wat tijd hebt geregistreerd. |  |
| NL-0134 | history.day.today | TIGHT | History day-group headers: relative day names. | interface text | Today | Vandaag \| TIGHT; 1.40x-REVIEW |  |
| NL-0135 | history.day.yesterday | TIGHT | History day-group headers: relative day names. | interface text | Yesterday | Gisteren \| TIGHT |  |
| NL-0136 | history.inProgress |  | In-progress entry indicator shown while a timer runs. | interface text | In progress | Bezig \| TIGHT |  |
| NL-0137 | history.tracked | TIGHT | Suffix appended to per-day totals in History. | interface text | tracked | geregistreerd \| TIGHT; 1.86x-REVIEW |  |
| NL-0138 | history.hasNotes |  | Notes marker shown on entries that carry notes. | interface text | has notes | heeft notities \| TIGHT; 1.56x-REVIEW |  |
| NL-0139 | history.matching | TIGHT | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | matching | overeenkomende |  |
| NL-0140 | history.search.prompt |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Search entries by name and category | Zoek registraties op naam en categorie |  |
| NL-0141 | history.search.noResults |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | No matching entries | Geen overeenkomende registraties |  |
| NL-0142 | history.search.noResults.subtitle |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | heading text | Try different words or dates. | Probeer andere woorden of datums. |  |
| NL-0143 | history.search.clear | TIGHT | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | button or action label | Clear search | Zoekopdracht wissen |  |
| NL-0144 | history.search.hint |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | explanatory body text | Example: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes | Voorbeeld: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes |  |
| NL-0145 | history.search.notesLabel |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | label text | Notes: | Notities: |  |
| NL-0146 | history.search.error.unknown |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Unknown qualifier "%@". Use in:, started:, ended:, duration:, or has:. | Onbekende kwalificatie "%@". Gebruik in:, started:, ended:, duration: of has:. |  |
| NL-0147 | history.search.error.scope |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Unknown field "%@". Use name, categories, or notes. | Onbekend veld "%@". Gebruik name, categories of notes. |  |
| NL-0148 | history.search.error.empty |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Missing value after "%@". | Waarde ontbreekt na "%@". |  |
| NL-0149 | history.search.error.quote |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Unfinished quote. Close every " and use \" or \\ inside phrases. | Niet-afgesloten aanhalingsteken. Sluit elke " af en gebruik \" of \\ in woordgroepen. |  |
| NL-0150 | history.search.error.date |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Check the date after "%@". Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ, or HH:MM. | Controleer de datum na "%@". Gebruik YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ of HH:MM. |  |
| NL-0151 | history.search.error.range |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Check the range "%@". Use A..B, A..*, or *..B with the earlier bound first. | Controleer het bereik "%@". Gebruik A..B, A..* of *..B met eerst de vroegste grens. |  |
| NL-0152 | history.search.error.operator |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Check "%@". Use AND/OR between groups; parentheses and negated qualifiers (except -has:notes and -has:category) are not supported. | Controleer "%@". Gebruik AND/OR tussen groepen; haakjes en ontkende kwalificaties (behalve -has:notes en -has:category) worden niet ondersteund. |  |
| NL-0153 | history.search.error.has |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Check has:"%@". Use has:notes or has:category (negate with -has:). | Controleer has:"%@". Gebruik has:notes of has:category (ontken met -has:). |  |
| NL-0154 | history.search.error.time |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Check the time in "%@". Use HH:MM or HH:MM:SS (00:00–23:59). | Controleer de tijd in "%@". Gebruik HH:MM of HH:MM:SS (00:00–23:59). |  |
| NL-0155 | history.search.error.duration |  | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Check the duration in "%@". Use d/h/m/s units, e.g. 1h, 90m, 2d5h (largest unit first). | Controleer de duur in "%@". Gebruik d/h/m/s-eenheden, bijv. 1h, 90m, 2d5h (grootste eenheid eerst). |  |
| NL-0156 | history.pull.offline |  | History pull-to-refresh states: offline notice and sync error. | interface text | You're offline. Connect and try again. | Je bent offline. Maak verbinding en probeer opnieuw. |  |
| NL-0157 | history.syncError.title |  | History pull-to-refresh states: offline notice and sync error. | heading text | Sync failed | Synchroniseren mislukt |  |
| NL-0158 | common.ok |  | History pull-to-refresh states: offline notice and sync error. | interface text | OK | OK |  |
| NL-0159 | insights.period.today | TIGHT | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Today | Vandaag \| TIGHT; 1.40x-REVIEW |  |
| NL-0160 | insights.period.week | TIGHT | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | This week | Deze week \| TIGHT |  |
| NL-0161 | insights.period.all | TIGHT | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | All time | Alles \| TIGHT |  |
| NL-0162 | insights.lens.category |  | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | By category | Per categorie \| TIGHT |  |
| NL-0163 | insights.lens.activity |  | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | By activity | Per activiteit \| TIGHT |  |
| NL-0164 | insights.noCategory |  | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Without category | Zonder categorie |  |
| NL-0165 | insights.footnote | TIGHT | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | explanatory body text | An entry with several categories counts fully toward each. | Een registratie met meerdere categorieën telt volledig mee voor elk ervan. \| TIGHT |  |
| NL-0166 | insights.empty.today |  | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Nothing tracked today yet. | Vandaag nog niets geregistreerd. |  |
| NL-0167 | insights.empty.week |  | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Nothing tracked this week yet. | Deze week nog niets geregistreerd. |  |
| NL-0168 | logTime.title | TIGHT | Manual log-time sheet: title and cancel action. | heading text | Log Time | Tijd loggen |  |
| NL-0169 | logTime.cancel | TIGHT | Manual log-time sheet: title and cancel action. | button or action label | Cancel | Annuleer |  |
| NL-0170 | logTime.starts |  | Manual log-time sheet: title and cancel action. | button or action label | Starts | Start |  |
| NL-0171 | logTime.ends |  | Manual log-time sheet: title and cancel action. | button or action label | Ends | Einde |  |
| NL-0172 | entry.editTitle | TIGHT | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | heading text | Edit entry | Registratie bewerken |  |
| NL-0173 | entry.dismissLabel |  | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Close | Sluit |  |
| NL-0174 | entry.confirmAddLabel | TIGHT | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Add entry | Registratie toevoegen |  |
| NL-0175 | entry.confirmSaveLabel | TIGHT | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Save entry | Registratie bewaren |  |
| NL-0176 | entry.deleteTitle |  | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | heading text | Delete this entry? | Deze registratie verwijderen? |  |
| NL-0177 | entry.deleteMessage |  | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | explanatory body text | This entry will be deleted. You can shake to undo. | Deze registratie wordt verwijderd. Schud om ongedaan te maken. |  |
| NL-0178 | entry.deleteConfirm | TIGHT | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | button or action label | Delete | Verwijder |  |
| NL-0179 | entry.staleError |  | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | explanatory body text | This entry changed elsewhere. Dismiss and reopen it, then try again. | Deze registratie is elders gewijzigd. Sluit deze en open hem opnieuw, en probeer het dan nog eens. |  |
| NL-0180 | entry.nameLabel |  | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Name | Naam |  |
| NL-0181 | entry.namePlaceholder |  | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | input placeholder text | e.g. Gym | bijv. Sportschool |  |
| NL-0182 | entry.duration |  | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | interface text | Duration: %@ | Duur: %@ |  |
| NL-0183 | entry.invalidInterval |  | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | interface text | End must be after Start | Einde moet na Start liggen |  |
| NL-0184 | entry.categoriesLabel |  | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Categories | Categorieën |  |
| NL-0185 | entry.notesLabel |  | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Notes | Notities |  |
| NL-0186 | entry.notesPlaceholder |  | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | input placeholder text | Optional notes | Optionele notities |  |
| NL-0187 | history.logTime |  | Manual entry confirmation and delete flow from History. | button or action label | Log time | Tijd loggen |  |
| NL-0188 | name.clear |  | Shared name picker: search field, suggestions, and confirm action. | button or action label | Clear name | Naam wissen |  |
| NL-0189 | name.pickerTitle |  | Shared name picker: search field, suggestions, and confirm action. | heading text | Choose name | Kies een naam |  |
| NL-0190 | name.pickerNoMatchHint |  | Shared name picker: search field, suggestions, and confirm action. | explanatory body text | No matches — Done will use “%@” as a new name. | Geen overeenkomsten — Gereed gebruikt “%@” als nieuwe naam. |  |
| NL-0191 | notes.editorSubtitle |  | Shared name picker: search field, suggestions, and confirm action. | heading text | %@ • %d/2000 | %@ • %d/2000 |  |
| NL-0192 | notes.editorCounter |  | Shared name picker: search field, suggestions, and confirm action. | button or action label | %d/2000 | %d/2000 |  |
| NL-0193 | notes.editorPlaceholder |  | Shared name picker: search field, suggestions, and confirm action. | input placeholder text | Dear diary... | Lief dagboek... |  |
| NL-0194 | notes.stopDecisionTitle |  | Post-stop prompt for unconfirmed running notes: review or discard. | heading text | Timer stopped | Timer gestopt |  |
| NL-0195 | notes.stopDecisionMessage |  | Post-stop prompt for unconfirmed running notes: review or discard. | explanatory body text | You have unsaved note changes. Review them before saving? | Je hebt niet-bewaarde notitiewijzigingen. Bekijk ze vóór het bewaren? |  |
| NL-0196 | notes.stopDecisionReview |  | Post-stop prompt for unconfirmed running notes: review or discard. | button or action label | Review Notes | Notities bekijken |  |
| NL-0197 | notes.stopDecisionDiscard |  | Post-stop prompt for unconfirmed running notes: review or discard. | button or action label | Discard Changes | Wijzigingen verwerpen |  |
| NL-0198 | category.seed.work |  | Starter category names seeded into fresh datasets. | interface text | Work | Werk |  |
| NL-0199 | category.seed.hobby |  | Starter category names seeded into fresh datasets. | interface text | Hobby | Hobby |  |
| NL-0200 | category.seed.sport |  | Starter category names seeded into fresh datasets. | interface text | Sport | Sport |  |
| NL-0201 | category.seed.education |  | Starter category names seeded into fresh datasets. | interface text | Education | Opleiding |  |
| NL-0202 | category.seed.relax |  | Starter category names seeded into fresh datasets. | interface text | Relax | Ontspanning |  |
| NL-0203 | category.seed.sleep |  | Starter category names seeded into fresh datasets. | interface text | Sleep | Slaap |  |
| NL-0204 | category.seed.entertainment |  | Starter category names seeded into fresh datasets. | interface text | Entertainment | Amusement |  |
| NL-0205 | category.seed.food |  | Starter category names seeded into fresh datasets. | interface text | Food | Eten |  |
| NL-0206 | undo.selected |  | Selection state labels for accessibility. | button or action label | Selected | Geselecteerd |  |
| NL-0207 | undo.notSelected |  | Selection state labels for accessibility. | button or action label | Not selected | Niet geselecteerd |  |
| NL-0208 | undo.selectedPosition |  | Selection state labels for accessibility. | button or action label | Selected, %d of %d | Geselecteerd, %d van %d |  |
| NL-0209 | manage.categories.title |  | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | heading text | Categories | Categorieën |  |
| NL-0210 | manage.categories.add | TIGHT | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | button or action label | Add category | Categorie toevoegen |  |
| NL-0211 | manage.categories.emptyTitle |  | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | heading text | No categories yet | Nog geen categorieën |  |
| NL-0212 | manage.categories.emptySubtitle |  | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | heading text | Add one to tag your entries. | Voeg er een toe om je registraties te labelen. |  |
| NL-0213 | manage.categories.rowA11y |  | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | interface text | Category | Categorie |  |
| NL-0214 | manage.categories.editHint |  | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | explanatory body text | Double-tap to edit. | Dubbeltik om te bewerken. |  |
| NL-0215 | manage.categories.loading |  | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | interface text | Loading categories… | Categorieën laden… |  |
| NL-0216 | delete.category.title | TIGHT | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | heading text | Delete category? | Categorie verwijderen? |  |
| NL-0217 | delete.category.message |  | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | explanatory body text | %@ will be untagged from all entries. Your entries are kept. You can shake to undo. | %@ wordt bij alle registraties losgekoppeld. Je registraties blijven behouden. Schud om ongedaan te maken. |  |
| NL-0218 | delete.category.confirm | TIGHT | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | button or action label | Delete | Verwijder |  |
| NL-0219 | error.categoryExists |  | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | interface text | A category with this name already exists. | Er bestaat al een categorie met deze naam. |  |
| NL-0220 | error.conflict |  | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | interface text | Edited on another device. Showing the latest version. | Bewerkt op een ander apparaat. De nieuwste versie wordt getoond. |  |
| NL-0221 | error.localPersistence |  | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | interface text | Could not save locally. Please try again. | Kon niet lokaal worden bewaard. Probeer opnieuw. |  |
| NL-0222 | categoryEditor.createTitle | TIGHT | Category editor: titles, field labels, icon picker, save and delete actions. | heading text | New category | Nieuwe categorie |  |
| NL-0223 | categoryEditor.editTitle | TIGHT | Category editor: titles, field labels, icon picker, save and delete actions. | heading text | Edit category | Categorie bewerken |  |
| NL-0224 | categoryEditor.nameLabel |  | Category editor: titles, field labels, icon picker, save and delete actions. | label text | Name | Naam |  |
| NL-0225 | categoryEditor.namePlaceholder |  | Category editor: titles, field labels, icon picker, save and delete actions. | input placeholder text | e.g. Sport | bijv. Sport |  |
| NL-0226 | categoryEditor.iconLabel |  | Category editor: titles, field labels, icon picker, save and delete actions. | label text | Icon | Symbool |  |
| NL-0227 | categoryEditor.iconUnavailable |  | Category editor: titles, field labels, icon picker, save and delete actions. | button or action label | This icon is unavailable on this iOS version and is shown as a tag. | Dit symbool is niet beschikbaar in deze iOS-versie en wordt als label getoond. |  |
| NL-0228 | categoryEditor.save | TIGHT | Category editor: titles, field labels, icon picker, save and delete actions. | button or action label | Save | Bewaar |  |
| NL-0229 | categoryEditor.cancel |  | Category editor: titles, field labels, icon picker, save and delete actions. | button or action label | Cancel | Annuleer |  |
| NL-0230 | categoryEditor.dismissLabel |  | Category editor: titles, field labels, icon picker, save and delete actions. | label text | Close | Sluit |  |
| NL-0231 | categoryEditor.confirmSaveLabel | TIGHT | Category editor: titles, field labels, icon picker, save and delete actions. | label text | Save category | Categorie bewaren |  |
| NL-0232 | categoryEditor.delete | TIGHT | Category editor: titles, field labels, icon picker, save and delete actions. | button or action label | Delete category | Categorie verwijderen |  |
| NL-0233 | category.nameRequired |  | Category editor: titles, field labels, icon picker, save and delete actions. | interface text | Enter a category name. | Voer een categorienaam in. |  |
| NL-0234 | category.nameTooLong |  | Category editor: titles, field labels, icon picker, save and delete actions. | interface text | Name must be at most 60 characters. | Naam mag uit maximaal 60 tekens bestaan. |  |
| NL-0235 | catalogIcon.clock |  | VoiceOver names for the closed catalog icon set. | interface text | Clock | Klok |  |
| NL-0236 | catalogIcon.laptopcomputer |  | VoiceOver names for the closed catalog icon set. | interface text | Laptop | Laptop |  |
| NL-0237 | catalogIcon.briefcase |  | VoiceOver names for the closed catalog icon set. | interface text | Briefcase | Aktetas |  |
| NL-0238 | catalogIcon.book |  | VoiceOver names for the closed catalog icon set. | interface text | Book | Boek |  |
| NL-0239 | catalogIcon.pencil.and.ruler |  | VoiceOver names for the closed catalog icon set. | interface text | Pencil and ruler | Potlood en liniaal |  |
| NL-0240 | catalogIcon.brain.head.profile |  | VoiceOver names for the closed catalog icon set. | interface text | Brain | Brein |  |
| NL-0241 | catalogIcon.figure.walk |  | VoiceOver names for the closed catalog icon set. | interface text | Walking | Wandelen |  |
| NL-0242 | catalogIcon.figure.run |  | VoiceOver names for the closed catalog icon set. | interface text | Running | Hardlopen |  |
| NL-0243 | catalogIcon.figure.strengthtraining |  | VoiceOver names for the closed catalog icon set. | interface text | Strength training | Krachttraining |  |
| NL-0244 | catalogIcon.figure.yoga |  | VoiceOver names for the closed catalog icon set. | interface text | Yoga | Yoga |  |
| NL-0245 | catalogIcon.figure.cycling |  | VoiceOver names for the closed catalog icon set. | interface text | Cycling | Fietsen |  |
| NL-0246 | catalogIcon.figure.swimming |  | VoiceOver names for the closed catalog icon set. | interface text | Swimming | Zwemmen |  |
| NL-0247 | catalogIcon.figure.soccer |  | VoiceOver names for the closed catalog icon set. | interface text | Soccer | Voetbal |  |
| NL-0248 | catalogIcon.figure.basketball |  | VoiceOver names for the closed catalog icon set. | interface text | Basketball | Basketbal |  |
| NL-0249 | catalogIcon.figure.tennis |  | VoiceOver names for the closed catalog icon set. | interface text | Tennis | Tennis |  |
| NL-0250 | catalogIcon.figure.gymnastics |  | VoiceOver names for the closed catalog icon set. | interface text | Gymnastics | Gymnastiek |  |
| NL-0251 | catalogIcon.figure.mindandbody |  | VoiceOver names for the closed catalog icon set. | interface text | Mind and body | Lichaam en geest |  |
| NL-0252 | catalogIcon.figure.core.training |  | VoiceOver names for the closed catalog icon set. | interface text | Core training | Coretraining |  |
| NL-0253 | catalogIcon.dumbbell |  | VoiceOver names for the closed catalog icon set. | interface text | Dumbbell | Halter |  |
| NL-0254 | catalogIcon.bicycle |  | VoiceOver names for the closed catalog icon set. | interface text | Bicycle | Fiets |  |
| NL-0255 | catalogIcon.books |  | VoiceOver names for the closed catalog icon set. | interface text | Books | Boeken |  |
| NL-0256 | catalogIcon.graduationcap |  | VoiceOver names for the closed catalog icon set. | interface text | Graduation cap | Afstudeerhoed |  |
| NL-0257 | catalogIcon.desktopcomputer |  | VoiceOver names for the closed catalog icon set. | interface text | Desktop computer | Desktopcomputer |  |
| NL-0258 | catalogIcon.keyboard |  | VoiceOver names for the closed catalog icon set. | interface text | Keyboard | Toetsenbord |  |
| NL-0259 | catalogIcon.gamecontroller |  | VoiceOver names for the closed catalog icon set. | interface text | Game controller | Gamecontroller |  |
| NL-0260 | catalogIcon.fork.knife |  | VoiceOver names for the closed catalog icon set. | interface text | Fork and knife | Vork en mes |  |
| NL-0261 | catalogIcon.cup.and.saucer |  | VoiceOver names for the closed catalog icon set. | interface text | Cup and saucer | Kop en schotel |  |
| NL-0262 | catalogIcon.carrot |  | VoiceOver names for the closed catalog icon set. | interface text | Carrot | Wortel |  |
| NL-0263 | catalogIcon.bed.double |  | VoiceOver names for the closed catalog icon set. | interface text | Bed | Bed |  |
| NL-0264 | catalogIcon.moon.stars |  | VoiceOver names for the closed catalog icon set. | interface text | Moon and stars | Maan en sterren |  |
| NL-0265 | catalogIcon.moon.zzz |  | VoiceOver names for the closed catalog icon set. | interface text | Sleeping moon | Slapende maan |  |
| NL-0266 | catalogIcon.film |  | VoiceOver names for the closed catalog icon set. | interface text | Film | Film |  |
| NL-0267 | catalogIcon.music.note |  | VoiceOver names for the closed catalog icon set. | interface text | Music note | Muzieknoot |  |
| NL-0268 | catalogIcon.guitar |  | VoiceOver names for the closed catalog icon set. | interface text | Guitar | Gitaar |  |
| NL-0269 | catalogIcon.camera |  | VoiceOver names for the closed catalog icon set. | interface text | Camera | Camera |  |
| NL-0270 | catalogIcon.tv |  | VoiceOver names for the closed catalog icon set. | interface text | Television | Televisie |  |
| NL-0271 | catalogIcon.musicalnotes |  | VoiceOver names for the closed catalog icon set. | interface text | Music notes | Muzieknoten |  |
| NL-0272 | catalogIcon.paintbrush |  | VoiceOver names for the closed catalog icon set. | interface text | Paintbrush | Kwast |  |
| NL-0273 | catalogIcon.house |  | VoiceOver names for the closed catalog icon set. | interface text | House | Huis |  |
| NL-0274 | catalogIcon.car.fill |  | VoiceOver names for the closed catalog icon set. | interface text | Car | Auto |  |
| NL-0275 | catalogIcon.airplane |  | VoiceOver names for the closed catalog icon set. | interface text | Airplane | Vliegtuig |  |
| NL-0276 | catalogIcon.cart |  | VoiceOver names for the closed catalog icon set. | interface text | Shopping cart | Winkelwagen |  |
| NL-0277 | catalogIcon.phone |  | VoiceOver names for the closed catalog icon set. | interface text | Phone | Telefoon |  |
| NL-0278 | catalogIcon.hammer |  | VoiceOver names for the closed catalog icon set. | interface text | Hammer | Hamer |  |
| NL-0279 | catalogIcon.heart |  | VoiceOver names for the closed catalog icon set. | interface text | Heart | Hart |  |
| NL-0280 | catalogIcon.leaf |  | VoiceOver names for the closed catalog icon set. | interface text | Leaf | Blad |  |
| NL-0281 | catalogIcon.sparkles |  | VoiceOver names for the closed catalog icon set. | interface text | Sparkles | Sterretjes |  |
| NL-0282 | catalogIcon.pawprint |  | VoiceOver names for the closed catalog icon set. | interface text | Paw print | Pootafdruk |  |
| NL-0283 | catalogIcon.dog |  | VoiceOver names for the closed catalog icon set. | interface text | Dog | Hond |  |
| NL-0284 | catalogIcon.cat |  | VoiceOver names for the closed catalog icon set. | interface text | Cat | Kat |  |
| NL-0285 | catalogIcon.fish |  | VoiceOver names for the closed catalog icon set. | interface text | Fish | Vis |  |
| NL-0286 | catalogIcon.bird |  | VoiceOver names for the closed catalog icon set. | interface text | Bird | Vogel |  |
| NL-0287 | catalogIcon.washer |  | VoiceOver names for the closed catalog icon set. | interface text | Washer | Wasmachine |  |
| NL-0288 | catalogIcon.dryer |  | VoiceOver names for the closed catalog icon set. | interface text | Dryer | Droger |  |
| NL-0289 | catalogIcon.dishwasher |  | VoiceOver names for the closed catalog icon set. | interface text | Dishwasher | Vaatwasser |  |
| NL-0290 | catalogIcon.refrigerator |  | VoiceOver names for the closed catalog icon set. | interface text | Refrigerator | Koelkast |  |
| NL-0291 | catalogIcon.sofa |  | VoiceOver names for the closed catalog icon set. | interface text | Sofa | Bank |  |
| NL-0292 | catalogIcon.shower |  | VoiceOver names for the closed catalog icon set. | interface text | Shower | Douche |  |
| NL-0293 | catalogIcon.lamp.table |  | VoiceOver names for the closed catalog icon set. | interface text | Table lamp | Tafellamp |  |
| NL-0294 | catalogIcon.person.2 |  | VoiceOver names for the closed catalog icon set. | interface text | People | Mensen |  |
| NL-0295 | catalogIcon.figure.and.child.holdinghands |  | VoiceOver names for the closed catalog icon set. | interface text | Family | Gezin |  |
| NL-0296 | catalogIcon.stroller |  | VoiceOver names for the closed catalog icon set. | interface text | Stroller | Kinderwagen |  |
| NL-0297 | catalogIcon.teddybear |  | VoiceOver names for the closed catalog icon set. | interface text | Teddy bear | Teddybeer |  |
| NL-0298 | catalogIcon.stethoscope |  | VoiceOver names for the closed catalog icon set. | interface text | Stethoscope | Stethoscoop |  |
| NL-0299 | catalogIcon.pill |  | VoiceOver names for the closed catalog icon set. | interface text | Pill | Pil |  |
| NL-0300 | catalogIcon.tag |  | VoiceOver names for the closed catalog icon set. | interface text | Tag | Label |  |
| NL-0301 | planner.title | TIGHT | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | heading text | My Day | Mijn dag |  |
| NL-0302 | planner.progressLabel |  | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | label text | Done %1$d of %2$d | Klaar %1$d van %2$d \| TIGHT |  |
| NL-0303 | planner.emptyHint |  | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | explanatory body text | No tasks yet. Add one below. | Nog geen taken. Voeg er hieronder een toe. |  |
| NL-0304 | planner.inProgress |  | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | interface text | In progress | Bezig |  |
| NL-0305 | planner.composerPlaceholder |  | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | input placeholder text | Add a task | Taak toevoegen \| TIGHT; 1.40x-REVIEW |  |
| NL-0306 | planner.createTitle | TIGHT | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | heading text | New task | Nieuwe taak |  |
| NL-0307 | planner.add | TIGHT | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Add | Voeg toe |  |
| NL-0308 | planner.editorTitle | TIGHT | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | heading text | Edit task | Taak bewerken |  |
| NL-0309 | planner.save | TIGHT | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Save | Bewaar |  |
| NL-0310 | planner.markDone | TIGHT | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Mark done | Markeer als klaar |  |
| NL-0311 | planner.reopen | TIGHT | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Reopen | Heropen |  |
| NL-0312 | planner.noMatch |  | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | interface text | No matches | Geen overeenkomsten |  |
| NL-0313 | planner.reorder | TIGHT | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Reorder | Herschikken |  |
| NL-0314 | planner.blockedStart |  | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Stop the timer first. | Stop eerst de timer. |  |
| NL-0315 | planner.nameTooLong |  | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | interface text | Name is too long (max %lld characters). | Naam is te lang (max. %lld tekens). |  |
| NL-0316 | planner.deleteRunning |  | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | You can't delete the running task | De lopende taak kun je niet verwijderen |  |
| NL-0317 | history.search.summary[one] |  | Plural branches of the search result summary (one/other). | interface text | %d matching entry | %d overeenkomende registratie |  |
| NL-0318 | history.search.summary[other] |  | Plural branches of the search result summary (one/other). | interface text | %d matching entries | %d overeenkomende registraties |  |
