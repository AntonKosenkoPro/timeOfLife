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
- Output v1: `review/bt-output-ko.md` (316 rows, no gaps).
- Model v1: opencode general subagent, session `ses_daa290ae` (muse-spark family).
  Blind-worker notes: K034/K035 (book/도서 distinction), K078/K079 + K148/K157/K159 +
  K211/K212 (identical candidates repeated across keys), K117 (spacing-only candidate),
  K306/K310 fragments, K307/K308/K311 subject-less fragments — all resolved by the judge.
- Output v2 (three-family redo): `review/bt-output-ko-v2-deepseek.md` (316 rows,
  K001–K316 exactly once, 0 placeholder/technical-token drops, verified by the worker).
  Model v2: nested subagent session `ses_da884a279ffeQYDU4GdCjlbsjJ`
  (`opencode-go/deepseek-v4.1-flash#max`, family B). v1 file kept untouched.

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
  prep sessions, exact model unrecorded) → v1 `ses_daa290ae` → `ses_daa282b50ffe` →
  `ses_daa26b92` (opencode subagents, muse-spark family). Deviation recorded for v1: the
  three review roles ran in separate information-isolated sessions (blindness enforced) but
  within one model family, not three distinct families — independence there was by
  information isolation, the load-bearing property for catching translation error.
- v2 three-family redo (2026-12-09, this section + §8): blind family B
  `opencode-go/deepseek-v4.1-flash#max` (`ses_da884a279ffeQYDU4GdCjlbsjJ`), judge +
  re-review family C `openai/gpt-6.2-sol#medium` (`ses_da8821178ffeU4zcXQHWibSi6M`,
  `ses_da87f23efffe4xnf4fOIYmQypz`; instructed ID `openai/sol-6.2#medium` does not exist
  in the models catalog — `openai/gpt-6.2-sol#medium` is the matching Family C model).
  With v2, three independent families now cover the review (A muse-spark prep/v1 review,
  B deepseek blind, C openai adjudication): the v1 single-family deviation is **closed**.
- v2 verdicts (`review/judge-verdicts-ko-v2.txt`, packet `review/judge-packet-ko-v2.md`
  built from current `ko.lproj` candidates incl. K117 `및` fix + v2 back-translation):
  **298 PASS / 13 REVISE / 5 BLOCK**. All 18 fixes applied verbatim to
  `ko.lproj/Localizable.strings` (byte-verified against the verdict file, 0 mismatches;
  placeholder identity/type holds on every fix):
  K008 + K016 (account-deletion strings now name Lifio-account deletion explicitly),
  K079 (`여러 음표`, disambiguates plural icon — precedent: book `책` vs books `도서`),
  K081 (`동물 발자국`), K120 (category-tag untag wording + `흔들면`), K133 (`소요 시간`),
  K135 (`…보다 늦어야 합니다`), K139 (`메모 입력(선택 사항)`), K141 (natural Apple-login
  phrasing), K162 (`처리 대기 중` pending wording), K175 + K180 (search-error phrasing,
  tech tokens kept English), K195 (names the entry's full time), K208 (`붙일`),
  K214 (identifies the “완료” control), K217 (`…` single-char ellipsis per §3),
  K220 (`확인할까요?` 해요체 fix), K223 (`편집하세요` AX-instruction fix).
- v2 re-review (`review/judge-packet-ko-v2-rereview.md` →
  `review/judge-verdicts-ko-v2-rereview.txt`: 18 fixed rows + 12 highest-risk by length
  ratio, fresh family-C session): **27 CONFIRM / 3 OVERRIDE**. Overrides K175
  (`“%@”의 소요 시간…`, duration *of* the expression) and K214 (particle-free
  `새 이름이 다음과 같이 설정됩니다: “%@”`) applied verbatim. Override K217
  (`일기장아, 오늘은…`) **declined with rationale**: the v2 judge deliberately endorsed the
  warm-instruction rendering (`오늘의 기록을 적어 보세요…`) consistent with the declared
  placeholder voice (§2, cf. `무엇을 하셨나요?`); the literal diary-vocative would be a
  one-off addressee shift, and no BLOCK criterion (meaning/placeholder/register) is
  violated by the shipped string — both readings recorded here.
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

## 8. Model provenance (v2 three-family redo, 2026-12-09)

| Role | Model ID (exact) | Session | Output |
| --- | --- | --- | --- |
| Blind back-translation (family B) | `opencode-go/deepseek-v4.1-flash#max` | `ses_da884a279ffeQYDU4GdCjlbsjJ` | `review/bt-output-ko-v2-deepseek.md` (316 rows) |
| Adjudication judge (family C) | `openai/gpt-6.2-sol#medium` | `ses_da8821178ffeU4zcXQHWibSi6M` | `review/judge-verdicts-ko-v2.txt` (298/13/5) |
| Re-reviewer (family C, fresh session) | `openai/gpt-6.2-sol#medium` | `ses_da87f23efffe4xnf4fOIYmQypz` | `review/judge-verdicts-ko-v2-rereview.txt` (27 CONFIRM / 3 OVERRIDE) |

Family A = muse-spark prep + v1 review sessions (see §6 v1 note). All role work ran in
nested information-isolated subagent sessions (blind worker saw candidate + neutral
context only; judge saw the v2 packet only; re-reviewer saw the re-review packet only).
Result class unchanged: **LLM-reviewed, never native-verified**.
