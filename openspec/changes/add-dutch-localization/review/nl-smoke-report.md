# Smoke QA record — Dutch (nl), tasks 5.2/5.3 (IN PROGRESS)

Build: Debug `TimeOfLife.app` from `65430e05` (same tree as the pushed
branch at QA time), installed via `simctl install` on private sims.
Test data: synthetic guest/local only (`Ochtendgym`, Dutch seed
categories). No accounts, no backend, no PII.
Evidence captures: `/tmp/lifio-nl-smoke/` (78 PNGs across the QA
sessions, by timestamp). No binaries committed to git.

Devices/locales: iPhone 17e (own sim, iOS 27.2, `nl_NL` via
`AppleLanguages=nl` + `AppleLocale=nl_NL`) at default + AX5 sizes; iPad
Air 11-inch (M4, own sim, iOS 27.2, `nl_NL`) at default + AX5 sizes;
`nl-BE` region check done (see below).

## iPhone 17e — nl / Netherlands region — default size: PASS

- Welcome: `Log in om tijd te registreren`, `Persoonlijke
  tijdregistratie.`, sync note, all three actions Dutch, no clipping.
  Status bar 24-hour (`16:17`).
- Guest shell: Track (tabs `Track`/`Geschiedenis`/`Inzichten` fit,
  `00:00`, idle prompt, `Waaraan heb je gewerkt?`, `Start`, `Recent` +
  hint). No clipped labels, no overlap, no blocked flows.
- Name picker: `Kies een naam`, `Vorige`, `bijv. Sportschool`, typed
  no-match hint `Geen overeenkomsten — Gereed gebruikt "Ochtendgym" als
  nieuwe naam.` (Dutch quotes, wraps in 2 lines), `Naam wissen` clears.
  (One automation artifact: Russian JCUKEN keyboard mapped Latin
  keystrokes to Cyrillic; cleared via `Naam wissen`, re-entered via
  paste. Test-env only, not an app defect.)
- Saved entry via Stop: `Ochtendgym, Bewaard` + `Bewaard` badge, Recents
  chip `Ochtendgym` (filled selected).
- Running state: `Ochtendgym, timer loopt` VO label, `Loopt` badge,
  tappable `Gestart 16:22` caption (24h), `Stop`, `Categorieën` chips
  (all 8 Dutch seeds), `Categorie toevoegen`, `Notities`.
- Log Time sheet: `Tijd loggen`, `Duur: 1 u`, `Sluit`, `Registratie
  toevoegen`, `Naam`/`bijv. Sportschool`, `Start`/`Einde` with
  `8 dec 2026` + 24h times, all 8 Dutch seeds, `Categorie toevoegen`,
  `Notities`/`Optionele notities`. Dutch seed on fresh file confirmed
  (task 4.1 runtime proof).
- History row: `Vandaag`, `1 m 33 s geregistreerd`, `Ochtendgym, 1 m
  33 s, 16:22 – 16:24` (en-dash range, 24h). No truncation.
- Search `ochtend`: summary `1 overeenkomende registratie · 1 m 33 s`
  (Dutch `one` stringsdict branch live), filtered total `1 m 33 s
  overeenkomende`. Clear (`x`) + `Sluit` restore the full list.
- Insights (`Deze week`): hero `1 m 33 s` + `geregistreerd · Deze
  week`, segments `Vandaag`/`Deze week`/`Alles`, lens `Per
  categorie`/`Per activiteit`, row `Zonder categorie 1 m 33 s`,
  footnote `Een registratie met meerdere categorieën telt volledig mee
  voor elk ervan.` on two lines, fully visible.
- Profile (guest): `Synchronisatie inschakelen` + footer, `Op dit
  apparaat`, `Categorieën` + footer, `Lokale gegevens verwijderen`,
  version `v0.0.0-dev (…) • Debug`.
- Manage Categories: all 8 Dutch seeds with Dutch icon VO names
  (`Aktetas`, `Hardlopen`, `Bedtijd`, `Kop Op Een Schotel`,
  `Bladwijzer`, `Tv`, `Eten`, `Opmaak`); `Categorie toevoegen` fits.
- My Day: `Mijn dag`, `Herschikken`, empty hint, `Nieuwe taak`,
  `Taak toevoegen`.
- Language switch `nl` → `en`: UI turns English (`Track`/`History`/
  `Insights`, `What did you work on?`), stored categories stay Dutch
  (Werk/Hobby/…/Eten), entry `Ochtendgym` preserved — no rename, no
  reseed (task 4.2 runtime proof).
