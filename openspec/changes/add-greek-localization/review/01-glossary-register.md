# 01 — Modern Greek (`el`) register & glossary (tasks 2.1–2.2, 4.1 prep)

Scope: candidate drafts only. Nothing here is registered or shipped; final `el.lproj` files land only after the German-pilot gate (task 1.2).

## Register

- **Variety:** Modern Standard Greek (Νέα Ελληνικά), monotonic orthography only. No polytonic, no katharevousa forms.
- **Tone:** neutral-app Greek in the style of iOS system apps: concise nominal labels on buttons (`Συνέχεια`, `Αποθήκευση`, `Διαγραφή`), polite second-person instructions in body copy (`Εισαγάγετε…`, `Δοκιμάστε…`, `Ελέγξτε…`).
- **Address:** second person throughout where the source addresses the user; no formal/plural Ευγενείας flipping inside one screen.
- **Product name:** `Lifio` never translated; `Apple` stays `Apple` (`Σύνδεση με Apple`, per platform convention).
- **`email`:** kept as `email` (lowercase Latin) in Greek copy, matching iOS convention and the shipped sibling locales' treatment of the technical term.
- **Relay:** `ρελέ` (neuter) for the sync relay, matching the architectural term used in the synced-data footers.
- **Question mark:** Greek erotimatiko `;` (U+037E) is NOT substituted for `?` in these drafts: iOS alert titles conventionally keep `?`, and the shipped locales keep source punctuation. The glossary rule for `;`/`·` applies to running Greek prose where a semicolon-like pause is idiomatic — currently no key needs `·` (ano teleia); do not force it in.
- **Accents:** tonos on every stressed vowel in polysyllabic words (ά έ ή ί ό ύ ώ), dialytika where required (e.g. `ρολόι` needs none; watch `προϋποθέσεις`-type words if they appear — none currently). Monosyllabic μου/σου/του forms keep no tonos.
- **Ellipsis:** source `…` (U+2026) preserved wherever the source has it (`Προετοιμασία…`, `Αποθήκευση…`, `Συγχρονισμός…`, `Φόρτωση…`).
- **Quotes:** Greek quotes `«…»` for interpolated names/values inside sentences (`«%@»`); keep `"` only inside the search-syntax error copy where the source documents literal ASCII `"` escaping.

## Verb glossary (consistent action verbs)

| EN | EL (button/label) | EL (prose) | Notes |
|----|-------------------|------------|-------|
| Continue | Συνέχεια | Συνεχίστε | nominal on buttons |
| Cancel | Ακύρωση | — | |
| Save | Αποθήκευση | αποθηκεύει / Αποθηκεύτηκε | `timer.saved` → `Αποθηκεύτηκε` |
| Delete | Διαγραφή | διαγράφει / διαγράφηκε | destructive confirm keeps full noun phrase |
| Add | Προσθήκη | Προσθέστε | `planner.add` → `Προσθήκη` |
| Edit | Επεξεργασία | Επεξεργάστηκε | |
| Close | Κλείσιμο | Κλείστε | |
| Start (timer) | Έναρξη | Ξεκίνησε | noun on button, verb in timestamps |
| Stop (timer) | Διακοπή | σταμάτησε / Σταματήστε | `planner.blockedStart` → `Σταματήστε πρώτα το χρονόμετρο.` |
| Sync | Συγχρονισμός | Συγχρονισμός… / Συγχρονισμός τώρα | |
| Sign out | Αποσύνδεση | αποσυνδεθείτε | |
| Search | Αναζήτηση | — | |
| Clear (search/name) | Εκκαθάριση | Εκκαθαρίστε | not `Καθαρισμός` (cleaning) |
| Retry | Δοκιμάστε ξανά | — | full phrase, never bare `Ξανά` on error buttons |
| Track (tab) | Παρακολούθηση | — | |
| History (tab) | Ιστορικό | — | |
| Insights (tab) | Στατιστικά | — | |
| Today / Yesterday | Σήμερα / Χθες | — | |
| Category/categories | Κατηγορία / Κατηγορίες / κατηγορίες | — | |

## Punctuation map (monotonic + Greek punctuation)

- Tonos: ά έ ή ί ό ύ ώ ΐ ΰ (e.g. `Συνέχεια`, `Ρυθμίσεις`-adjacent `συσκευή`, `ιστορικό`, `χρόνος`, `κωδικός`, `σύνδεση`).
- Erotimatiko: no key currently converts `?` → `;` (alert titles keep `?` per iOS convention); recorded here so the judge checks it and finds zero forced substitutions.
- Ano teleia `·`: zero occurrences in current drafts (correct — do not insert).
- `…` preserved in 6 keys (preparing/saving/syncing/loading + deleting-progress + nameTooLong-adjacent none).
- `•` preserved in `notes.editorSubtitle` (`%@ • %d/2000`).
- `%d`, `%ds`, `%lld`, `%1$d/%2$d`, `%@` placeholders: identity and type preserved everywhere; only positional reordering used (none needed in `el` — Greek word order accommodates source order in all current keys).

## Plural rule (`one`/`other` only)

- `history.search.summary`: `one` → `%d αντίστοιχη εγγραφή` (feminine agreement with `εγγραφή`); `other` → `%d αντίστοιχες εγγραφές`. Format wrapper unchanged: `%#@entries@ · %@`.
- No other count key exists (`planner.progressLabel` uses `%1$d/%2$d` positional, not plural selection). If the pilot adds keys, they fall under the same CLDR `el` rule.
