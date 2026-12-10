# Blind back-translation packet — Netherlands Dutch (family B input)

You are translating candidate strings for a personal time-tracking app into English.
For EACH row: write the most natural English rendering of the CANDIDATE column only.
Rules: use ONLY the candidate and its context; do NOT guess any original wording.
Output a plain table with exactly two columns: ID | back-translation. No commentary, no extra rows.
Placeholders such as %@, %d, %1$d, %lld and technical tokens (in:, started:, AND/OR, HH:MM, URLs) must be preserved verbatim in place.

| ID | Area context | Element | Candidate (Dutch) |
| --- | --- | --- | --- |
| NL-0001 | Application identity: the product name as shown by the operating system. | interface text | Lifio |
| NL-0002 | First-run greeting screen: product tagline and the entry points for email sign-in and guest use. | interface text | Persoonlijke tijdregistratie. |
| NL-0003 | First-run greeting screen: product tagline and the entry points for email sign-in and guest use. | button or action label | Ga verder met e-mail |
| NL-0004 | Access gate heading shown when authentication is required before tracking. | heading text | Log in om tijd te registreren |
| NL-0005 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | Ga verder zonder account |
| NL-0006 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | explanatory body text | Een account heb je alleen nodig om tussen apparaten te synchroniseren. |
| NL-0007 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | Synchronisatie inschakelen |
| NL-0008 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | explanatory body text | Je geschiedenis blijft op dit apparaat staan totdat je synchronisatie inschakelt. |
| NL-0009 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | Lokale gegevens verwijderen |
| NL-0010 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | heading text | Lokale gegevens verwijderen? |
| NL-0011 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | explanatory body text | Hiermee verwijder je alle tijdregistraties, taken, categorieën, concepten en openstaande lokale gegevens op dit apparaat definitief. Er is geen account betrokken, dus er valt daarna niets te synchroniseren of te herstellen. |
| NL-0012 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | heading text | Synchronisatie inschakelen |
| NL-0013 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | explanatory body text | Je geschiedenis, categorieën en taken op dit apparaat worden automatisch aan je account toegevoegd. Bestaande accountgegevens blijven behouden. |
| NL-0014 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | Je account voorbereiden… |
| NL-0015 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | Annuleer |
| NL-0016 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | Probeer opnieuw |
| NL-0017 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | Je account kon niet worden voorbereid. Controleer je verbinding en probeer opnieuw. |
| NL-0018 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | De synchronisatie-instelling is al bezig. |
| NL-0019 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | Er is geen geschiedenis op dit apparaat om te importeren. |
| NL-0020 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | De synchronisatie-instelling is geannuleerd. |
| NL-0021 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | interface text | De synchronisatie-instelling is niet beschikbaar. Probeer opnieuw. |
| NL-0022 | First-run and settings strings for using the app without an account, plus the optional data-sync enrollment flow. | button or action label | %@ hervatten |
| NL-0023 | Email entry screen: title, field label, explanatory subtitle, and the continue action. | heading text | Ga verder met e-mail |
| NL-0024 | Email entry screen: title, field label, explanatory subtitle, and the continue action. | interface text | E-mail |
| NL-0025 | Email entry screen: title, field label, explanatory subtitle, and the continue action. | heading text | Vul je e-mailadres in en we sturen je een eenmalige code. |
| NL-0026 | Email entry screen: title, field label, explanatory subtitle, and the continue action. | button or action label | Ga verder |
| NL-0027 | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | heading text | Voer code in |
| NL-0028 | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | interface text | Voer de 6-cijferige code in die naar %@ is gestuurd |
| NL-0029 | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | button or action label | Code opnieuw sturen |
| NL-0030 | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | button or action label | Code opnieuw sturen over %ds |
| NL-0031 | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | label text | Eenmalige code, %d cijfers |
| NL-0032 | One-time-code screen: title, instructions, resend action with countdown, and VoiceOver labels. | explanatory body text | Dubbeltik om te bewerken |
| NL-0033 | Sign-out confirmation sheet: cancel action. | button or action label | Annuleer |
| NL-0034 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Account |
| NL-0035 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | Account |
| NL-0036 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Bij uitloggen blijven de gegevens op dit apparaat bewaard. Opnieuw inloggen herstelt ze. |
| NL-0037 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | Dit apparaat |
| NL-0038 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Verwijdert alleen de gegevens van dit account van dit apparaat en logt je uit. Gesynchroniseerde gegevens blijven op de relay staan. |
| NL-0039 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | button or action label | Lokale gegevens verwijderen |
| NL-0040 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Uitloggen? |
| NL-0041 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Je wordt op dit apparaat uitgelogd. Je gegevens blijven op dit apparaat en op de relay staan. |
| NL-0042 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | Definitief verwijderen |
| NL-0043 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Verwijdert je Lifio-account en gesynchroniseerde gegevens definitief, plus de gegevens van dit account op dit apparaat. Je andere apparaten worden uitgelogd. |
| NL-0044 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Account en lokale gegevens verwijderen? |
| NL-0045 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Hiermee verwijder je je Lifio-account en alle gesynchroniseerde registraties, categorieën en notities definitief, en worden de gegevens van dit account van dit apparaat verwijderd. Je andere apparaten worden uitgelogd. |
| NL-0046 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | button or action label | Account en lokale gegevens verwijderen |
| NL-0047 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | Account verwijderen… |
| NL-0048 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Je account kon niet worden verwijderd. Probeer opnieuw. |
| NL-0049 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Account kon niet worden verwijderd |
| NL-0050 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | button or action label | Je bent offline. Maak verbinding en probeer opnieuw. |
| NL-0051 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Je bent offline |
| NL-0052 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | Je account bestaat nog. Er zijn geen gegevens verwijderd. |
| NL-0053 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Account bestaat nog |
| NL-0054 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | interface text | Account verwijderd. Het ontkoppelen van de Apple-autorisatie loopt nog en wordt automatisch voltooid. |
| NL-0055 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | heading text | Accountopruiming voltooien |
| NL-0056 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | explanatory body text | Je account is verwijderd, maar sommige lokale gegevens konden niet worden verwijderd. Probeer de opruiming nu opnieuw. |
| NL-0057 | Account screen: identity section, device section, sign-out and permanent-deletion flows with confirmations and progress. | button or action label | Nu opruimen |
| NL-0058 | Inline validation fragments shown beneath editor fields. | interface text | en |
| NL-0059 | Inline validation fragments shown beneath editor fields. | interface text | E-mailadres is verplicht. |
| NL-0060 | Inline validation fragments shown beneath editor fields. | label text | E-mailadres moet |
| NL-0061 | Inline validation fragments shown beneath editor fields. | interface text | een geldig e-mailadres zijn |
| NL-0062 | Inline validation fragments shown beneath editor fields. | interface text | uit maximaal 254 tekens bestaan |
| NL-0063 | Inline validation fragments shown beneath editor fields. | interface text | Voer de code in. |
| NL-0064 | Inline validation fragments shown beneath editor fields. | label text | Code moet |
| NL-0065 | Inline validation fragments shown beneath editor fields. | interface text | een 6-cijferige code zijn |
| NL-0066 | Server error banners mapped from API error codes. | interface text | Controleer je invoer. |
| NL-0067 | Server error banners mapped from API error codes. | explanatory body text | Er is een serverfout opgetreden. Probeer opnieuw. |
| NL-0068 | Server error banners mapped from API error codes. | interface text | Te veel pogingen. Probeer het later opnieuw. |
| NL-0069 | Server error banners mapped from API error codes. | interface text | Onjuiste code. Probeer opnieuw. |
| NL-0070 | Server error banners mapped from API error codes. | interface text | Deze code is verlopen. Vraag een nieuwe aan. |
| NL-0071 | Server error banners mapped from API error codes. | interface text | Te veel pogingen. Vraag een nieuwe code aan. |
| NL-0072 | Server error banners mapped from API error codes. | interface text | Sessie verlopen. Log opnieuw in. |
| NL-0073 | Server error banners mapped from API error codes. | interface text | Sessie is om veiligheidsredenen ongeldig gemaakt. Log opnieuw in. |
| NL-0074 | Server error banners mapped from API error codes. | interface text | Je bent offline. |
| NL-0075 | Server error banners mapped from API error codes. | interface text | Er is iets misgegaan. Probeer opnieuw. |
| NL-0076 | Server error banners mapped from API error codes. | interface text | Sessie verlopen. Log opnieuw in. |
| NL-0077 | Server error banners mapped from API error codes. | interface text | Apparaatgegevens ontbreken. Werk de app bij en probeer opnieuw. |
| NL-0078 | Server error banners mapped from API error codes. | interface text | Sessie verlopen. Log opnieuw in. |
| NL-0079 | Server error banners mapped from API error codes. | interface text | Sessie is al bijgewerkt. Probeer opnieuw. |
| NL-0080 | Server error banners mapped from API error codes. | interface text | Inlogconflict. Probeer opnieuw. |
| NL-0081 | Server error banners mapped from API error codes. | interface text | Inloggen met Apple is tijdelijk niet beschikbaar. Probeer het later opnieuw. |
| NL-0082 | Server error banners mapped from API error codes. | interface text | Inloggen met Apple is mislukt. Probeer opnieuw. |
| NL-0083 | Sign in with Apple button and its error state. | heading text | Log in met Apple |
| NL-0084 | Sign in with Apple button and its error state. | explanatory body text | Inloggen met Apple is mislukt. Probeer opnieuw. |
| NL-0085 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Start |
| NL-0086 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Stop |
| NL-0087 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | explanatory body text | Stopt de timer en bewaart de registratie |
| NL-0088 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | Voer een activiteitsnaam in om te starten |
| NL-0089 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | input placeholder text | Waaraan heb je gewerkt? |
| NL-0090 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Bewaard |
| NL-0091 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | Bewaren… |
| NL-0092 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | Loopt |
| NL-0093 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | Klaar |
| NL-0094 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | Recent \| TIGHT |
| NL-0095 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | explanatory body text | Activiteiten die je bijhoudt, verschijnen hier. |
| NL-0096 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Selecteer %@ |
| NL-0097 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Timer stoppen en bewaren |
| NL-0098 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | interface text | %@, timer loopt |
| NL-0099 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Gestart %@ |
| NL-0100 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Gisteren gestart %@ |
| NL-0101 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | heading text | Starttijd \| TIGHT |
| NL-0102 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Vandaag |
| NL-0103 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Gisteren |
| NL-0104 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Starttijd bevestigen |
| NL-0105 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Start 15 minuten later zetten |
| NL-0106 | Track screen timer: idle prompt, name field, start/stop controls, save states, and running-task controls. | button or action label | Start 30 minuten later zetten |
| NL-0107 | Live Activity copy rendered by the widget extension: stop action and saved confirmation. | button or action label | Bewaard %@ |
| NL-0108 | Tab bar and shared chrome labels. | interface text | Track \| TIGHT |
| NL-0109 | Tab bar and shared chrome labels. | interface text | Geschiedenis \| TIGHT; 1.71x-REVIEW |
| NL-0110 | Tab bar and shared chrome labels. | interface text | Inzichten \| TIGHT |
| NL-0111 | Tab bar and shared chrome labels. | heading text | Profiel |
| NL-0112 | Tab bar and shared chrome labels. | interface text | Account |
| NL-0113 | Tab bar and shared chrome labels. | button or action label | Uitloggen |
| NL-0114 | Tab bar and shared chrome labels. | button or action label | Nu synchroniseren |
| NL-0115 | Tab bar and shared chrome labels. | interface text | Synchroniseren… |
| NL-0116 | Tab bar and shared chrome labels. | interface text | Gesynchroniseerd |
| NL-0117 | Tab bar and shared chrome labels. | interface text | %@ geleden \| TIGHT; 1.67x-REVIEW |
| NL-0118 | Tab bar and shared chrome labels. | interface text | Minder dan een minuut geleden |
| NL-0119 | Tab bar and shared chrome labels. | explanatory body text | Synchroniseren mislukt. Probeer opnieuw. |
| NL-0120 | Tab bar and shared chrome labels. | interface text | Categorieën |
| NL-0121 | Tab bar and shared chrome labels. | interface text | Op dit apparaat |
| NL-0122 | Tab bar and shared chrome labels. | explanatory body text | Categorieën en tijdregistraties worden op dit apparaat bewaard. Synchronisatie is optioneel. |
| NL-0123 | Tab bar and shared chrome labels. | button or action label | Lokale gegevens wissen |
| NL-0124 | Tab bar and shared chrome labels. | heading text | Lokale gegevens wissen? |
| NL-0125 | Tab bar and shared chrome labels. | explanatory body text | Hiermee verwijder je alle categorieën, registraties en openstaande synchronisatiegegevens op dit apparaat definitief, en word je uitgelogd. |
| NL-0126 | Tab bar and shared chrome labels. | button or action label | Wis |
| NL-0127 | Tab bar and shared chrome labels. | button or action label | Annuleer |
| NL-0128 | Shared technical term kept identical across locales. | label text | Debug |
| NL-0129 | Shared universal term kept identical across locales. | label text | Internal |
| NL-0130 | Empty-state titles and subtitles for main destinations. | heading text | Nog niets hier |
| NL-0131 | Empty-state titles and subtitles for main destinations. | heading text | Je voltooide sessies vormen hier een tijdlijn. |
| NL-0132 | Empty-state titles and subtitles for main destinations. | heading text | Nog niets hier |
| NL-0133 | Empty-state titles and subtitles for main destinations. | heading text | Patronen verschijnen zodra je wat tijd hebt geregistreerd. |
| NL-0134 | History day-group headers: relative day names. | interface text | Vandaag \| TIGHT; 1.40x-REVIEW |
| NL-0135 | History day-group headers: relative day names. | interface text | Gisteren \| TIGHT |
| NL-0136 | In-progress entry indicator shown while a timer runs. | interface text | Bezig \| TIGHT |
| NL-0137 | Suffix appended to per-day totals in History. | interface text | geregistreerd \| TIGHT; 1.86x-REVIEW |
| NL-0138 | Notes marker shown on entries that carry notes. | interface text | heeft notities \| TIGHT; 1.56x-REVIEW |
| NL-0139 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | overeenkomende |
| NL-0140 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Zoek registraties op naam en categorie |
| NL-0141 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Geen overeenkomende registraties |
| NL-0142 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | heading text | Probeer andere woorden of datums. |
| NL-0143 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | button or action label | Zoekopdracht wissen |
| NL-0144 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | explanatory body text | Voorbeeld: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes |
| NL-0145 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | label text | Notities: |
| NL-0146 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Onbekende kwalificatie "%@". Gebruik in:, started:, ended:, duration: of has:. |
| NL-0147 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Onbekend veld "%@". Gebruik name, categories of notes. |
| NL-0148 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Waarde ontbreekt na "%@". |
| NL-0149 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Niet-afgesloten aanhalingsteken. Sluit elke " af en gebruik \" of \\ in woordgroepen. |
| NL-0150 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Controleer de datum na "%@". Gebruik YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ of HH:MM. |
| NL-0151 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Controleer het bereik "%@". Gebruik A..B, A..* of *..B met eerst de vroegste grens. |
| NL-0152 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Controleer "%@". Gebruik AND/OR tussen groepen; haakjes en ontkende kwalificaties (behalve -has:notes en -has:category) worden niet ondersteund. |
| NL-0153 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Controleer has:"%@". Gebruik has:notes of has:category (ontken met -has:). |
| NL-0154 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Controleer de tijd in "%@". Gebruik HH:MM of HH:MM:SS (00:00–23:59). |
| NL-0155 | History search: hint example, diagnostics, result labels, notes markers, and the pluralized result summary. | interface text | Controleer de duur in "%@". Gebruik d/h/m/s-eenheden, bijv. 1h, 90m, 2d5h (grootste eenheid eerst). |
| NL-0156 | History pull-to-refresh states: offline notice and sync error. | interface text | Je bent offline. Maak verbinding en probeer opnieuw. |
| NL-0157 | History pull-to-refresh states: offline notice and sync error. | heading text | Synchroniseren mislukt |
| NL-0158 | History pull-to-refresh states: offline notice and sync error. | interface text | OK |
| NL-0159 | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Vandaag \| TIGHT; 1.40x-REVIEW |
| NL-0160 | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Deze week \| TIGHT |
| NL-0161 | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Alles \| TIGHT |
| NL-0162 | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Per categorie \| TIGHT |
| NL-0163 | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Per activiteit \| TIGHT |
| NL-0164 | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Zonder categorie |
| NL-0165 | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | explanatory body text | Een registratie met meerdere categorieën telt volledig mee voor elk ervan. \| TIGHT |
| NL-0166 | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Vandaag nog niets geregistreerd. |
| NL-0167 | Insights screen: period switch, lens toggle, rows, and the counting-rule footnote. | interface text | Deze week nog niets geregistreerd. |
| NL-0168 | Manual log-time sheet: title and cancel action. | heading text | Tijd loggen |
| NL-0169 | Manual log-time sheet: title and cancel action. | button or action label | Annuleer |
| NL-0170 | Manual log-time sheet: title and cancel action. | button or action label | Start |
| NL-0171 | Manual log-time sheet: title and cancel action. | button or action label | Einde |
| NL-0172 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | heading text | Registratie bewerken |
| NL-0173 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Sluit |
| NL-0174 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Registratie toevoegen |
| NL-0175 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Registratie bewaren |
| NL-0176 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | heading text | Deze registratie verwijderen? |
| NL-0177 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | explanatory body text | Deze registratie wordt verwijderd. Schud om ongedaan te maken. |
| NL-0178 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | button or action label | Verwijder |
| NL-0179 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | explanatory body text | Deze registratie is elders gewijzigd. Sluit deze en open hem opnieuw, en probeer het dan nog eens. |
| NL-0180 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Naam |
| NL-0181 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | input placeholder text | bijv. Sportschool |
| NL-0182 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | interface text | Duur: %@ |
| NL-0183 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | interface text | Einde moet na Start liggen |
| NL-0184 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Categorieën |
| NL-0185 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | label text | Notities |
| NL-0186 | Unified entry editor: titles, field labels, save confirmations, validation, and error states. | input placeholder text | Optionele notities |
| NL-0187 | Manual entry confirmation and delete flow from History. | button or action label | Tijd loggen |
| NL-0188 | Shared name picker: search field, suggestions, and confirm action. | button or action label | Naam wissen |
| NL-0189 | Shared name picker: search field, suggestions, and confirm action. | heading text | Kies een naam |
| NL-0190 | Shared name picker: search field, suggestions, and confirm action. | explanatory body text | Geen overeenkomsten — Gereed gebruikt “%@” als nieuwe naam. |
| NL-0191 | Shared name picker: search field, suggestions, and confirm action. | heading text | %@ • %d/2000 |
| NL-0192 | Shared name picker: search field, suggestions, and confirm action. | button or action label | %d/2000 |
| NL-0193 | Shared name picker: search field, suggestions, and confirm action. | input placeholder text | Lief dagboek... |
| NL-0194 | Post-stop prompt for unconfirmed running notes: review or discard. | heading text | Timer gestopt |
| NL-0195 | Post-stop prompt for unconfirmed running notes: review or discard. | explanatory body text | Je hebt niet-bewaarde notitiewijzigingen. Bekijk ze vóór het bewaren? |
| NL-0196 | Post-stop prompt for unconfirmed running notes: review or discard. | button or action label | Notities bekijken |
| NL-0197 | Post-stop prompt for unconfirmed running notes: review or discard. | button or action label | Wijzigingen verwerpen |
| NL-0198 | Starter category names seeded into fresh datasets. | interface text | Werk |
| NL-0199 | Starter category names seeded into fresh datasets. | interface text | Hobby |
| NL-0200 | Starter category names seeded into fresh datasets. | interface text | Sport |
| NL-0201 | Starter category names seeded into fresh datasets. | interface text | Opleiding |
| NL-0202 | Starter category names seeded into fresh datasets. | interface text | Ontspanning |
| NL-0203 | Starter category names seeded into fresh datasets. | interface text | Slaap |
| NL-0204 | Starter category names seeded into fresh datasets. | interface text | Amusement |
| NL-0205 | Starter category names seeded into fresh datasets. | interface text | Eten |
| NL-0206 | Selection state labels for accessibility. | button or action label | Geselecteerd |
| NL-0207 | Selection state labels for accessibility. | button or action label | Niet geselecteerd |
| NL-0208 | Selection state labels for accessibility. | button or action label | Geselecteerd, %d van %d |
| NL-0209 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | heading text | Categorieën |
| NL-0210 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | button or action label | Categorie toevoegen |
| NL-0211 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | heading text | Nog geen categorieën |
| NL-0212 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | heading text | Voeg er een toe om je registraties te labelen. |
| NL-0213 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | interface text | Categorie |
| NL-0214 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | explanatory body text | Dubbeltik om te bewerken. |
| NL-0215 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | interface text | Categorieën laden… |
| NL-0216 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | heading text | Categorie verwijderen? |
| NL-0217 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | explanatory body text | %@ wordt bij alle registraties losgekoppeld. Je registraties blijven behouden. Schud om ongedaan te maken. |
| NL-0218 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | button or action label | Verwijder |
| NL-0219 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | interface text | Er bestaat al een categorie met deze naam. |
| NL-0220 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | interface text | Bewerkt op een ander apparaat. De nieuwste versie wordt getoond. |
| NL-0221 | Category management screen: titles, empty state, add/edit hints, and delete confirmations. | interface text | Kon niet lokaal worden bewaard. Probeer opnieuw. |
| NL-0222 | Category editor: titles, field labels, icon picker, save and delete actions. | heading text | Nieuwe categorie |
| NL-0223 | Category editor: titles, field labels, icon picker, save and delete actions. | heading text | Categorie bewerken |
| NL-0224 | Category editor: titles, field labels, icon picker, save and delete actions. | label text | Naam |
| NL-0225 | Category editor: titles, field labels, icon picker, save and delete actions. | input placeholder text | bijv. Sport |
| NL-0226 | Category editor: titles, field labels, icon picker, save and delete actions. | label text | Symbool |
| NL-0227 | Category editor: titles, field labels, icon picker, save and delete actions. | button or action label | Dit symbool is niet beschikbaar in deze iOS-versie en wordt als label getoond. |
| NL-0228 | Category editor: titles, field labels, icon picker, save and delete actions. | button or action label | Bewaar |
| NL-0229 | Category editor: titles, field labels, icon picker, save and delete actions. | button or action label | Annuleer |
| NL-0230 | Category editor: titles, field labels, icon picker, save and delete actions. | label text | Sluit |
| NL-0231 | Category editor: titles, field labels, icon picker, save and delete actions. | label text | Categorie bewaren |
| NL-0232 | Category editor: titles, field labels, icon picker, save and delete actions. | button or action label | Categorie verwijderen |
| NL-0233 | Category editor: titles, field labels, icon picker, save and delete actions. | interface text | Voer een categorienaam in. |
| NL-0234 | Category editor: titles, field labels, icon picker, save and delete actions. | interface text | Naam mag uit maximaal 60 tekens bestaan. |
| NL-0235 | VoiceOver names for the closed catalog icon set. | interface text | Klok |
| NL-0236 | VoiceOver names for the closed catalog icon set. | interface text | Laptop |
| NL-0237 | VoiceOver names for the closed catalog icon set. | interface text | Aktetas |
| NL-0238 | VoiceOver names for the closed catalog icon set. | interface text | Boek |
| NL-0239 | VoiceOver names for the closed catalog icon set. | interface text | Potlood en liniaal |
| NL-0240 | VoiceOver names for the closed catalog icon set. | interface text | Brein |
| NL-0241 | VoiceOver names for the closed catalog icon set. | interface text | Wandelen |
| NL-0242 | VoiceOver names for the closed catalog icon set. | interface text | Hardlopen |
| NL-0243 | VoiceOver names for the closed catalog icon set. | interface text | Krachttraining |
| NL-0244 | VoiceOver names for the closed catalog icon set. | interface text | Yoga |
| NL-0245 | VoiceOver names for the closed catalog icon set. | interface text | Fietsen |
| NL-0246 | VoiceOver names for the closed catalog icon set. | interface text | Zwemmen |
| NL-0247 | VoiceOver names for the closed catalog icon set. | interface text | Voetbal |
| NL-0248 | VoiceOver names for the closed catalog icon set. | interface text | Basketbal |
| NL-0249 | VoiceOver names for the closed catalog icon set. | interface text | Tennis |
| NL-0250 | VoiceOver names for the closed catalog icon set. | interface text | Gymnastiek |
| NL-0251 | VoiceOver names for the closed catalog icon set. | interface text | Lichaam en geest |
| NL-0252 | VoiceOver names for the closed catalog icon set. | interface text | Coretraining |
| NL-0253 | VoiceOver names for the closed catalog icon set. | interface text | Halter |
| NL-0254 | VoiceOver names for the closed catalog icon set. | interface text | Fiets |
| NL-0255 | VoiceOver names for the closed catalog icon set. | interface text | Boeken |
| NL-0256 | VoiceOver names for the closed catalog icon set. | interface text | Afstudeerhoed |
| NL-0257 | VoiceOver names for the closed catalog icon set. | interface text | Desktopcomputer |
| NL-0258 | VoiceOver names for the closed catalog icon set. | interface text | Toetsenbord |
| NL-0259 | VoiceOver names for the closed catalog icon set. | interface text | Gamecontroller |
| NL-0260 | VoiceOver names for the closed catalog icon set. | interface text | Vork en mes |
| NL-0261 | VoiceOver names for the closed catalog icon set. | interface text | Kop en schotel |
| NL-0262 | VoiceOver names for the closed catalog icon set. | interface text | Wortel |
| NL-0263 | VoiceOver names for the closed catalog icon set. | interface text | Bed |
| NL-0264 | VoiceOver names for the closed catalog icon set. | interface text | Maan en sterren |
| NL-0265 | VoiceOver names for the closed catalog icon set. | interface text | Slapende maan |
| NL-0266 | VoiceOver names for the closed catalog icon set. | interface text | Film |
| NL-0267 | VoiceOver names for the closed catalog icon set. | interface text | Muzieknoot |
| NL-0268 | VoiceOver names for the closed catalog icon set. | interface text | Gitaar |
| NL-0269 | VoiceOver names for the closed catalog icon set. | interface text | Camera |
| NL-0270 | VoiceOver names for the closed catalog icon set. | interface text | Televisie |
| NL-0271 | VoiceOver names for the closed catalog icon set. | interface text | Muzieknoten |
| NL-0272 | VoiceOver names for the closed catalog icon set. | interface text | Kwast |
| NL-0273 | VoiceOver names for the closed catalog icon set. | interface text | Huis |
| NL-0274 | VoiceOver names for the closed catalog icon set. | interface text | Auto |
| NL-0275 | VoiceOver names for the closed catalog icon set. | interface text | Vliegtuig |
| NL-0276 | VoiceOver names for the closed catalog icon set. | interface text | Winkelwagen |
| NL-0277 | VoiceOver names for the closed catalog icon set. | interface text | Telefoon |
| NL-0278 | VoiceOver names for the closed catalog icon set. | interface text | Hamer |
| NL-0279 | VoiceOver names for the closed catalog icon set. | interface text | Hart |
| NL-0280 | VoiceOver names for the closed catalog icon set. | interface text | Blad |
| NL-0281 | VoiceOver names for the closed catalog icon set. | interface text | Sterretjes |
| NL-0282 | VoiceOver names for the closed catalog icon set. | interface text | Pootafdruk |
| NL-0283 | VoiceOver names for the closed catalog icon set. | interface text | Hond |
| NL-0284 | VoiceOver names for the closed catalog icon set. | interface text | Kat |
| NL-0285 | VoiceOver names for the closed catalog icon set. | interface text | Vis |
| NL-0286 | VoiceOver names for the closed catalog icon set. | interface text | Vogel |
| NL-0287 | VoiceOver names for the closed catalog icon set. | interface text | Wasmachine |
| NL-0288 | VoiceOver names for the closed catalog icon set. | interface text | Droger |
| NL-0289 | VoiceOver names for the closed catalog icon set. | interface text | Vaatwasser |
| NL-0290 | VoiceOver names for the closed catalog icon set. | interface text | Koelkast |
| NL-0291 | VoiceOver names for the closed catalog icon set. | interface text | Bank |
| NL-0292 | VoiceOver names for the closed catalog icon set. | interface text | Douche |
| NL-0293 | VoiceOver names for the closed catalog icon set. | interface text | Tafellamp |
| NL-0294 | VoiceOver names for the closed catalog icon set. | interface text | Mensen |
| NL-0295 | VoiceOver names for the closed catalog icon set. | interface text | Gezin |
| NL-0296 | VoiceOver names for the closed catalog icon set. | interface text | Kinderwagen |
| NL-0297 | VoiceOver names for the closed catalog icon set. | interface text | Teddybeer |
| NL-0298 | VoiceOver names for the closed catalog icon set. | interface text | Stethoscoop |
| NL-0299 | VoiceOver names for the closed catalog icon set. | interface text | Pil |
| NL-0300 | VoiceOver names for the closed catalog icon set. | interface text | Label |
| NL-0301 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | heading text | Mijn dag |
| NL-0302 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | label text | Klaar %1$d van %2$d \| TIGHT |
| NL-0303 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | explanatory body text | Nog geen taken. Voeg er hieronder een toe. |
| NL-0304 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | interface text | Bezig |
| NL-0305 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | input placeholder text | Taak toevoegen \| TIGHT; 1.40x-REVIEW |
| NL-0306 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | heading text | Nieuwe taak |
| NL-0307 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Voeg toe |
| NL-0308 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | heading text | Taak bewerken |
| NL-0309 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Bewaar |
| NL-0310 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Markeer als klaar |
| NL-0311 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Heropen |
| NL-0312 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | interface text | Geen overeenkomsten |
| NL-0313 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Herschikken |
| NL-0314 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | Stop eerst de timer. |
| NL-0315 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | interface text | Naam is te lang (max. %lld tekens). |
| NL-0316 | Day planner: titles, composer, task rows, progress, and task lifecycle actions. | button or action label | De lopende taak kun je niet verwijderen |
| NL-0317 | Plural branches of the search result summary (one/other). | interface text | %d overeenkomende registratie |
| NL-0318 | Plural branches of the search result summary (one/other). | interface text | %d overeenkomende registraties |
