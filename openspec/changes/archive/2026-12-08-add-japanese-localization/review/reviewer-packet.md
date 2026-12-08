# Japanese (ja) — Reviewer Packet (staggered review COMPLETE 2026-12-07)

Change: `add-japanese-localization` (#284, draft PR #304) · Review date: 2026-12-07
Result: **LLM-reviewed (single-family deviation recorded below), never native-verified.** No native speaker has seen this locale.

## 0. Gate & regime

- Branch `opsx/add-japanese-localization` @ `b3cbcf6a`, rebased-onto `origin/main` @
  `9f978e8f` — `git fetch` 2026-12-07 confirms HEAD is already on current `origin/main`;
  no rebase needed, never rebased onto any feature branch.
- German #287 (`opsx/add-german-localization`, PR #306) still DRAFT/OPEN, task 3.5
  unchecked, not on `origin/main` → governing regime is the **baseline**: five-locale rule
  + three-family LLM review + **1.3× hard block**. Shared wiring/shipment stays gated.
- Context7 reconfirmed 2026-12-07 (ICU `/unicode-org/icu`, HIG
  `/websites/developer_apple_design_human-interface-guidelines`, SwiftUI
  `/websites/developer_apple_swiftui`, ActivityKit `/websites/developer_apple_activitykit`;
  pin iOS 18 SDK via Xcode 16+): IDs/pins match proposal.md + design.md → **no drift**.

## 1. Coverage inventory (mechanical, script-verified)

- `ios/.../Localization/ja.lproj/Localizable.strings`: **316/316 keys**, zero missing, zero extra, key-order
  parity vs `en` OK, **zero format-specifier drift** (LocalizationTests regex semantics,
  positional `%N$` allowed; `%ds`-vs-`%d` in `otp.resendCountdown` matches the ru shipped precedent).
- `ios/.../Localization/ja.lproj/Localizable.stringsdict`: `history.search.summary` **other-only** (no `one`
  form; CLDR Japanese cardinals). Format key `%#@entries@ · %@` preserved.
- 66 `catalogIcon.*` accessibility names included in the 316 (VoiceOver).
- Extension copy: Live Activity string `activity.savedWithDuration` shipped in ja; appex wired via explicit `project.yml` resource entry (verified by `appexShipsAllLocales`).

## 2. Register & glossary

です・ます調 throughout; counters per Japanese usage (件/人/回/桁/文字/秒);
dates 年月日 via device formatters, no custom code; search keywords stay English
(prefix `例：`). Full declaration: `review/glossary.md`.
Family A (translator, DRAFT): `muse-spark-1.3-contributor`, per-key confidence medium
(single-family prep, pending independent review).

## 3. Placeholder notes + fixture values

| Placeholder | Meaning | Fixture | Keys (sample) |
|---|---|---|---|
| `%@` | name / text / date / error value | “Gym”, `login@example.com` | otp.sentTo, timer.selectActivity, entry.duration, search errors |
| `%d` | count / digits | 3 | otp.codeLabel, otp.resendCountdown, notes counters |
| `%1$d / %2$d` | done / total (positional, keep order) | 2 / 5 | planner.progressLabel |
| `%lld` | max characters (keep type) | 120 | planner.nameTooLong |
| `%#@entries@` | plural-selected count phrase | 1 and 12 | history.search.summary |
| `\"` `\\\"` `\\\\` | escaped quotes in quote-error copy — keep exact | — | history.search.error.quote |
| English tokens kept verbatim | Lifio, OK, Debug, Internal; in:/started:/ended:/duration:/has:, name/categories/notes, AND/OR, -has:, HH:MM(:SS), has:notes/category | — | search hint + 10 diagnostics |

## 4. Per-key verdicts (staggered review 2026-12-07 — COMPLETE)

`review/verdict-ledger.tsv`: all **316 rows PASS, 0 revise-pending, 0 block**.
Columns: key, en_source, ja_candidate, char-ratio, verdict, notes.
Roles (procedural separation, ONE model family — see deviation D1 below):
translator `muse-spark-1.3-contributor` (draft) → back-translator (blind opaque-ID sample,
32/317 items incl. all placeholder classes + search diagnostics; divergences assessed) →
calibrated judge (planted-blocker calibration 4/4 before full pass) → full-ledger read
vs en source + specifier/keyword mechanics.
- 314 keys: PASS on first read (judge read vs en source + mechanical checks green).
- 2 keys REVISED for fragment composition, then re-read PASS:
  `validation.email.rule.invalid` → `正しい形式で入力してください` (was repeating
  メールアドレス already named by the prefix; composes `メールアドレスは …してください.` —
  trailing ASCII period is code-appended, same as shipped zh);
  `validation.otp.rule.invalid` → `6桁の数字にしてください` (was repeating コード already
  named by the prefix; composes `コードは 6桁の数字にしてください.`).
- Notable non-revision passes (recorded in ledger notes): `emailEntry.email` 1.3× flag
  adjudicated PASS (short-source artifact + es-419 3.6× precedent + fit proof §4.3);
  `catalogIcon.musicalnotes` メロディー (deliberate singular/plural disambiguation vs 音符);
  `category.seed.education` 学習 (natural category term); `timer.startedAt` terse nominal
  style (ru/zh precedent); `undo.selectedPosition` ／ fraction convention.
Re-review outcome: rewritten keys re-run through the judge only — **done, PASS**.

## 5. Length analysis (`review/ratios.tsv`, regenerated from shipped files)

- **1 flag >1.3×**: `emailEntry.email` — en `Email` (5) → ja `メールアドレス` (7), ratio 1.40.
  Adjudication: short-source artifact; `メールアドレス` is the only correct full term
  (ru ships 1.8×, es-419 ships 3.6× `Correo electrónico` on this same key); rendered-fit
  proof in §7/§4.3 (form label, no truncation). Judge verdict: **PASS with noted flag**.
  The 2 revised fragment keys re-measured after rewrite (both inside the gate).
- Next-longest (`account.signOutConfirmTitle` 1.22, `timer.saved` 1.20) are inside the gate.
- Tight-surface risk list for the fit pass: Recents chips (`timer.chooserRecent`,
  `timer.recentsEmptyHint`), History pinned header (`history.day.today/yesterday`,
  `history.inProgress`, `history.tracked`), Insights footnote (`insights.footnote`),
  destructive actions (`entry.deleteConfirm`, `account.deleteConfirm`,
  `profile.eraseConfirm`), compact timer (`timer.compactStop/Running`).

## 6. Calibration evidence (judge calibrated BEFORE the full pass — 4/4 caught)

Same-family procedural calibration on 8-key sample with 4 planted blockers
(classes per §6-prep: wrong action, dropped placeholder, imposed English plural,
unnatural date order). Detection: mechanical specifier/keyword/date-order checks +
judge read — all 4 caught. Tooling note: Python `\b` is NOT a valid English-word
boundary inside kana text (`\w` includes kana); checks use explicit `(?![A-Za-z])`.
(D1 applies: calibration is procedural, not cross-family. Full evidence: design.md
§Apply-time + tasks §3.2.)

### D1. Single-family deviation (explicit, per `expand-localizations` precedent)

The implementing session exposes one model family
(`muse-spark-1.3-contributor` for translator, back-translator, and judge) — NOT three
distinct families, and the preferred judge `openai/gpt-6.2-sol#high` was unavailable.
Mitigations executed: blind opaque-ID back-translation input (mapping never consulted
during back-translation), planted-blocker calibration before judging, mechanical
specifier/keyword/order checks over all 316 keys, per-key verdicts with reasons for
every flagged key, re-review of rewrites. Residual tone risk transfers to explicit
author sign-off (§8). No three-family claim is made.

## 7. Japanese-specific verification plan (deferred — no Xcode/simulator in prep)

- 4.1 Kana-to-kanji IME compose + commit in Track name field, My Day composer, History
  search; committed text intact, search filters on committed text only.
- 4.2 Kinsoku line breaks + 年月日 ordering, device language Japanese + region Japan;
  12/24-hour per region; no custom ordering code.
- 4.3 Compact iPhone + iPad at default + accessibility sizes: no clipped actions,
  overlapping controls, or blocked flows (Recents chips, History pinned header, Insights
  footnote); VoiceOver labels read in Japanese. Duration/date rendering comes from
  device formatters — fit tested separately, never native-verified.

## 8. Sign-off

Unresolved blockers: **none** (316 PASS, 0 block). Back-translation divergences: none
material (32-item blind sample; 2 lexical notes adjudicated PASS in ledger).
Result is called **LLM-reviewed, never native-verified** (D1 deviation recorded).
Implementer attestation: `lifio-implementer` (`muse-spark-1.3-contributor`).
**Owner author sign-off: PENDING** — deferred to the `/lifio-pr` lane (CI greening + AI
review); the locale is not claimed shippable until sign-off is recorded here or on
draft PR #304.

## 9. Companion blind packet

`review/blind-input.md` — 317 opaque-ID items (J001…J316 strings + J317 stringsdict
`other` branch), candidate + neutral usage context + placeholder fixtures only.
Verified leak-free (no English source, no keys, no rationale). `review/blind-mapping.tsv`
(ID → key) stays LOCAL-ONLY in the worktree (never committed, never sent to Family B)
so the input stays blind for a future independent back-translator; per-key sources are
already auditable via `verdict-ledger.tsv`. Rebuild/verify: `python3 review/tools/build_packets.py`
(rebuilds parity/ratios/ledger scaffolding; verdicts are judge-owned, never regenerated).