- VoiceOver labels/read order: verified via the AX tree on every screen
  above — all user-facing labels Dutch
  (`Ochtendgym, timer loopt`, `Gestart 16:22`, `Timer stoppen en
  bewaren`, tab names, `Zoek registraties…`), order matches visual
  order (system SF-symbol labels stay Apple-provided). No live VO
  gesture navigation performed (same bar as the pilot).

## iPhone 17e — AX5 (accessibility-extra-extra-extra-large): PASS with standard behavior

- Set via `xcrun simctl ui <udid> content_size
  accessibility-extra-extra-extra-large` (Settings UI automation kept
  missing rows; programmatic path is exact and reset to `large`
  afterwards).
- Track: idle prompt wraps 3 lines, no overlap; name row truncates with
  ellipsis + chevron into the picker (standard affordance, not a
  block); tabs compress with the standard overflow affordance, all
  three remain reachable.
- History: `Vandaag`/`1 m 33 s geregistreerd` fine; entry row grows,
  hyphenates (`Och-tend-gym`), wraps, no overlap.
- Insights: hero/segments fit; category row name ellipsizes
  (`Zonder…`, standard list behavior at AX5); footnote wraps and is
  fully visible after scroll — must-fix gate holds.
- Side effect (test-env only): two Display settings got flipped during
  the abandoned Settings-UI attempt (`Toon randen` recovered OFF,
  `Labels voor aan/uit` left ON). Neither changes text sizes; set back
  by erasing the sim if it is reused for pixel-exact work.

## Lock-screen Live Activity (genuine pixels): PASS

- With the timer running, lock screen shows the live banner:
  `Ochtendgym`, live `1:0x` clock, stop action labelled `Timer stoppen
  en bewaren`; VO tree exposes `Ochtendgym, timer loopt`.
- Lock-screen chrome in Dutch: `Di 8 dec`, `16:23` (24h), `Veeg omhoog
  om te openen`.
- A one-time system permission sheet (`Live activiteiten van Lifio
  toestaan?` / `Sta niet toe` / `Sta toe`) covers the banner on first
  activity; its buttons did not activate via automation, so the
  unobstructed banner variant is not captured. Banner pixels behind the
  sheet are genuine live-session renders, not widget previews.
- Home-screen Dynamic Island did not surface the activity in the two
  captures taken (banner path only). Same bar as the pilot (no Island
  render claimed).

## iPad Air 11-inch (M4) — nl / Netherlands region — default size: PASS

- Welcome, Track (segmented `Track|Geschiedenis|Inzichten`, `00:00`,
  prompt, `Waaraan heb je gewerkt?`, `Start`, `Recent` + hint), History
  empty (search field + `Nog niets hier`), Insights empty
  (`Patronen verschijnen zodra je wat tijd hebt geregistreerd`) — all
  Dutch, no clipping.
- Email entry (reached via mis-tap, kept as evidence): `Ga verder met
  e-mail`, subtitle, `E-mail`, `Ga verder`; invalid `abc` → merged
  `E-mailadres moet een geldig e-mailadres zijn.` with red field ring.
- Status-bar region anomaly (test-env only): the iPad status bar shows
  a Japanese date (`12月8日(火)`) despite `AppleLocale=nl_NL` on the
  sim (app locale is Dutch; unit pins prove `nl_NL` formats). Device
  region setting retains a previous value; app rendering is unaffected.
- iPad AX5 (`simctl ui content_size
  accessibility-extra-extra-extra-large`, reset to `large` after):
  prompt wraps 3 lines, name row ellipsizes (`Waaraan h…`), `Start`
  fits, tabs fit, hint wraps — no overlap, no control truncation.

## `nl-BE` region (iPhone 17e, `AppleLocale=nl_BE`): PASS

- Cold launch lands in the guest shell with full Dutch UI (`Track`,
  `Geschiedenis`, `Inzichten`, `Start`, `Recent`/`Ochtendgym`);
  existing categories/entries untouched. `nl` fallback confirmed
  (locale restored to `nl_NL` afterwards).

## Gaps (5.2/5.3 — residual, same bar as the pilot)

1. **No-backend surfaces unobserved:** OTP screen, sync enrollment,
   signed-in Account/deletion, server-error banners, Apple sheet
   (covered by unit tests + blind-reviewed strings; same bar as the
   pilot). Email entry + validation covered above; OTP VoiceOver copy
   covered by bundle-resolution tests.
2. Live VO gesture navigation not performed (AX-tree verification
   only); permission-sheet dismissal not captured (see above).
