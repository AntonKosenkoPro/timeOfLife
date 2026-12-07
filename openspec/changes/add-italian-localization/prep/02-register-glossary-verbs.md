# 02 — Italy register, glossary, action verbs (candidate declaration)

> Candidate declaration for the adjudication report. Judge (family C) must accept,
> revise, or block this declaration before shipment. Informal-`tu` + infinitive-neutral
> mirrors the es-419 precedent (infinitive buttons: Continuar/Iniciar/Detener/Guardar).

## Register declaration (proposed)

- **Second person: informal `tu` (implicit, pronoun usually dropped).** Explanatory and error
  copy addresses the user as `tu` (`Inserisci`, `Riprova`, `Hai modifiche…`). No `Lei`, no `Voi`.
- **Short actions and button titles: infinitive-neutral.** (`Continua`, `Annulla`, `Salva`,
  `Elimina`, `Aggiungi`, `Chiudi`, `Cancella`, `Sincronizza ora`.) Matches iOS convention and es-419.
- **Declared exceptions (imperative, Apple-mandated or clipped):** `Accedi con Apple`
  (Sign in with Apple overlay, Apple wording), `Esci` (Sign Out tab row, clipped),
  `Avvia`/`Ferma` (timer Start/Stop — short imperatives, parallel to es Iniciar/Detener).
- **Headings:** nominal or infinitive phrases (`Modifica voce`, `Nuova categoria`, `Registra tempo`).
- **Punctuation:** mirror EN (`…` ellipsis U+2026, `…` in progress strings, `?` in confirm titles,
  `•` separators, curly quotes `“”` where EN uses them, `–`/`-` ranges untouched).
- **Placeholders:** `%@`, `%d`, `%lld`, `%1$d/%2$d`, `%ds` countdown kept with identical
  identity/type per the pilot format rule (positional reordering only where EN order is unnatural).

## Glossary (entry = voce, task = attività — never swapped)

| EN term | IT term | Rule |
|---|---|---|
| time entry (saved item) | **voce** (pl. **voci**) | History, editors, delete flows, search, Insights footnote |
| planner task / activity name | **attività** (invariable) | Day planner, timer name, Recents, By-activity lens |
| name | **nome** | Fields, pickers, counters |
| category / categories | **categoria / categorie** | Everywhere; seeds in `04` |
| notes | **note** (f.pl.) | Labels, placeholders, search, stop-decision |
| timer | **timer** (m., loanword) | Never *cronometro* (matches device/IT Apple usage) |
| track / tracking | **tracciare** (verb), **Traccia** (tab) | Tab `Traccia`; gerund avoided |
| sync / Sync now | **sincronizzazione** (n.), **Sincronizza ora** | Enrollment uses full noun |
| history / timeline | **cronologia** | Tab + empty states |
| insights | **Analisi** | Tab (short; flagged for rendered-fit check vs *Statistiche*) |
| local data / erase | **dati locali / Cancella** | Destructive confirm copy keeps *definitivamente* |
| device / relay | **dispositivo / relay** | *relay* stays a loanword (existing mechanism term) |
| account / sign out | **account / Esci**, **disconnettersi** in sentences | `Esci` only for the clipped Profile row |
| code (OTP) | **codice** (monouso on first mention) | `codice a 6 cifre` |
| match / matches (search) | **corrispondente / corrispondenza** | Summary + no-match copy |
| done (planner) | **completata** (feminine — *attività*) | `Segna come completata`, `Completate %1$d di %2$d` |

## Action-verb table (EN → IT, consistent everywhere)

| EN | IT | Used in |
|---|---|---|
| Continue | **Continua** | Welcome, email submit, Apple-path CTAs |
| Cancel | **Annulla** | Sheets, sync enrollment, editors |
| Save | **Salva** | Category editor, task editor; `Salva voce` / `Salva categoria` for confirm labels |
| Delete | **Elimina** | Entry/category/account destructive confirms |
| Erase (local data) | **Cancella** | Distinct from *Elimina*: device-data wipe only (`Cancella i dati locali`) |
| Clear | **Cancella** | Search clear, name clear |
| Add | **Aggiungi** | Category, task, entry (`Aggiungi voce/categoria/un'attività`) |
| Close | **Chiudi** | CREATE-sheet X dismiss labels |
| Try again | **Riprova** | All error recoveries (single word) |
| Resend | **Invia di nuovo** | OTP resend + countdown |
| Start (timer) | **Avvia** | `timer.start`; never *Inizia* for the timer button |
| Stop (timer) | **Ferma** | `timer.stop`; `Ferma e salva il timer` (compact) |
| Resume | **Riprendi %@** | Dormant-track resume |
| Reopen | **Riapri** | Planner completed task |
| Reorder | **Riordina** | Planner accessibility |
| Mark done | **Segna come completata** | Planner (feminine agreement) |
| Review / Discard | **Rivedi / Scarta** | Stop-decision notes sheet |
| Choose / Select | **Scegli / Seleziona %@** | Name picker / activity selector |
| Log time | **Registra tempo** | Manual-entry sheet title + History `[+]` |
| Sync now | **Sincronizza ora** | Profile row |

## Register edge cases (for the judge)

1. `authGate.title` "Log in to start tracking" → `Accedi per iniziare a tracciare` (imperative;
   exception logged above, Apple-idiomatic).
2. `timer.ready` "Ready" → `Pronto` (masculine default; adjective agrees with timer-state context,
   flagged for voice consistency, not grammar).
3. `timer.saved` "Saved" → `Salvato` (past participle agrees with implicit masculine *timer*/entry save;
   consistent with `Salvato %@` Live Activity card).
4. `insights.empty.today/week` use impersonal `Niente tracciato…` (avoids gendered participle drift).
5. `planner.deleteRunning` mirrors EN's missing terminal period (parity of punctuation, not a typo fix).
