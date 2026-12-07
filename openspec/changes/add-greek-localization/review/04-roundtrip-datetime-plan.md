# 04 — Accents/monotonic round-trip + dates/times test plan (tasks 2.4, 3.2–3.3 prep)

No Xcode/sim runs in this prep pass (per session constraint). This is the plan executed after the pilot gate.

## A. Accented Greek round-trip (existing search semantics, no new folding)

Corpus (synthetic, monotone-correct — never user data):
1. `Γυμναστήριο` (tonos on ί, ό) — entry name; save → close → reopen → verbatim compare (code-unit equality, NFC as typed).
2. `Αθλητισμός πρωινός` — name + ordered categories [`Αθλητισμός`, `Χαλάρωση`]; search plain `αθλητισμός`? No — record current semantics first: search is exact-text grouped / `in:` unions per `HistorySearchEvaluator`. Test vectors:
   - plain `Γυμναστήριο` matches the entry;
   - `in:name Γυμναστήριο` matches; `in:categories Αθλητισμός` matches via category;
   - phrase `"πρωινή προπόνηση"` matches notes phrase;
   - `has:notes` / `has:category` with and without `-` negation;
   - uppercase `AND`/`OR` groups (`Γυμναστήριο OR Κολύμβηση`).
3. Notes with dialytika-adjacent and punctuation mix: `Ρολόι — πρωί· βράδυ;` (em-dash, ano teleia, erotimatiko in user text, not UI copy) round-trips byte-identical.
4. Long accented word wrap: `προπονητής` × repeated in notes; verify no truncation at default + accessibility Dynamic Type, compact iPhone + iPad.

## B. Data-behavior invariance (3.2)

- Fresh guest dataset seeds 8 Greek starter names from `02` draft (`Εργασία, Χόμπι, Αθλητισμός, Εκπαίδευση, Χαλάρωση, Ύπνος, Ψυχαγωγία, Φαγητό`).
- Language switch el→en→el on a dataset with existing categories/entries/timer/planner/sync state: assert zero renames, zero reseeds, zero user-text rewrites; timer/planner/sync behavior unchanged (snapshot before/after: category ids+names, entry texts, timer state, outbox count).

## C. Dates / times / durations / counts in `el` (2.4 — system formatters only)

- No custom patterns anywhere; format argument identity/type preserved, positional reordering only (`%1$d/%2$d` already positional; `%@ • %d/2000` order kept).
- Matrix (Greece region, `el` locale): `DateFormatter` date/time styles, 12/24-hour honoring user region preference, `timer.startedAt/startedYesterday`, day labels (`Σήμερα/Χθες`), relative-then-absolute history headers, per-day totals, `entry.duration`, `activity.savedWithDuration`, `profile.lastSynced.ago/justNow`, `notes.editorSubtitle/counter`, `planner.progressLabel`, search summary `one/other`.
- Counts: force `1` → `one` branch (`1 αντίστοιχη εγγραφή`), `0/2/5` → `other` branch; no missing-category fallback.

## D. Entry criteria for the later verification pass

Backend `gofmt/go vet/golangci-lint/go test` green (no backend edits expected); iOS `swiftlint --strict` + build + full `xcodebuild test` green on one simulator at a time; FURPS U4 rows re-checked; docs updated. All deferred to the post-gate implementation pass.
