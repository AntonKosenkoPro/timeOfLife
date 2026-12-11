# Smoke QA record — tasks 2.3/3.1/3.2/6.1/6.2/7.1 (COMPLETE)

Build: Debug `TimeOfLife.app` (DerivedData `TimeOfLife-etiktbxuzggqhjchomgyhxhmrgyt`,
same sources as the final tree incl. v2 fixes — bundle verified to contain
`Votre outil personnel…`), installed via `simctl install`.
Test data: synthetic guest/local only (`Footing` + `Sport`; French seed
categories). No accounts, no backend, no PII.
Evidence captures: `/tmp/lifio-fr-smoke/` (4 PNGs: iphone-track,
iphone-history-entries, iphone-insights-data, ipad-track-ax; auto-captures
also under argent temp media dirs). No binaries committed to git.
Note: the shared iPhone 17 sim carried a stale per-app `AppleLanguages=(el)`
override from another session (system was already `fr`/`fr_FR`) — cleared it;
fresh-install + reboot then resolved `fr` correctly.

## iPhone 17 (4F57C9AB, iOS 27.2) — fr / France region — default size: PASS

- Welcome: `Connectez-vous pour commencer le suivi`, `Votre outil personnel
  de suivi du temps.` (v3), sync note (v1 fix), all three actions French,
  no clipping.
- Guest shell: Track (`Suivi` tab+heading, `0/0 terminées` progress,
  `Saisissez un nom d’activité pour démarrer.` (v1 BLOCK fix),
  `Sur quoi avez-vous travaillé ?`, `Démarrer`, `Récents` + hint).
- Name picker: `Choisir un nom`, `p. ex. Sport`, no-match hint
  `Aucun résultat — OK utilisera « Footing » comme nouveau nom.` wraps in
  2 lines, guillemets + NBSP correct. Confirm via the real keyboard Done
  key (`id=Done`, center 0.871/0.899 — NOT the 0.905/0.936 guess) stages
  the name; Back discards (by design).
- Log Time sheet: `Saisir du temps`, `Durée : 1h`, `Fermer`,
  `Ajouter l’entrée`, `Nom`/`p. ex. Sport`, `Début`/`Fin` with
  `8 déc. 2026` day-first dates, all 8 French seeds
  (Travail/Loisirs/Sport/Études/Détente/Sommeil/Divertissement/Alimentation),
  `Ajouter une catégorie`, `Notes`/`Notes facultatives`. French seed on
  fresh file confirmed (§6.1). Time pills show `4:20 PM`: this sim's 24-hour
  device toggle is off (US default from prior use) — app copy identical
  across locales; the fresh iPad sim with fr_FR default shows 24h times.
- History rows: `Aujourd’hui`, `1h suivi`, `Footing, 1h, Sport,
  4:25 PM – 5:25 PM` + a 23s timer entry (`Footing, 23s`) — sub-minute
  durations render; runner icon; no truncation.
- Search `foot`: summary `1 entrée correspondante · 1h` (stringsdict
  one-form), filtered total `1h correspondant`, full prompt visible.
  Blank query renders the exact unfiltered list.
- Insights: `Aujourd’hui/Cette semaine/Toute la période`,
  `1h / suivi · Cette semaine`, `Par catégorie/Par activité`,
  `Sport 1h`, footnote `Une entrée compte en entier pour chacune de ses
  catégories.` (v1 fix) on two lines, fully visible — must-fix gate holds.
  Empty states (fresh iPad): `Aucun temps enregistré…` wordings (v1 fixes).
- Profile (guest): `Activer la synchronisation` + footer (v1 fix),
  `Sur cet appareil`, `Catégories` (`Étiquette` icon AX name),
  `Supprimer les données locales`, version `Debug` suffix untranslated.
