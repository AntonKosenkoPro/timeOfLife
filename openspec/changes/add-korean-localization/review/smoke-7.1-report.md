# Smoke QA record — task 7.1 (iPhone 16e + iPad Pro 13-inch, ko/Korea region)

Build: Debug `TimeOfLife.app` from DerivedData `TimeOfLife-ezufpcebddxiobcuvlynclalbyvq`
(same sources as the green full-suite run), installed via `simctl install`.
Test data: synthetic guest/local only (`한강 런닝` + 1h manual entry, Korean seed
categories). No accounts, no backend, no PII.
Evidence captures: `/tmp/lifio-ko-smoke/raw/` (auto-captured PNGs, by timestamp).
No binaries committed to git.

## iPhone 16e (64E628DD, iOS 27.2) — ko / South Korea region — default size: PASS

- Welcome (fresh sim after erase): `기록을 시작하려면 로그인하세요`, `Lifio`,
  `개인 시간 기록 앱.`, `Apple로 로그인`, `이메일로 계속하기`, `계정 없이 계속하기`,
  `계정은 기기 간 동기화에만 필요합니다.` — all Korean, no clipping.
- Guest Track: `기록` + `0/0` progress (`0개 중 0개 완료` in AX), idle prompt,
  `무엇을 하셨나요?`, `시작`, `최근` + `기록한 활동이 여기에 표시됩니다.`.
  Segmented/tab labels `기록/내역/인사이트` fit.
- Fresh guest seeding (5.1, device proof): first guest DB under ko seeds
  업무/취미/운동/학습/휴식/수면/여가/음식 (verified in sqlite).
- Invariance (5.2, device proof): a pre-existing guest DB seeded with German
  names (leftover from a sibling session's sim, Dec 7) kept every German name
  byte-identical under the ko UI — no rename, no reseed, no rewrite.
- Hangul IME (6.2): Korean 2-bul software keyboard (added via `AppleKeyboards`
  defaults); jamo taps compose 한ㄱ→한가→한강 in Track name picker, My Day
  composer path opened, and History search; `완료`/`검색` commit; `삭제` deletes
  한→하→ㅎ→empty (jamo-level, iOS behavior); wrapping correct everywhere.
- Running timer: `한강, 타이머 실행 중`, `오후 4:18에 시작` (12h 오후 marker),
  `중지`, `메모/선택 메모`, `카테고리, 운동` chips with Korean icon names.
- 12/24h: default 12h (`오후 4:25 – 오후 5:25`); with `AppleICUForce24HourTime=YES`
  the same surfaces render `16:25 – 17:25` (region-appropriate, system-driven).
- History populated: `오늘`, `1시간 기록됨`, row `한강 런닝/운동/1시간/
  오후 4:25 – 오후 5:25` — no clipping. Search `한강`: summary
  `1개의 일치 항목 · 1시간` (other-only stringsdict live), `1시간 일치` total,
  match highlight, `취소`/clear — all Korean, nothing truncated.
- Insights populated: `오늘/이번 주/전체 기간`, hero `1시간`, `기록됨 · 이번 주`,
  `카테고리별/활동별`, `운동 1시간` + bar, footnote
  `여러 카테고리가 있는 기록은 각 카테고리에 전체가 집계됩니다.` on one line.
- My Day: `오늘 할 일`, `아직 할 일이 없습니다. 아래에서 추가하세요.`,
  `할 일 추가하기` composer. (Task creation not completed; composer IME is the
  same control as the verified picker/search fields.)
- Log Time: `시간 기록`, `기간: 1시간`, `이름/예: 헬스`, `시작/종료`,
  `2026. 12. 8.` + `오후 4:25/오후 5:25`, all 8 Korean seed chips,
  `카테고리 추가`, `메모/선택 메모`.
- Profile (guest): `프로필`, `동기화 켜기` + footer, `이 기기`, `카테고리` +
  footer, `로컬 데이터 삭제`, version `v0.0.0-dev (?) • Debug` (Debug untranslated).
- Categories: all 8 Korean seeds with icons, no clipping.
- Category editor: `카테고리 편집`, `이름/업무`, `아이콘` grid, `카테고리 삭제`;
  delete confirm `카테고리를 삭제할까요?` + `업무 이(가) 모든 기록에서
  해제됩니다. 기록은 유지됩니다. 흔들어서 실행 취소할 수 있습니다.` +
  `취소/삭제` — cancelled, no data loss.
- VoiceOver labels/order: verified via the AX tree on every screen above — all
  user-facing labels Korean (`탭 막대`, `시작하려면 활동 이름을 입력하세요`,
  `카테고리, 운동`, icon names `아이콘, 서류 가방` etc.); order matches visual
  order. (System keyboard/QuickType strings stay Apple-provided, as in EN.)
- No English fallback or raw keys on any surface. Build, devices, locales recorded.

## iPhone 16e — max accessibility size (AX5, via `simctl ui content_size`): PASS

- Track: idle prompt wraps 2 lines, name-row placeholder truncates with ellipsis
  (full value in AX — standard Dynamic Type behavior, same in EN), `시작` fits,
  Recents chip visible, tab bar intact — no overlap, no blocked flow.
- History: search field fits; `오늘` + `1시간 기록됨` fit; entry row wraps
  (name 2 lines, category + timeframe wrap) — all visible, no overlap.
- Insights: period/lens switches fit; hero + `운동 1시간` + bar fit; footnote
  wraps to 4 lines, fully visible — must-fix gate holds.
- Content size reset to `large` afterwards.

## iPad Pro 13-inch (M4, E372ABEF, iOS 27.2) — ko / default + AX: PASS

- Guest Track (segmented `기록/내역/인사이트`), History empty + search prompt,
  Insights empty, Profile (full rows + Debug version) — all Korean, no clipping,
  no truncation. System region on this sim is FR (status bar `Mardi 8 décembre`);
  app language is ko — region-independent copy verified.
- iPad AX max (same `simctl` lever): Track prompt wraps 2 lines, name row
  truncates with ellipsis, `시작` fits, Recents hint wraps — no overlap, no
  blocked flow. (The pilot's iPad-AX gap is closed for ko: the headless
  `simctl ui content_size` lever works where Settings-app automation did not.)
- Content size reset to `large` afterwards.

## Gaps

1. **No-backend surfaces unobserved:** OTP screen, sync enrollment, signed-in
   Account/deletion, server-error banners, Apple sheet beyond the system alert
   (all covered by unit tests + blind-reviewed strings).
2. **Live Activities rendering:** strings unit-covered (`timer.*` ko values in
   bundle); no island/lock-screen pixels captured.
3. **Live VoiceOver gesture walk:** labels/order verified via the AX tree (the VO
   data source); no live VO gesture navigation performed (same as pilot).
4. **My Day task creation:** empty state verified; creation flow not completed
   (composer IME shares the verified text-field machinery).

## Observations

- A sibling session's leftover guest DB (German seeds, Dec 7) on the shared-16e
  naming turned into the 5.2 invariance proof: ko UI never touched it.
- `simctl ui content_size` works headless for AX passes; the Settings-app switch
  and `ApplePreferredContentSizeCategoryName` defaults do not take effect on
  Simulator (recorded for future locales).
- The `123`-key mistap during keyboard-layout switching is automation-only noise;
  no product finding.
