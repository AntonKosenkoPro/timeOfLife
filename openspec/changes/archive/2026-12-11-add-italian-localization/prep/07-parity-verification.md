# 07 — Parity verification report (mechanical, no Xcode)

> Method: `/private/var/folders/8c/pwh55jk140g1shxfnwm7zxf80000gn/T/opencode/it-parity-check.py`
> (transient; this file is the durable record). Read-only against the tree; no `xcodebuild`,
> no simulator, no network. Result: **31/31 checks PASSED** (2026-12-07, second run after fixes).

## Sources verified against (on-disk, this worktree)

- `ios/TimeOfLife/TimeOfLife/Localization/en.lproj/Localizable.strings` — 316 quoted entries.
- `ios/TimeOfLife/TimeOfLife/Localization/en.lproj/Localizable.stringsdict` — outer key
  `history.search.summary`, inner format key `%#@entries@ · %@`, branches
  `one` = `%d matching entry` (exactly integer 1), `other` = `%d matching entries`.

## What passed

1. **Key identity/order/count**: `04` carries IT-0001..IT-0318 in order, no gaps/dupes; the 316
   strings rows match `en.strings` keys exactly in file order.
2. **EN fidelity**: `04` EN column equals the unescaped on-disk value for all 316 keys
   (3 mismatches found on first run — curly `’` in IT-0017/IT-0025, em-dash + curly “ ” in
   IT-0190 — fixed to exact bytes before the passing run).
3. **Format identity/type**: per-key specifier sequences EN==IT under the `LocalizationTests`
   normalization (`%ds`→`%d`, in-order `%N$` stripped) — 0 drifts across all 316 + both plural
   branches. `%1$d/%2$d`, `%lld`, `%ds` preserved.
4. **stringsdict**: `03` candidate XML mirrors en structure (rule type `NSStringPluralRuleType`,
   value type `d`, outer format byte-identical); `04` IT-0317/IT-0318 source/candidate exact.
5. **Reviewer packet (`05`)**: ranges + singles cover all IDs 1..318; both plural forms present
   as IT-0317/IT-0318.
6. **Blind input (`06`)**: exactly the 318 opaque IDs, once each, no legacy labels; no dotted EN
   keys; no rationale/meta tokens (`register/rationale/glossary/infinitive/verdict/family/
   L10n/stringsdict/pilot/#241/#287/#302/source` — header reworded to pass); no EN source
   sentence leakage (word-boundary scan, technical tokens exempt).

## Punctuation convention found (recorded for the judge, see `05`)

- Shipped locales carry zero U+2019 and mirror curly “ ” only for the quoted placeholder
  (es/pt) or locale convention (ru « »). IT candidate uses ASCII `'` for elisions and curly
  “ ” in IT-0190 mirroring EN/es-419/pt-BR; caporali «%@» logged as the judge's alternative.

## Residual (NOT covered by this report)

- Semantic accuracy, register consistency, and per-key verdicts require families B (blind BT
  from `06`) + C (judge, calibrated on #241 blockers) — explicitly NOT run, no spend.
- Rendered fit (tight surfaces, accessibility sizes) requires shipment-time screenshots in
  `/tmp` — gated on the German pilot landing.