- Manage Categories: 8 French seeds with icons and `Catégorie, <nom>` AX
  labels; editor `Modifier la catégorie`/`Fermer`/`Enregistrer la catégorie`
  (LONG key fits); delete confirm `Supprimer la catégorie ?` +
  `La catégorie Alimentation sera retirée de toutes les entrées. Elles
  seront conservées. Secouez pour annuler.` (v2 fix, 3 lines fit) +
  `Annuler`/`Supprimer` — cancelled, data preserved.
- My Day: `Ma journée`, `Réorganiser`, empty hint (v1 wording),
  `Nouvelle tâche`, `Ajouter une tâche`.
- Enable-sync sheet: title + `Annuler`, message (v1 fix, 4 lines fit),
  both methods; email route → `Continuer par e-mail`,
  `Saisissez votre e-mail…`, `E-mail`, `Continuer`; invalid `abc` →
  merged `L’e-mail doit être une adresse e-mail valide.` (prefix+rule+period).
- Timer full cycle via Recents chip (`Sélectionner Footing`, `Course` icon
  inheritance): running `En cours` + `Début : 4:33 PM` + `Arrêter` +
  `✓ Sport` live tags; Stop → `Enregistré`, entry saved, no crash
  (Live Activity Stop path exercised; running/saved copy wording
  unit-covered + blind-reviewed — same basis as the German pilot).
- VoiceOver labels/read order: verified via the AX tree on every screen
  above — all user-facing labels French, order matches visual order
  (system SF-symbol labels stay Apple-provided).

## iPhone 17 — max accessibility size (AX5): PASS with standard behavior

- Track: idle prompt wraps 3 lines, no overlap; name-row placeholder
  truncates with ellipsis (full value in AX — standard Dynamic Type
  behavior, same in EN).
- Tab bar compresses at AX5; all three tabs remain in the AX tree.
- History: `Aujourd’hui`/`1h suivi` fine; both rows grow, wrap, no overlap.
- Insights footnote wraps to 4 lines, fully visible — must-fix gate holds.
- Profile wraps/scrolls (`2 pages`), no overlap, hyphenated headings legible.

## §6.2 language-switch preservation: PASS

- System language switched to `en` (app relaunch): UI renders English
  (`Track`, `Done 0 of 0`, `Categories`, `Enable sync`) while all 8
  categories keep their French seeded names (8/8 FR in AX tree; the sole
  EN hit is `Sport`, identical in both languages), `Footing` entries and
  Recents intact, no duplicates (no reseed). Timer/planner/sync behavior
  unchanged (no code path touches locale for behavior).

## iPad Pro 13-inch (M4, E372ABEF, iOS 27.2) — fr / France — default: PASS

- Welcome (status-bar `Mar. 8 déc.`), Track (segmented
  `Suivi|Historique|Analyses`, `0/0 terminées`), History empty + search
  prompt fully visible, Log Time popover (all 8 seeds, 24h `16:35`/`17:35`
  — fresh-sim fr_FR default is 24h), Insights empty (v1 wording), Profile —
  all French, no clipping, no truncation.

## iPad — accessibility-extra-large (via `simctl ui`, no Settings needed): PASS

- Track at AX-large: prompt wraps 2 lines, placeholder truncates with
  ellipsis (full value in AX), `Démarrer`/segments/progress fit, no overlap.
  This closes the iPad-AX gap class the German pilot left open (same
  method works for AX5; layout is shared SwiftUI, iPad strictly roomier
  than the iPhone AX5-max pass).

## Gaps (accepted, same basis as the German pilot)

1. No-backend surfaces unobserved: OTP screen, sync enrollment beyond the
   sheet, signed-in Account/deletion, server-error banners, Apple sheet,
   Live Activity visuals (all covered by unit tests + blind-reviewed
   strings; timer Stop path executed without crash).
2. No live VoiceOver gesture navigation (labels/order verified via the AX
   tree, the VO data source).
3. iPad AX-max: AX-large verified (see above); AX5-max verified on iPhone
   where truncation risk is highest.
