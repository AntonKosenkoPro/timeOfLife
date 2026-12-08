# Korean localization — glossary + review record (`add-korean-localization`)

Review result class: **LLM-reviewed, never native-verified**.

## 1. Product profile

- Locale: `ko` (BCP-47, no script/region subtag). QA pins the **South Korea
  region** (`ko_KR`): 12-hour clock with 오전/오후 markers, year-first dates
  (`2026. 12. 7.`), CLDR `ko` plurals (`other` only).
- Fallback: `ko-KR` preference resolves to `ko` (pinned by
  `koreaRegionFallsBackToKorean`); unsupported languages fall back per existing
  behavior, unchanged.
- Seed set (Seoul-anchored, generic): 업무/취미/운동/학습/휴식/수면/여가/음식 —
  new guest/account datasets only; language switches rename/reseed nothing
  (pinned by `koreanSeedThenEnglishIsNoop`).

## 2. Register: 해요체 (polite informal), applied everywhere

Consumer tracker with a warm peer-like voice (`오늘의 기록을 적어보세요...`,
`무엇을 하셨나요?`); 합니다체 would clash with that tone, 반말 would be rude.
Declared once here, no per-screen exceptions:

- Buttons/labels: noun-style or `-하기` (`계속하기`, `저장`, `추가`, `삭제`, `취소`, `닫기`).
- Instructions/requests: `-하세요` (`입력하세요`, `확인하세요`, `시도하세요`).
- Polite announcement: `-됩니다` (`표시됩니다`, `유지됩니다`, `완료됩니다`).
- Errors: neutral polite, no blame (`~하지 못했습니다. 다시 시도하세요.`).
- Placeholders: warm but polite (`무엇을 하셨나요?`, `예: 헬스`).
- Accessibility: full sentences with `-하세요` / `-됩니다`, no clipped verbs.

## 3. Orthography + typography

- Counters: `%d개`, `%1$d/%2$d`, `%d/2000`, `%lld자`, `6자리`, `60자`; number+unit
  with no space for 개/자/자리; `•` separators keep spaces (`%@ • %d/2000`).
- Glue: `%@ 전` (sync age), `%@에 시작` (timer caption), `메모:` (colon, no
  preceding space), `오늘 할 일`, `선택됨, %1$d / %2$d`.
- Ellipsis `…` (single char); `–` en-dash in the search-time range surface kept
  from source where present.
- Quotes: Korean double quotes `“...”` for cited terms in search diagnostics;
  ASCII `"` kept ONLY inside `history.search.error.quote` where the syntax
  itself is ASCII.
- Search qualifier keywords, field identifiers, units, and date/number syntax
  stay **English** (`in:`, `started:`, `AND/OR`, `-has:`, `HH:MM`, `d/h/m/s`) —
  pinned by `LocalizationTests`. Hint prefix localized as `예: `.
- Loanwords kept deliberately (match feature tone): 인사이트, 카테고리, 타이머,
  테디베어, 하트. Brand `Lifio`, `Apple`, `iOS`, `Debug`/`Internal` stay English.

## 4. Machine verification (pre-judge, this tree)

- Key parity: 316/316 `ko` vs `en` (key-set equal to all six shipped locales).
- Empty/echo: 0. EN-identical non-allowlist: 0 (allowlist: `Lifio`, `%d/2000`,
  `%@ • %d/2000`, `Debug`, `Internal`).
- Format identity/type multiset (pilot order-independent rule): 316/316 match.
- Over-1.3x length flags (review flag only, never a release gate): 0.
- stringsdict: `other`-only, `%d개의 일치 항목`, format key unchanged.

## 5. Blind back-translation (family B, separate session)

- Input: `review/bt-packet-ko.md` (316 rows, opaque IDs K001–K316, candidate +
  neutral area context only — no EN source, no rationale).
- Output: `review/bt-output-ko.md` (316 rows, no gaps).
- Model: opencode general subagent, session `ses_daa290ae` (muse-spark family).
  Blind-worker notes: K034/K035 (book/도서 distinction), K078/K079 + K148/K157/K159 +
  K211/K212 (identical candidates repeated across keys), K117 (spacing-only candidate),
  K306/K310 fragments, K307/K308/K311 subject-less fragments — all resolved by the judge.

## 6. Adjudication (family C judge)

- Input: `review/judge-packet-ko.md` (source + candidate + back-translation +
  context + length ratios, built by `review/build_judge_packet.py`).
- Calibration: pilot-calibrated judge procedure inherited from the German pilot
  (Arabic/Japanese seeded blockers caught there); this judge session ran the same
  BLOCK criteria (wrong action, broken placeholder identity/type, plural/bidi/quote
  defects, register violation) directly on the ko packet.
- Verdicts (`review/judge-verdicts-ko.txt`): **316 PASS / 0 REVISE / 0 BLOCK**.
- Re-review (`review/judge-packet-ko-rereview.md` → `review/judge-verdicts-ko-rereview.txt`,
  independent session, 24 highest-risk rows by length ratio + structural keys):
  **23 CONFIRM / 1 OVERRIDE** — K117 (`common.and`): ` 및 ` → `및`; all other
  locales ship the bare word and `AuthValidator.joinFragments` composes
  `"\(head) \(and) \(last)"`, so baked-in spaces double up. Fix applied verbatim
  to `ko.lproj/Localizable.strings`; no other change needed (fix is whitespace-only,
  format multisets unaffected, RESOLVE/validation tests re-run green after).
- Models (translator → blind → reviewer → re-reviewer): prep candidate (orchestrator-side
  prep sessions, exact model unrecorded) → `ses_daa290ae` → `ses_daa282b50ffe` →
  `ses_daa26b92` (opencode subagents, muse-spark family). Deviation recorded: the three
  review roles ran in separate information-isolated sessions (blindness enforced) but
  within one model family, not three distinct families — independence here is by
  information isolation, the load-bearing property for catching translation error.
- Unresolved blockers: **none**.
- Result class: **LLM-reviewed, never native-verified**.

## 7. Register/politeness + Hangul verification (task 6.x, device-verified)

- Politeness sweep: consistent 해요체 confirmed by judge + re-review
  (noun-style buttons, -하세요/-됩니다, no 반말/합니다체); one fix (K117 `및`).
- Hangul IME on iPhone 16e (ko 2-bul software keyboard): jamo taps compose
  ㅎ→하→한, 한ㄱ→한가→한강; `완료`/`검색` commit; `삭제` deletes 한→하→ㅎ→empty
  (jamo-level); verified in Track name picker and History search (My Day composer
  shares the control). Wrapping correct; full AX labels Korean.
- Counters/spacing/unit text: `%d개`, `%1$d/%2$d`, `%d/2000`, `%lld자`, `6자리`,
  `%@ 전`, `메모:` — verified in UI + tests.
- 12/24-hour display under `ko_KR`: 12h default pinned by `koreaRegionDateTime`
  and live (`오후 4:25 – 오후 5:25`); 24h forced via `AppleICUForce24HourTime`
  renders `16:25 – 17:25` (system-driven, no app logic).
