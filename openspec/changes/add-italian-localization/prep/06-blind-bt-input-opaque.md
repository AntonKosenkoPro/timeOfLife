# 06 — Back-translation input (SEPARATE session, candidate + neutral context ONLY)

> RULES FOR THE BACK-TRANSLATION SESSION (independent reviewer):
> 1. This file is the ONLY input. Do NOT open any other prep file.
> 2. Task: render each IT candidate back into plain English, literally, without polishing.
> 3. Record one line per ID: `ID | back-translation | observation (optional)`.
> 4. Context is deliberately thin (screen + constraint). Work from the IT text alone;
>    do not consult English originals, word lists, or prior notes.
> 5. Synthetic data only. `%@`, `%d`, `%lld`, `%1$d`, `%2$d`, `%ds` are placeholders — copy them through.
> 6. Output goes to a NEW file (never edit this one); a later independent pass reviews divergences.

| ID | Neutral context (screen + constraint) | IT candidate (translate back to English) |
|---|---|---|
| IT-0001 | App name, never translated | Lifio |
| IT-0002 | Welcome tagline, one line | Tracker personale del tempo. |
| IT-0003 | Welcome button | Continua con l'email |
| IT-0004 | Full-screen gate headline | Accedi per iniziare a tracciare |
| IT-0005 | Welcome button, no account | Continua senza account |
| IT-0006 | Welcome footnote | Un account serve solo per sincronizzare tra dispositivi. |
| IT-0007 | Profile row | Attiva la sincronizzazione |
| IT-0008 | Profile footnote | La cronologia resta su questo dispositivo finché non attivi la sincronizzazione. |
| IT-0009 | Destructive row | Elimina i dati locali |
| IT-0010 | Confirm dialog title | Eliminare i dati locali? |
| IT-0011 | Confirm dialog message, long | Questa azione elimina definitivamente tutte le voci, le attività, le categorie, le bozze e i dati locali in attesa su questo dispositivo. Nessun account coinvolto: non ci sarà nulla da sincronizzare né da recuperare. |
| IT-0012 | Sheet title | Attiva la sincronizzazione |
| IT-0013 | Sheet message | La cronologia, le categorie e le attività sul dispositivo vengono aggiunte automaticamente al tuo account. I dati esistenti dell'account vengono conservati. |
| IT-0014 | Progress label | Preparazione dell'account… |
| IT-0015 | Button | Annulla |
| IT-0016 | Button | Riprova |
| IT-0017 | Error banner | Impossibile preparare l'account. Controlla la connessione e riprova. |
| IT-0018 | Error banner | La configurazione della sincronizzazione è già in corso. |
| IT-0019 | Error banner | Non c'è cronologia sul dispositivo da importare. |
| IT-0020 | Error banner | La configurazione della sincronizzazione è stata annullata. |
| IT-0021 | Error banner | Configurazione della sincronizzazione non disponibile. Riprova. |
| IT-0022 | Banner with placeholder name | Riprendi %@ |
| IT-0023 | Sheet title | Continua con l'email |
| IT-0024 | Text field label | Email |
| IT-0025 | Sheet subtitle | Inserisci la tua email: ti invieremo un codice monouso. |
| IT-0026 | Button | Continua |
| IT-0027 | Sheet title | Inserisci il codice |
| IT-0028 | Instruction with email placeholder | Inserisci il codice a 6 cifre inviato a %@ |
| IT-0029 | Button | Invia di nuovo il codice |
| IT-0030 | Countdown with seconds placeholder | Invia di nuovo il codice tra %ds |
| IT-0031 | VoiceOver label with digit count | Codice monouso, %d cifre |
| IT-0032 | VoiceOver hint | Tocca due volte per modificare |
| IT-0033 | Button | Annulla |
| IT-0034 | Screen title | Account |
| IT-0035 | Section header | Account |
| IT-0036 | Section footer | L'uscita conserva i dati su questo dispositivo. Accedendo di nuovo verranno ripristinati. |
| IT-0037 | Section header | Questo dispositivo |
| IT-0038 | Section footer | Rimuove solo i dati di questo account da questo dispositivo e ti disconnette. I dati sincronizzati restano sul relay. |
| IT-0039 | Destructive row | Elimina i dati locali |
| IT-0040 | Confirm dialog title | Uscire dall'account? |
| IT-0041 | Confirm dialog message | Verrai disconnesso su questo dispositivo. I tuoi dati restano su questo dispositivo e sul relay. |
| IT-0042 | Section header | Eliminazione definitiva |
| IT-0043 | Section footer | Elimina definitivamente il tuo account Lifio e i dati sincronizzati, oltre ai dati di questo account su questo dispositivo. Gli altri dispositivi verranno disconnessi. |
| IT-0044 | Confirm dialog title | Eliminare l'account e i dati locali? |
| IT-0045 | Confirm dialog message, long | Questa azione elimina definitivamente il tuo account Lifio e tutte le voci, le categorie e le note sincronizzate, e rimuove i dati di questo account da questo dispositivo. Gli altri dispositivi verranno disconnessi. |
| IT-0046 | Destructive button | Elimina account e dati locali |
| IT-0047 | Progress label | Eliminazione dell'account… |
| IT-0048 | Error banner | Impossibile eliminare l'account. Riprova. |
| IT-0049 | Error title | Impossibile eliminare l'account |
| IT-0050 | Error banner | Sei offline. Connettiti e riprova. |
| IT-0051 | Error title | Sei offline |
| IT-0052 | Status message | Il tuo account esiste ancora. Nessun dato è stato eliminato. |
| IT-0053 | Status title | L'account esiste ancora |
| IT-0054 | Status message | Account eliminato. La revoca dell'autorizzazione Apple è ancora in corso e verrà completata automaticamente. |
| IT-0055 | Screen title | Completa la pulizia dell'account |
| IT-0056 | Instruction message | Il tuo account è stato eliminato, ma alcuni dati locali non sono stati rimossi. Ripeti la pulizia ora. |
| IT-0057 | Button | Pulisci ora |
| IT-0058 | Inline conjunction fragment | e |
| IT-0059 | Validation message | L'email è obbligatoria. |
| IT-0060 | Sentence prefix fragment | L'email deve |
| IT-0061 | Sentence ending fragment | essere un indirizzo email valido |
| IT-0062 | Sentence ending fragment | contenere al massimo 254 caratteri |
| IT-0063 | Validation message | Inserisci il codice. |
| IT-0064 | Sentence prefix fragment | Il codice deve |
| IT-0065 | Sentence ending fragment | essere un codice a 6 cifre |
| IT-0066 | Error banner | Controlla i dati inseriti. |
| IT-0067 | Error banner | Il server ha riscontrato un errore. Riprova. |
| IT-0068 | Error banner | Troppi tentativi. Riprova più tardi. |
| IT-0069 | Error banner | Codice errato. Riprova. |
| IT-0070 | Error banner | Questo codice è scaduto. Richiedine uno nuovo. |
| IT-0071 | Error banner | Troppi tentativi. Richiedi un nuovo codice. |
| IT-0072 | Error banner | Sessione scaduta. Accedi di nuovo. |
| IT-0073 | Error banner | Sessione invalidata per motivi di sicurezza. Accedi di nuovo. |
| IT-0074 | Error banner | Sei offline. |
| IT-0075 | Error banner | Qualcosa è andato storto. Riprova. |
| IT-0076 | Error banner | Sessione scaduta. Accedi di nuovo. |
| IT-0077 | Error banner | Informazioni sul dispositivo mancanti. Aggiorna l'app e riprova. |
| IT-0078 | Error banner | Sessione scaduta. Accedi di nuovo. |
| IT-0079 | Error banner | Sessione già aggiornata. Riprova. |
| IT-0080 | Error banner | Conflitto di accesso. Riprova. |
| IT-0081 | Error banner | L'accesso con Apple non è al momento disponibile. Riprova più tardi. |
| IT-0082 | Error banner | Accesso con Apple non riuscito. Riprova. |
| IT-0083 | Button label | Accedi con Apple |
| IT-0084 | Error banner | Accesso con Apple non riuscito. Riprova. |
| IT-0085 | Main action button | Avvia |
| IT-0086 | Main action button | Ferma |
| IT-0087 | Accessibility hint | Ferma il timer e salva la voce |
| IT-0088 | Empty-state prompt | Inserisci il nome di un'attività per iniziare |
| IT-0089 | Empty text field question | A cosa hai lavorato? |
| IT-0090 | Status word | Salvato |
| IT-0091 | Status word | Salvataggio… |
| IT-0092 | Status word | In corso |
| IT-0093 | Status word | Pronto |
| IT-0094 | Section header | Recenti |
| IT-0095 | Empty-state hint | Le attività che tracci appariranno qui. |
| IT-0096 | Accessibility label with name | Seleziona %@ |
| IT-0097 | System button | Ferma e salva il timer |
| IT-0098 | System status with name | %@, timer in corso |
| IT-0099 | Timestamp with time | Iniziato %@ |
| IT-0100 | Timestamp with time | Iniziato ieri %@ |
| IT-0101 | Sheet title | Ora di inizio |
| IT-0102 | Option | Oggi |
| IT-0103 | Option | Ieri |
| IT-0104 | Button | Conferma l'ora di inizio |
| IT-0105 | Button, long | Sposta l'inizio di 15 minuti più tardi |
| IT-0106 | Button, long | Sposta l'inizio di 30 minuti più tardi |
| IT-0107 | Saved card with duration | Salvato %@ |
| IT-0108 | Tab label | Traccia |
| IT-0109 | Tab label | Cronologia |
| IT-0110 | Tab label | Analisi |
| IT-0111 | Screen title | Profilo |
| IT-0112 | Row label | Account |
| IT-0113 | Row label, short | Esci |
| IT-0114 | Row label | Sincronizza ora |
| IT-0115 | Status label | Sincronizzazione… |
| IT-0116 | Status label | Sincronizzazione riuscita |
| IT-0117 | Relative time with placeholder | %@ fa |
| IT-0118 | Relative time | Meno di un minuto fa |
| IT-0119 | Error banner | Sincronizzazione non riuscita. Riprova. |
| IT-0120 | Row label | Categorie |
| IT-0121 | Section header | Su questo dispositivo |
| IT-0122 | Section footer | Categorie e voci sono archiviate su questo dispositivo. La sincronizzazione è facoltativa. |
| IT-0123 | Destructive row | Cancella i dati locali |
| IT-0124 | Confirm dialog title | Cancellare i dati locali? |
| IT-0125 | Confirm dialog message | Questa azione elimina definitivamente tutte le categorie, le voci e i dati di sincronizzazione in attesa su questo dispositivo e ti disconnette. |
| IT-0126 | Button | Cancella |
| IT-0127 | Button | Annulla |
| IT-0128 | Technical suffix | Debug |
| IT-0129 | Technical suffix | Internal |
| IT-0130 | Empty-state title | Ancora niente qui |
| IT-0131 | Empty-state subtitle | Le sessioni completate formeranno una cronologia qui. |
| IT-0132 | Empty-state title | Ancora niente qui |
| IT-0133 | Empty-state subtitle | Le tendenze emergono dopo aver tracciato un po' di tempo. |
| IT-0134 | Day label | Oggi |
| IT-0135 | Day label | Ieri |
| IT-0136 | Status chip | In corso |
| IT-0137 | Total suffix, lowercase | tracciato |
| IT-0138 | Indicator fragment, lowercase | con note |
| IT-0139 | Summary fragment, lowercase | corrispondenti |
| IT-0140 | Search field prompt | Cerca voci per nome e categoria |
| IT-0141 | Empty result title | Nessuna voce corrispondente |
| IT-0142 | Empty result hint | Prova con altre parole o date. |
| IT-0143 | Button | Cancella ricerca |
| IT-0144 | Syntax example line, keywords stay as-is | Esempio: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes |
| IT-0145 | Excerpt label | Note: |
| IT-0146 | Diagnostic with placeholder | Qualificatore sconosciuto "%@". Usa in:, started:, ended:, duration: o has:. |
| IT-0147 | Diagnostic with placeholder | Campo sconosciuto "%@". Usa name, categories o notes. |
| IT-0148 | Diagnostic with placeholder | Valore mancante dopo "%@". |
| IT-0149 | Diagnostic with special characters | Virgolette non chiuse. Chiudi ogni " e usa \" o \\ nelle frasi. |
| IT-0150 | Diagnostic with placeholder | Controlla la data dopo "%@". Usa YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ o HH:MM. |
| IT-0151 | Diagnostic with placeholder | Controlla l'intervallo "%@". Usa A..B, A..* o *..B con il limite precedente per primo. |
| IT-0152 | Diagnostic with placeholder | Controlla "%@". Usa AND/OR tra i gruppi; le parentesi e i qualificatori negati (tranne -has:notes e -has:category) non sono supportati. |
| IT-0153 | Diagnostic with placeholder | Controlla has:"%@". Usa has:notes o has:category (nega con -has:). |
| IT-0154 | Diagnostic with placeholder | Controlla l'ora in "%@". Usa HH:MM o HH:MM:SS (00:00–23:59). |
| IT-0155 | Diagnostic with placeholder | Controlla la durata in "%@". Usa le unità d/h/m/s, es. 1h, 90m, 2d5h (dall'unità maggiore). |
| IT-0156 | Offline banner | Sei offline. Connettiti e riprova. |
| IT-0157 | Error title | Sincronizzazione non riuscita |
| IT-0158 | Button | OK |
| IT-0159 | Period option | Oggi |
| IT-0160 | Period option | Questa settimana |
| IT-0161 | Period option | Sempre |
| IT-0162 | Lens option | Per categoria |
| IT-0163 | Lens option | Per attività |
| IT-0164 | Row label | Senza categoria |
| IT-0165 | Footnote, one line | Una voce con più categorie conta interamente per ciascuna. |
| IT-0166 | Empty-state line | Niente tracciato oggi, per ora. |
| IT-0167 | Empty-state line | Niente tracciato questa settimana, per ora. |
| IT-0168 | Sheet title | Registra tempo |
| IT-0169 | Button | Annulla |
| IT-0170 | Card label | Inizio |
| IT-0171 | Card label | Fine |
| IT-0172 | Sheet title | Modifica voce |
| IT-0173 | Accessibility label, close button | Chiudi |
| IT-0174 | Accessibility label, confirm button | Aggiungi voce |
| IT-0175 | Accessibility label, confirm button | Salva voce |
| IT-0176 | Confirm dialog title | Eliminare questa voce? |
| IT-0177 | Confirm dialog message | Questa voce verrà eliminata. Puoi agitare per annullare. |
| IT-0178 | Button | Elimina |
| IT-0179 | Error banner | Questa voce è stata modificata altrove. Chiudila e riaprila, poi riprova. |
| IT-0180 | Field label | Nome |
| IT-0181 | Field placeholder example | es. Palestra |
| IT-0182 | Duration line with placeholder | Durata: %@ |
| IT-0183 | Validation message | La fine deve essere dopo l'inizio |
| IT-0184 | Field label | Categorie |
| IT-0185 | Field label | Note |
| IT-0186 | Field placeholder | Note facoltative |
| IT-0187 | Button | Registra tempo |
| IT-0188 | Button | Cancella nome |
| IT-0189 | Screen title | Scegli nome |
| IT-0190 | Hint with name placeholder | Nessuna corrispondenza — Fine userà "%@" come nuovo nome. |
| IT-0191 | Counter line, placeholders kept | %@ • %d/2000 |
| IT-0192 | Counter, placeholder kept | %d/2000 |
| IT-0193 | Editor placeholder | Caro diario... |
| IT-0194 | Sheet title | Timer fermato |
| IT-0195 | Sheet message | Hai modifiche alle note non salvate. Vuoi rivederle prima di salvare? |
| IT-0196 | Button | Rivedi le note |
| IT-0197 | Button | Scarta le modifiche |
| IT-0198 | Starter category name | Lavoro |
| IT-0199 | Starter category name | Hobby |
| IT-0200 | Starter category name | Sport |
| IT-0201 | Starter category name | Studio |
| IT-0202 | Starter category name | Relax |
| IT-0203 | Starter category name | Sonno |
| IT-0204 | Starter category name | Intrattenimento |
| IT-0205 | Starter category name | Cibo |
| IT-0206 | Accessibility state | Selezionato |
| IT-0207 | Accessibility state | Non selezionato |
| IT-0208 | Accessibility state with position | Selezionato, %d di %d |
| IT-0209 | Screen title | Categorie |
| IT-0210 | Button | Aggiungi categoria |
| IT-0211 | Empty-state title | Nessuna categoria |
| IT-0212 | Empty-state hint | Aggiungine una per etichettare le voci. |
| IT-0213 | Accessibility label | Categoria |
| IT-0214 | Accessibility hint | Tocca due volte per modificare. |
| IT-0215 | Loading label | Caricamento categorie… |
| IT-0216 | Confirm dialog title | Eliminare la categoria? |
| IT-0217 | Confirm dialog message with name | %@ verrà rimossa da tutte le voci. Le voci vengono conservate. Puoi agitare per annullare. |
| IT-0218 | Button | Elimina |
| IT-0219 | Error banner | Esiste già una categoria con questo nome. |
| IT-0220 | Status banner | Modificata su un altro dispositivo. Mostro la versione più recente. |
| IT-0221 | Error banner | Impossibile salvare localmente. Riprova. |
| IT-0222 | Sheet title | Nuova categoria |
| IT-0223 | Sheet title | Modifica categoria |
| IT-0224 | Field label | Nome |
| IT-0225 | Field placeholder example | es. Sport |
| IT-0226 | Field label | Icona |
| IT-0227 | Helper text, long | Questa icona non è disponibile in questa versione di iOS e viene mostrata come etichetta. |
| IT-0228 | Button | Salva |
| IT-0229 | Button | Annulla |
| IT-0230 | Accessibility label, close button | Chiudi |
| IT-0231 | Accessibility label, confirm button | Salva categoria |
| IT-0232 | Destructive row | Elimina categoria |
| IT-0233 | Validation message | Inserisci il nome della categoria. |
| IT-0234 | Validation message | Il nome deve contenere al massimo 60 caratteri. |
| IT-0235 | Icon accessibility name | Orologio |
| IT-0236 | Icon accessibility name | Portatile |
| IT-0237 | Icon accessibility name | Valigetta |
| IT-0238 | Icon accessibility name | Libro |
| IT-0239 | Icon accessibility name | Matita e righello |
| IT-0240 | Icon accessibility name | Cervello |
| IT-0241 | Icon accessibility name | Camminata |
| IT-0242 | Icon accessibility name | Corsa |
| IT-0243 | Icon accessibility name | Allenamento forza |
| IT-0244 | Icon accessibility name | Yoga |
| IT-0245 | Icon accessibility name | Ciclismo |
| IT-0246 | Icon accessibility name | Nuoto |
| IT-0247 | Icon accessibility name | Calcio |
| IT-0248 | Icon accessibility name | Pallacanestro |
| IT-0249 | Icon accessibility name | Tennis |
| IT-0250 | Icon accessibility name | Ginnastica |
| IT-0251 | Icon accessibility name | Mente e corpo |
| IT-0252 | Icon accessibility name | Allenamento core |
| IT-0253 | Icon accessibility name | Manubrio |
| IT-0254 | Icon accessibility name | Bicicletta |
| IT-0255 | Icon accessibility name | Libri |
| IT-0256 | Icon accessibility name | Tocco di laurea |
| IT-0257 | Icon accessibility name | Computer desktop |
| IT-0258 | Icon accessibility name | Tastiera |
| IT-0259 | Icon accessibility name | Controller di gioco |
| IT-0260 | Icon accessibility name | Forchetta e coltello |
| IT-0261 | Icon accessibility name | Tazza e piattino |
| IT-0262 | Icon accessibility name | Carota |
| IT-0263 | Icon accessibility name | Letto |
| IT-0264 | Icon accessibility name | Luna e stelle |
| IT-0265 | Icon accessibility name | Luna dormiente |
| IT-0266 | Icon accessibility name | Film |
| IT-0267 | Icon accessibility name | Nota musicale |
| IT-0268 | Icon accessibility name | Chitarra |
| IT-0269 | Icon accessibility name | Fotocamera |
| IT-0270 | Icon accessibility name | Televisione |
| IT-0271 | Icon accessibility name | Note musicali |
| IT-0272 | Icon accessibility name | Pennello |
| IT-0273 | Icon accessibility name | Casa |
| IT-0274 | Icon accessibility name | Auto |
| IT-0275 | Icon accessibility name | Aereo |
| IT-0276 | Icon accessibility name | Carrello della spesa |
| IT-0277 | Icon accessibility name | Telefono |
| IT-0278 | Icon accessibility name | Martello |
| IT-0279 | Icon accessibility name | Cuore |
| IT-0280 | Icon accessibility name | Foglia |
| IT-0281 | Icon accessibility name | Scintille |
| IT-0282 | Icon accessibility name | Impronta di zampa |
| IT-0283 | Icon accessibility name | Cane |
| IT-0284 | Icon accessibility name | Gatto |
| IT-0285 | Icon accessibility name | Pesce |
| IT-0286 | Icon accessibility name | Uccello |
| IT-0287 | Icon accessibility name | Lavatrice |
| IT-0288 | Icon accessibility name | Asciugatrice |
| IT-0289 | Icon accessibility name | Lavastoviglie |
| IT-0290 | Icon accessibility name | Frigorifero |
| IT-0291 | Icon accessibility name | Divano |
| IT-0292 | Icon accessibility name | Doccia |
| IT-0293 | Icon accessibility name | Lampada da tavolo |
| IT-0294 | Icon accessibility name | Persone |
| IT-0295 | Icon accessibility name | Famiglia |
| IT-0296 | Icon accessibility name | Passeggino |
| IT-0297 | Icon accessibility name | Orsacchiotto |
| IT-0298 | Icon accessibility name | Stetoscopio |
| IT-0299 | Icon accessibility name | Pillola |
| IT-0300 | Icon accessibility name | Etichetta |
| IT-0301 | Screen title | La mia giornata |
| IT-0302 | Progress label with two numbers | Completate %1$d di %2$d |
| IT-0303 | Empty-state hint | Nessuna attività. Aggiungine una qui sotto. |
| IT-0304 | Status chip | In corso |
| IT-0305 | Composer placeholder | Aggiungi un'attività |
| IT-0306 | Sheet title | Nuova attività |
| IT-0307 | Button | Aggiungi |
| IT-0308 | Sheet title | Modifica attività |
| IT-0309 | Button | Salva |
| IT-0310 | Button | Segna come completata |
| IT-0311 | Button | Riapri |
| IT-0312 | Empty result | Nessuna corrispondenza |
| IT-0313 | Accessibility action | Riordina |
| IT-0314 | Blocking message | Prima ferma il timer. |
| IT-0315 | Validation with number | Il nome è troppo lungo (max %lld caratteri). |
| IT-0316 | Blocking message | Non puoi eliminare l'attività in corso |

| IT-0317 | Plural branch label, count equals 1 | %d voce corrispondente |
| IT-0318 | Plural branch label, count differs from 1 | %d voci corrispondenti |
