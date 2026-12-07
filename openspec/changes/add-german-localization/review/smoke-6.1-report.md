# Smoke QA record — task 6.1 (INCOMPLETE: iPad accessibility-size gap)

Build: Debug `TimeOfLife.app` from `988dcb61` (same sources as `49a6e6a6`
for all iOS code/resources), installed via `simctl install`.
Test data: synthetic guest/local only (`Morgentraining`, `Regenpause`,
`Abendspaziergang`, German seed categories). No accounts, no backend, no PII.
Evidence captures: `/tmp/lifio-de-smoke/raw/` (auto-captured PNGs, by timestamp).
No binaries committed to git.

## iPhone 17 (4F57C9AB, iOS 27.2) — de / Germany region — default size: PASS

- Welcome: `Melde dich an, um zu tracken`, tagline, sync note, all three
  actions German, no clipping.
- Guest shell: Track (`Erfassen` tab+heading, `Erledigt: 0 von 0`,
  idle prompt, `Woran hast du gearbeitet?`, `Start`, `Zuletzt` + hint).
- Log Time form: `Zeit eintragen`, `Dauer: 1h`, `Schließen`,
  `Eintrag hinzufügen`, `Name`/`z. B. Fitnessstudio`, `Beginn`/`Ende`
  with `07.12.2026` + 24h times, all 8 German seeds, `Kategorie hinzufügen`,
  `Notizen`/`Optionale Notizen`. German seed on fresh file confirmed.
- Name picker: `Namen wählen`, `Zurück`, no-match hint wraps in 2 lines,
  `Namensfeld leeren` clears (verified after an autocorrect tangle).
- History row: `Heute`, `1h erfasst`, `Morgentraining, 1h, Sport,
  17:40 – 18:40`, `Laufen` icon. No truncation.
- Search `training`: summary `1 passender Eintrag · 1h`, filtered total
  `1h in Treffern`. No truncation.
- Insights: `Heute/Diese Woche/Gesamt`, `1h erfasst · Diese Woche`,
  `Nach Kategorie/Nach Aktivität`, `Sport 1h`, footnote
  `Ein Eintrag mit mehreren Kategorien zählt jeweils voll.` on one line.
- Profile (guest): `Sync aktivieren` + footer, `Auf diesem Gerät`,
  `Kategorien` + footer, `Lokale Daten löschen`, version `Debug` suffix
  untranslated. Guest-erase dialog (v2 G011 wording) fits, `Abbrechen`
  cancels without data loss.
- Manage Categories: 8 German seeds with icons (`Aktenkoffer`,
  `Lesezeichen`, `Tasse Auf Einer Untertasse`, `Essen`, `Format`,
  `Schlafenszeit`, `Laufen`, `Fernseher`); `Unterhaltung` (12 chars) fits.
- Category editor: `Kategorie bearbeiten`, `Schließen`,
  `Kategorie speichern`, `Name`, `Symbol`, icon cells
  (`Symbol, Uhr`/`Uhr`, `Symbol, Etikett`), `Kategorie löschen`.
- Category delete confirm: `Kategorie löschen?` + full message + 
  `Abbrechen`/`Löschen`; shake → system `Löschen widerrufen` dialog →
  `Widerrufen` restores all 8 seeds (end-to-end undo verified).
- My Day: `Mein Tag`, `Neu anordnen`, empty hint, `Neue Aufgabe`,
  `Aufgabe hinzufügen`; created `Regenpause` (toggle
  `Als erledigt markieren`, dimmed `Start`); editor sheet
  (`Aufgabe bearbeiten`, `Schließen`, `Speichern`, `Name`,
  `Kategorien`, `Notizen`, red `Löschen`).
- Email entry (no backend): `Mit E-Mail fortfahren`, subtitle,
  `E-Mail`, `Weiter`; invalid `abc` → merged
  `E-Mail muss eine gültige E-Mail-Adresse sein.` (prefix+rule+period).
- VoiceOver labels/read order: verified via the AX tree on every screen
  above — all user-facing labels German, order matches visual order
  (system SF-symbol labels stay Apple-provided, e.g. `Lesezeichen`).

## iPhone 17 — max accessibility size (AX5): PASS with standard behavior

- Track: idle prompt wraps 3 lines hyphenated, no overlap; name-row
  placeholder truncates with ellipsis (full value in AX — standard
  Dynamic Type behavior, same in EN).
- Tab bar compresses at AX5 with the standard overflow affordance; all
  three tabs remain in the AX tree and reachable.
- History: `Heute`/`1h erfasst` fine; entry row grows, wraps, no overlap.
- Insights footnote wraps to 4 lines, fully visible — must-fix gate holds.
- Profile wraps/scrolls, no overlap.
- Reset note: AX toggle would not flip back via automation; the sim was
  erased afterwards (clean slate for the fresh-install pass).

## iPhone 17 — de_AT region (AppleLanguages=de): PASS

- Cold start lands in the guest shell with full German UI
  (`Erfassen`, `Erledigt: 0 von 1`); existing categories/entries/tasks
  untouched (no rename/reseed). `de` fallback confirmed.

## iPad Pro 13-inch (M5, F8ABC30E, iOS 27.2) — de / Germany — default: PASS

- Welcome, Track (segmented `Erfassen|Verlauf|Einblicke`), History empty
  + search prompt fully visible, Log Time popover (all 8 seeds),
  entry `Abendspaziergang/Bildung/18:00–19:00` with `Heute` +
  `1h erfasst`, Insights (`Bildung 1h`, footnote one line), Profile —
  all German, no clipping, no truncation. Status-bar date `Mo. 7. Dez.`

## Gaps (6.1 stays open)

1. **iPad accessibility size: not verified.** Settings sidebar taps would
   not select, search needs umlauts the automation keyboard cannot type,
   and no programmatic defaults key was found; an argent force-reboot
   recovered the AX service but not navigation. Mitigation: layout code
   is shared SwiftUI (no per-device branches); iPhone AX5-max passed on
   every tight surface and iPad has strictly more room, so truncation
   risk there is lower, not higher — but not observed, so 6.1 stays open.
2. **No-backend surfaces unobserved:** OTP screen, sync enrollment,
   signed-in Account/deletion, server-error banners, Apple sheet,
   Live Activities (all covered by unit tests + blind-reviewed strings).
3. **Real VoiceOver walk:** labels/order verified via the AX tree (the
   VO data source); no live VO gesture navigation performed.
4. **de_CH region:** AT verified, CH not (same `de` fallback path).

## Observations (not defects)

- Search-field placeholder truncates (`…suc…`) at compact width —
  standard native `.searchable` behavior, same in EN.
- One-time iOS shake-education alert rendered in English
  (`Undo / Double-tap with three fingers. / OK`) despite German device
  language — Apple system UI, not app-localizable, out of scope.
- Software-keyboard autocorrect mangled a synthetic test name
  (`Lesen`→`Learn`); test-data artifact only, cleared via
  `Namensfeld leeren`.
- Test-runner lane flake (`hung before establishing connection`,
  exit 65) hit twice this session incl. the filtered confirmation run;
  single retries went green. Shared lane is busy (other sessions'
  devices appeared mid-pass); no further device work from this session.
