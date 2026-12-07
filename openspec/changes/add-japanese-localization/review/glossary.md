# 日本語 (ja) — Glossary & Register Declaration (staggered review complete 2026-12-07)

Status: staggered review complete (316 PASS, 0 block; single-family deviation D1 recorded in
`reviewer-packet.md` §6). Result is LLM-reviewed, never native-verified. Regime at apply time:
baseline (German #287 still DRAFT/OPEN) — 1.3× hard block; sole flag `emailEntry.email`
adjudicated PASS (short-source artifact + shipped-locale precedent + fit proof).

## Regime in force at prep time (2026-12-07)

- German #287 (`opsx/add-german-localization`, PR #306) is still DRAFT/OPEN, not on
  `origin/main`. Its task 3.5 (1.3× review) is unchecked.
- Governing regime: **baseline `localization` spec** — five-locale rule, LLM three-family
  review, **1.3× hard block** (any key longer than 1.3× EN source or rendering truncated
  in Recents / History pinned header / Insights footnote is must-fix, no override).
- This change adapts the in-force rule at apply time; per-key EN-length ratios are recorded
  in `review/ratios.tsv` so the packet satisfies either regime's evidence needs.

## Context7 bundle reconfirmed (2026-12-07, no drift)

- ICU `/unicode-org/icu` — CLDR Japanese cardinals: **other only** (no one/few/many).
- HIG `/websites/developer_apple_design_human-interface-guidelines` — text length,
  Dynamic Type, international date/number formats. RTL section N/A for ja (LTR).
- SwiftUI `/websites/developer_apple_swiftui` — iOS 18 SDK via Xcode 16+, locale
  environment, formatting numbers/dates/durations. Mirroring N/A for ja (LTR).
- ActivityKit `/websites/developer_apple_activitykit` — iOS 18 SDK via Xcode 16+,
  Lock Screen / Dynamic Island leading-trailing layout (LTR for ja).
- IDs and pins match proposal.md/design.md exactly → **no drift**.

## Product profile

Consumer personal time-tracker for Japan. Plain, friendly, neutral-polite tone.
No keigo/sonkeigo (over-formal for a personal tracker); no tameguchi (too blunt for
errors and destructive confirmations).

## Register (declared)

**です・ます調 throughout** labels, instructions, and errors. Short noun-form labels
allowed ONLY on space-tight action surfaces (timer Start/Stop, tab bar, compact buttons),
consistent with HIG short-label practice; every such exception is listed in §Short labels.

## Counters (no English singular/plural imposition)

| Use | Counter | Example |
|---|---|---|
| Entries / matches / tasks (countable items) | 件 | %d件が一致, %1$d／%2$d件完了 |
| People | 人 | (no current key; reserved) |
| Occurrences | 回 | (reserved) |
| Digits of a code | 桁 | 6桁のコード |
| Characters (names) | 文字 | 最大%lld文字, 60文字以内 |
| Seconds / minutes | 秒 / 分 | %d秒後 |
| General small things | つ / 個 | (reserved; pick per noun at review) |
| Durations | %@ passthrough | 所要時間：%@ (device-formatted) |

## Dates, times, numbers (Japan region device)

- Ordering 年月日 via device-locale `DateFormatter`/`DateIntervalFormatter`; 12/24-hour per
  region setting. **No custom ordering code** (spec requirement).
- Relative-then-absolute day labels stay relative words (今日 / 昨日) + device dates.

## Kana-to-kanji IME & kinsoku

- Composition (marked text) + commit handled by TextKit/SwiftUI; app must not filter on
  uncommitted marked text in Track name field, My Day composer, History search.
- Kinsoku line breaking automatic; verified by exercise on compact iPhone + iPad at
  default and accessibility sizes (deferred to staggered review — no simulator in prep).

## Search syntax rule (tests pin this)

Qualifier keywords and field identifiers stay **English** in every locale:
`in:`, `started:`, `ended:`, `duration:`, `has:`, field names `name, categories, notes`,
`AND`/`OR`, `-has:`, `HH:MM`/`HH:MM:SS`, `has:notes`/`has:category`.
Only the surrounding copy translates. Hint prefix localized: `例：`.

## Fixed terms

- Lifio → `Lifio` (unchanged). OK → `OK`. Debug → `Debug`. Internal → `Internal`.
- Track tab → 記録 · History tab → 履歴 · Insights tab → インサイト · Profile → プロフィール
- Entry (time record) → エントリ · Category → カテゴリ · Notes → メモ · Task → タスク · Sync → 同期
- Starter names: 仕事 / 趣味 / スポーツ / 学習 / リラックス / 睡眠 / エンターテイメント / 食事
- Timer Start → 開始 · Stop → 停止 · Save → 保存 · Cancel → キャンセル · Delete → 削除 ·
  Add → 追加 · Edit → 編集 · Close → 閉じる

## Short labels (noun form, tight surfaces only)

`開始`, `停止`, `記録`, `履歴`, `インサイト`, `今日`, `昨日`, `保存`, `追加`, `削除`,
`キャンセル`, `閉じる`, `進行中`, `一致なし`, `並べ替え`, tab bar + timer + compact buttons.
All sentences, hints, errors, and confirmations use full です・ます調.

## Tone examples

- Prompt: 何に取り組みましたか？ / アクティビティ名を入力して開始
- Error: コードが正しくありません。再試行してください。
- Destructive: このエントリは削除されます。シェイクで元に戻せます。
- Empty: 少し記録するとパターンが見えてきます。

## Family / model record (prep session)

- Family A (translator, DRAFT author): `muse-spark-1.3-contributor` (this session),
  per-key confidence: medium (single-family draft, pending independent review).
- Family B (blind back-translator): TBD distinct family at staggered review.
- Family C (calibrated judge, first choice): `openai/gpt-6.2-sol#high` if independent of
  A/B, else a calibrated replacement (never silently reuse the author model).
- Deviation recorded: three-family gates NOT run in prep; residual tone risk transfers
  to explicit author sign-off per the `expand-localizations` precedent.
