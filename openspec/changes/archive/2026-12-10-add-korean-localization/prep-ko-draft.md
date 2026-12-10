# ko prep — NON-SHIPPING DRAFT (task 1.3 only)

> NON-SHIPPING. Not wired to the build. No `ios/.../ko.lproj`, no `project.yml`
> edit, no `xcodegen`, no shared-policy change. Blocked shipping gate: task 1.1.
> Resumption material only, scope-local to this change.

## 0. Verification snapshot (before writing)

- Worktree: `/Users/antonkosenko/work/timeOfLife.wt/add-korean-localization`
- Branch: `opsx/add-korean-localization` == `origin/opsx/add-korean-localization` @ `b0dbee27`
- Base: `origin/main` @ `9f978e8f`
- `git fetch origin`: clean, no rebase needed (HEAD is 1 planning commit ahead of base, zero shipping diff)
- Diff vs `origin/main`: 5 planning files only (`proposal.md`, `design.md`, `tasks.md`, `spec.md`, `.openspec.yaml`)
- PR #305: OPEN, `opsx/add-korean-localization` → `main` ("localization: add Korean support (proposal)")
- German pilot #306: OPEN, `opsx/add-german-localization` → `main` (proposal). NOT on `origin/main`.
- Baseline `openspec/specs/localization/spec.md`: still 5 locales (`en ru zh-Hans es-419 pt-BR`), U4 five-locale rule, length-gate wording pre-pilot.
- `openspec status --change add-korean-localization`: planning complete, tasks 0/21, state `ready`.
- Tasks file: 21 tasks, all `- [ ]`. This draft marks none complete.

Gate conclusion: 1.1 (rebase onto landed pilot) is BLOCKED. 1.2 (adopt shared contract) is BLOCKED.
1.3 (non-shipping prep) is ALLOWED and is the only work in this file.

## 1. Research re-confirm (shared bundle, not rerun)

Per `proposal.md` §Research bundle (parent-fetched, pin iOS 18 SDK via Xcode 16+):

- `/unicode-org/icu` — CLDR plural categories, numbering, locale fallback → constrains `stringsdict`.
- `/websites/developer_apple_design_human-interface-guidelines` — text-length adaptation, date/number formats, Dynamic Type → constrains smoke matrix.
- `/websites/developer_apple_swiftui` — locale environment, formatting dates/durations, Dynamic Type testing → constrains formatter usage.
- `/websites/developer_apple_activitykit` — extension layout, attributes/content state → constrains Live Activity copy.

No new Context7 fetches in this prep (4 sibling locale agents + German active; no added fan-out).
No runtime library/service. No training-data API claims.

## 2. South Korea politeness + glossary (candidate, judge to adjudicate)

Register choice (candidate, NOT final): consistent **해요체** (`-요` / `-하세요` / `-해주세요`)
across labels, instructions, and errors. No 반말. No 합쇼체 (`-합니다`) for consumer
tracker copy. Spec constrains consistency only; translator proposes, judge adjudicates,
packet records the final choice.

Rules applied in drafts below:

- Buttons/labels: noun-style or `-하기` (`계속하기`, `저장`, `추가`, `삭제`, `취소`, `닫기`).
- Instructions/requests: `-하세요` (`입력하세요`, `확인하세요`, `시도하세요`).
- Polite offer/announcement: `-됩니다` (`표시됩니다`, `유지됩니다`, `완료됩니다`).
- Errors: neutral polite, no blame (`~하지 못했습니다. 다시 시도하세요.`).
- Placeholders: warm but polite (`무엇을 하셨나요?`, `예: 헬스`, `오늘의 기록을 적어보세요...`).
- Accessibility: full sentences with `-하세요` / `-됩니다`, no clipped verbs.
- Counters: `%d개`, `%d번째`, `%d자`, `%d자리`; spacing: number+unit with no space for
  `개/자/자리` per Korean convention in this draft (`%d개`, `60자`, `6자리`), `•` separators
  keep spaces (`%@ • %d/2000`); time glue `%@ 전`, `%@에 시작`.
- Units: keep format tokens byte-identical in identity/type; positional `%1$d/%2$d`
  allowed where Korean order flips (progress, selected-position).
- Search syntax: qualifier keywords and field identifiers stay ENGLISH
  (`in:`, `started:`, `ended:`, `duration:`, `has:`, `name`, `categories`, `notes`,
  `AND`/`OR`, `-has:`, `HH:MM`, `HH:MM:SS`, `YYYY-MM-DD`, `A..B`). Only surrounding
  copy translates. Hint prefix localized as `예: ` (ASCII colon, matching es/pt pattern;
  zh uses full-width `：` — ko follows es/pt here, judge to confirm).

Glossary (candidate):

| EN | ko candidate | note |
|---|---|---|
| Track (tab) | 기록 | verb-ish tab; History uses 내역 to avoid clash |
| History (tab) | 내역 | timeline of committed entries |
| Insights (tab) | 인사이트 | loanword, matches feature tone |
| My Day | 오늘 할 일 | planner title |
| Category / Categories | 카테고리 | loanword, consistent everywhere |
| Timer | 타이머 | loanword |
| Entry | 기록 | saved time entry |
| Task | 할 일 | planner task (not entry) |
| Notes / Memo | 메모 | `entry.notesPlaceholder` = 선택 메모; editor warm prompt separate |
| Sync | 동기화 | verb `동기화하기`, noun `동기화` |
| Account | 계정 | |
| Device | 기기 | (not 장치/디바이스 in this draft) |
| Delete / Erase | 삭제 / 지우기 | destructive confirm = 삭제; guest/profile erase = 지우기/삭제 per source split |
| Log Time | 시간 기록 | sheet title |
| Without category | 카테고리 없음 | |
| In progress / Running | 진행 중 / 실행 중 | history row vs timer state |
| Starter Work/Hobby/Sport/Education/Relax/Sleep/Entertainment/Food | 업무/취미/운동/학습/휴식/수면/여가/음식 | Seoul-anchored generic set; fixture + `Localizable.strings` share |
| Debug / Internal (version suffix) | Debug / Internal | universal technical term, identical in all 5 locales — ko keeps EN |

Seoul anchor: seed category names are generic (above); Seoul anchoring lands in the
fixture entry-text deck at implementation time (same timeline shape, rewritten surface
strings — e.g. `아침 러닝`, `딥워크`, `한강 러닝` family — following the ru/zh/es/pt deck
pattern in `ScreenshotFixture.swift`). No existing data renamed/reseeded (invariance).

## 3. Key inventory (measured on this tree)

- `en.lproj/Localizable.strings`: 316 `^"` keys, 388 lines.
- `L10n.allCases`: 250 cases (`String+Localized.swift`).
- Remainder ≈ `catalogIcon.*` (closed `CatalogIcon.allCases` set, dynamic
  `L10n.catalogIconName`) + `error.*` server codes via `L10n.text(in:code:)` +
  validation fragments pinned by `resolveKeys` tests.
- Parity gates that must later cover `ko` (no code run in prep):
  `allKeysResolve`, `catalogIconNamesResolve`, `appexShipsAllLocales`,
  `formatSpecifiersMatchEN` (positional `%N$` in-order normalized; `%ds`→`%d`),
  `historySearchHint` (prefix + EN keywords), `historySearchDiagnosticKeywords`,
  `sortedKeysSnapshot` (`LocalizationSnapshot.expectedKeys`), `errorCodesResolve`,
  `refreshRecoveryCodesResolve`, `validationFragmentKeysResolve`,
  `LiveActivityStringsLocaleTests`.
- `project.yml` currently wires 5 locales (app target ~L70-74, resources ~L315-327).
  NO EDIT in prep.

## 4. `stringsdict` — `other` count form (candidate)

CLDR Korean: only `other` (like `zh-Hans`; unlike `ru` one/few/many/other,
unlike en/es/pt one/other). Candidate mirrors `zh-Hans` shape with `other` only:

```xml
<key>history.search.summary</key>
<dict>
  <key>NSStringLocalizedFormatKey</key>
  <string>%#@entries@ · %@</string>
  <key>entries</key>
  <dict>
    <key>NSStringFormatSpecTypeKey</key>
    <string>NSStringPluralRuleType</string>
    <key>NSStringFormatValueTypeKey</key>
    <string>d</string>
    <key>other</key>
    <string>%d개의 일치 항목</string>
  </dict>
</dict>
```

- `NSStringLocalizedFormatKey` unchanged (`%#@entries@ · %@`).
- No `one` key (Korean has no singular/plural split in CLDR; adding `one` would be dead).
- Rendering checks at implementation: 0/1/2/large counts, 12/24-hour via
  `Locale(identifier: "ko_KR")` system formatters, intervals/durations/counts.
- South Korea region: 12-hour with 오전/오후 vs 24-hour follows system setting;
  app uses system formatters only, no custom clock logic.

## 5. Candidate drafts — all keys (UNREVIEWED, NOT WIRED)

Conventions: preserves every `%@ %d %ds %1$d %2$d %lld \" \\ ..` token;
search keywords stay English; `Debug`/`Internal` stay English; `Lifio` stays `Lifio`.
Status: candidate only. No judge verdict. Label at shipment: LLM-reviewed, never native-verified.

```strings
"app.name" = "Lifio";
"welcome.tagline" = "개인 시간 기록 앱.";
"welcome.continueWithEmail" = "이메일로 계속하기";
"authGate.title" = "기록을 시작하려면 로그인하세요";
"welcome.guestAction" = "계정 없이 계속하기";
"welcome.syncOptionalNote" = "계정은 기기 간 동기화에만 필요합니다.";
"profile.enableSync" = "동기화 켜기";
"profile.guestFooter" = "동기화를 켜기 전까지 기록은 이 기기에만 저장됩니다.";
"guest.deleteLocalData" = "로컬 데이터 삭제";
"guest.deleteLocalDataConfirmTitle" = "로컬 데이터를 삭제할까요?";
"guest.deleteLocalDataConfirmMessage" = "이 기기의 모든 시간 기록, 할 일, 카테고리, 임시 저장 내용 및 동기화 대기 중인 로컬 데이터를 영구적으로 삭제합니다. 계정이 연결되어 있지 않으므로 동기화하거나 복구할 수 없습니다.";
"syncEnrollment.title" = "동기화 켜기";
"syncEnrollment.message" = "이 기기의 기록, 카테고리, 할 일이 계정에 자동으로 추가됩니다. 기존 계정 데이터는 유지됩니다.";
"syncEnrollment.preparing" = "계정을 준비하고 있습니다…";
"syncEnrollment.cancel" = "취소";
"syncEnrollment.retry" = "다시 시도";
"syncEnrollment.error.preparation" = "계정을 준비하지 못했습니다. 연결을 확인하고 다시 시도하세요.";
"syncEnrollment.error.inProgress" = "동기화 설정이 이미 진행 중입니다.";
"syncEnrollment.error.noDataset" = "가져올 기기 내 기록이 없습니다.";
"syncEnrollment.error.cancelled" = "동기화 설정이 취소되었습니다.";
"syncEnrollment.error.unavailable" = "동기화 설정을 사용할 수 없습니다. 다시 시도하세요.";
"track.resumeDormant" = "%@ 계속하기";
"emailEntry.title" = "이메일로 계속하기";
"emailEntry.email" = "이메일";
"emailEntry.subtitle" = "이메일을 입력하시면 일회용 코드를 보내드립니다.";
"emailEntry.submit" = "계속하기";
"otp.title" = "코드 입력";
"otp.sentTo" = "%@ 주소로 보낸 6자리 코드를 입력하세요";
"otp.resend" = "코드 다시 보내기";
"otp.resendCountdown" = "%ds 후에 코드 다시 보내기";
"otp.codeLabel" = "일회용 코드, %d자리";
"otp.codeHint" = "두 번 탭하여 편집하기";
"signOut.cancel" = "취소";
"account.title" = "계정";
"account.identitySection" = "계정";
"account.identityFooter" = "로그아웃해도 이 기기의 데이터는 유지되며, 다시 로그인하면 복원됩니다.";
"account.thisDeviceSection" = "이 기기";
"account.thisDeviceFooter" = "이 계정의 데이터만 이 기기에서 삭제하고 로그아웃합니다. 동기화된 데이터는 서버에 남아 있습니다.";
"account.deleteLocalData" = "로컬 데이터 삭제";
"account.signOutConfirmTitle" = "로그아웃할까요?";
"account.signOutConfirmMessage" = "이 기기에서 로그아웃됩니다. 데이터는 이 기기와 서버에 남아 있습니다.";
"account.permanentSection" = "영구 삭제";
"account.permanentFooter" = "Lifio 계정과 동기화된 데이터를 영구적으로 삭제하고, 이 기기의 해당 계정 데이터도 삭제합니다. 다른 기기에서는 로그아웃됩니다.";
"account.deleteTitle" = "계정과 로컬 데이터를 삭제할까요?";
"account.deleteMessage" = "Lifio 계정과 동기화된 모든 기록, 카테고리, 메모를 영구적으로 삭제하고, 이 기기의 해당 계정 데이터를 제거합니다. 다른 기기에서는 로그아웃됩니다.";
"account.deleteConfirm" = "계정 및 로컬 데이터 삭제";
"account.deletingProgress" = "계정을 삭제하고 있습니다…";
"account.deleteError" = "계정을 삭제하지 못했습니다. 다시 시도하세요.";
"account.deleteFailedTitle" = "계정을 삭제하지 못했습니다";
"account.deleteOffline" = "오프라인 상태입니다. 연결 후 다시 시도하세요.";
"account.deleteOfflineTitle" = "오프라인 상태입니다";
"account.stillExists" = "계정이 그대로 있습니다. 삭제된 데이터가 없습니다.";
"account.stillExistsTitle" = "계정이 그대로 있습니다";
"account.pendingAppleUnlink" = "계정이 삭제되었습니다. Apple 인증 해제는 진행 중이며 자동으로 완료됩니다.";
"account.cleanupRetryTitle" = "계정 정리 마무리하기";
"account.cleanupRetryMessage" = "계정은 삭제되었으나 일부 로컬 데이터가 남아 있습니다. 지금 정리를 다시 시도하세요.";
"account.cleanupRetryConfirm" = "지금 정리하기";
"common.and" = " 및 ";
"validation.emailEmpty" = "이메일을 입력하세요.";
"validation.email.prefix" = "이메일은";
"validation.email.rule.invalid" = "유효한 이메일 주소여야 합니다";
"validation.email.rule.tooLong" = "254자 이하여야 합니다";
"validation.otpEmpty" = "코드를 입력하세요.";
"validation.otp.prefix" = "코드는";
"validation.otp.rule.invalid" = "6자리 코드여야 합니다";
"error.invalid_body" = "입력 내용을 확인하세요.";
"error.internal_error" = "서버 오류가 발생했습니다. 다시 시도하세요.";
"error.rate_limited" = "시도 횟수가 너무 많습니다. 나중에 다시 시도하세요.";
"error.invalid_otp" = "코드가 올바르지 않습니다. 다시 시도하세요.";
"error.otp_expired" = "이 코드는 만료되었습니다. 새 코드를 요청하세요.";
"error.otp_attempts_exceeded" = "시도 횟수가 너무 많습니다. 새 코드를 요청하세요.";
"error.invalid_refresh" = "세션이 만료되었습니다. 다시 로그인하세요.";
"error.token_reuse" = "보안상의 이유로 세션이 무효화되었습니다. 다시 로그인하세요.";
"error.offline" = "오프라인 상태입니다.";
"error.unknown" = "문제가 발생했습니다. 다시 시도하세요.";
"error.unauthorized" = "세션이 만료되었습니다. 다시 로그인하세요.";
"error.invalid_request" = "기기 정보가 없습니다. 앱을 업데이트한 뒤 다시 시도하세요.";
"error.refresh_expired" = "세션이 만료되었습니다. 다시 로그인하세요.";
"error.refresh_attempt_completed" = "세션이 이미 업데이트되었습니다. 다시 시도하세요.";
"error.refresh_attempt_conflict" = "로그인 충돌이 발생했습니다. 다시 시도하세요.";
"error.apple_not_configured" = "Apple로 로그인을 일시적으로 사용할 수 없습니다. 나중에 다시 시도하세요.";
"error.invalid_apple_token" = "Apple로 로그인하지 못했습니다. 다시 시도하세요.";
"appleSignIn.title" = "Apple로 로그인";
"appleSignIn.error" = "Apple로 로그인하지 못했습니다. 다시 시도하세요.";
"timer.start" = "시작";
"timer.stop" = "중지";
"timer.stopHint" = "타이머를 중지하고 기록을 저장합니다";
"timer.idlePrompt" = "시작하려면 활동 이름을 입력하세요";
"timer.namePlaceholder" = "무엇을 하셨나요?";
"timer.saved" = "저장됨";
"timer.saving" = "저장 중…";
"timer.running" = "실행 중";
"timer.ready" = "준비됨";
"timer.chooserRecent" = "최근";
"timer.recentsEmptyHint" = "기록한 활동이 여기에 표시됩니다.";
"timer.selectActivity" = "%@ 선택하기";
"timer.compactStop" = "타이머 중지 및 저장";
"timer.compactRunning" = "%@, 타이머 실행 중";
"timer.startedAt" = "%@에 시작";
"timer.startedYesterday" = "어제 %@에 시작";
"timer.startEditorTitle" = "시작 시간";
"timer.startToday" = "오늘";
"timer.startYesterday" = "어제";
"timer.startConfirm" = "시작 시간 확인";
"timer.startForward15" = "시작 시간을 15분 늦추기";
"timer.startForward30" = "시작 시간을 30분 늦추기";
"activity.savedWithDuration" = "%@ 저장됨";
"tab.track" = "기록";
"tab.history" = "내역";
"tab.insights" = "인사이트";
"profile.title" = "프로필";
"profile.account" = "계정";
"profile.signOut" = "로그아웃";
"profile.syncNow" = "지금 동기화";
"profile.syncing" = "동기화 중…";
"profile.syncedSuccessfully" = "동기화 완료";
"profile.lastSynced.ago" = "%@ 전";
"profile.lastSynced.justNow" = "1분 이내";
"profile.syncError" = "동기화하지 못했습니다. 다시 시도하세요.";
"profile.categories" = "카테고리";
"profile.onDevice" = "이 기기";
"profile.onDeviceFooter" = "카테고리와 시간 기록은 이 기기에 저장됩니다. 동기화는 선택 사항입니다.";
"profile.eraseLocalData" = "로컬 데이터 지우기";
"profile.eraseLocalDataConfirmTitle" = "로컬 데이터를 지울까요?";
"profile.eraseLocalDataConfirmMessage" = "이 기기의 모든 카테고리, 기록 및 동기화 대기 데이터를 영구적으로 삭제하고 로그아웃합니다.";
"profile.eraseConfirm" = "지우기";
"profile.eraseCancel" = "취소";
"profile.versionDebugSuffix" = "Debug";
"profile.versionInternalSuffix" = "Internal";
"history.emptyTitle" = "아직 내용이 없습니다";
"history.emptySubtitle" = "완료된 세션이 여기에 타임라인으로 표시됩니다.";
"insights.emptyTitle" = "아직 내용이 없습니다";
"insights.emptySubtitle" = "시간을 조금 기록하면 패턴이 나타납니다.";
"history.day.today" = "오늘";
"history.day.yesterday" = "어제";
"history.inProgress" = "진행 중";
"history.tracked" = "기록됨";
"history.hasNotes" = "메모 있음";
"history.matching" = "일치";
"history.search.prompt" = "이름과 카테고리로 기록 검색";
"history.search.noResults" = "일치하는 기록이 없습니다";
"history.search.noResults.subtitle" = "다른 단어나 날짜로 시도해 보세요.";
"history.search.clear" = "검색 지우기";
"history.search.hint" = "예: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes";
"history.search.notesLabel" = "메모:";
"history.search.error.unknown" = "알 수 없는 한정자 “%@”입니다. in:, started:, ended:, duration:, has:를 사용하세요.";
"history.search.error.scope" = "알 수 없는 필드 “%@”입니다. name, categories, notes를 사용하세요.";
"history.search.error.empty" = "“%@” 뒤에 값이 없습니다.";
"history.search.error.quote" = "따옴표가 닫히지 않았습니다. 모든 \"를 닫고 구문 안에서는 \\\" 또는 \\\\를 사용하세요.";
"history.search.error.date" = "“%@” 뒤의 날짜를 확인하세요. YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ 또는 HH:MM 형식을 사용하세요.";
"history.search.error.range" = "범위 “%@”를 확인하세요. A..B, A..*, *..B 형식을 사용하고 이른 경계를 먼저 쓰세요.";
"history.search.error.operator" = "“%@”를 확인하세요. 그룹 사이에는 AND/OR를 사용하세요. 괄호와 부정 한정자(-has:notes, -has:category 제외)는 지원되지 않습니다.";
"history.search.error.has" = "has:“%@”를 확인하세요. has:notes 또는 has:category를 사용하세요(-has:로 부정).";
"history.search.error.time" = "“%@” 안의 시간을 확인하세요. HH:MM 또는 HH:MM:SS(00:00–23:59) 형식을 사용하세요.";
"history.search.error.duration" = "“%@” 안의 기간을 확인하세요. d/h/m/s 단위를 사용하세요(예: 1h, 90m, 2d5h, 큰 단위부터).";
"history.pull.offline" = "오프라인 상태입니다. 연결 후 다시 시도하세요.";
"history.syncError.title" = "동기화 실패";
"common.ok" = "확인";
"insights.period.today" = "오늘";
"insights.period.week" = "이번 주";
"insights.period.all" = "전체 기간";
"insights.lens.category" = "카테고리별";
"insights.lens.activity" = "활동별";
"insights.noCategory" = "카테고리 없음";
"insights.footnote" = "여러 카테고리가 있는 기록은 각 카테고리에 전체가 집계됩니다.";
"insights.empty.today" = "오늘은 아직 기록이 없습니다.";
"insights.empty.week" = "이번 주에는 아직 기록이 없습니다.";
"logTime.title" = "시간 기록";
"logTime.cancel" = "취소";
"logTime.starts" = "시작";
"logTime.ends" = "종료";
"entry.editTitle" = "기록 편집";
"entry.dismissLabel" = "닫기";
"entry.confirmAddLabel" = "기록 추가";
"entry.confirmSaveLabel" = "기록 저장";
"entry.deleteTitle" = "이 기록을 삭제할까요?";
"entry.deleteMessage" = "이 기록이 삭제됩니다. 흔들어서 실행 취소할 수 있습니다.";
"entry.deleteConfirm" = "삭제";
"entry.staleError" = "이 기록이 다른 곳에서 변경되었습니다. 닫았다가 다시 연 뒤 시도하세요.";
"entry.nameLabel" = "이름";
"entry.namePlaceholder" = "예: 헬스";
"entry.duration" = "기간: %@";
"entry.invalidInterval" = "종료 시간은 시작 시간보다 이후여야 합니다";
"entry.categoriesLabel" = "카테고리";
"entry.notesLabel" = "메모";
"entry.notesPlaceholder" = "선택 메모";
"history.logTime" = "시간 기록";
"name.clear" = "이름 지우기";
"name.pickerTitle" = "이름 선택";
"name.pickerNoMatchHint" = "일치하는 항목이 없습니다 — 완료하면 “%@”을(를) 새 이름으로 사용합니다.";
"notes.editorSubtitle" = "%@ • %d/2000";
"notes.editorCounter" = "%d/2000";
"notes.editorPlaceholder" = "오늘의 기록을 적어보세요...";
"notes.stopDecisionTitle" = "타이머가 중지되었습니다";
"notes.stopDecisionMessage" = "저장하지 않은 메모 변경 사항이 있습니다. 저장하기 전에 확인하시겠습니까?";
"notes.stopDecisionReview" = "메모 확인하기";
"notes.stopDecisionDiscard" = "변경 사항 버리기";
"category.seed.work" = "업무";
"category.seed.hobby" = "취미";
"category.seed.sport" = "운동";
"category.seed.education" = "학습";
"category.seed.relax" = "휴식";
"category.seed.sleep" = "수면";
"category.seed.entertainment" = "여가";
"category.seed.food" = "음식";
"undo.selected" = "선택됨";
"undo.notSelected" = "선택되지 않음";
"undo.selectedPosition" = "선택됨, %1$d / %2$d";
"manage.categories.title" = "카테고리";
"manage.categories.add" = "카테고리 추가";
"manage.categories.emptyTitle" = "아직 카테고리가 없습니다";
"manage.categories.emptySubtitle" = "기록에 태그할 카테고리를 추가하세요.";
"manage.categories.rowA11y" = "카테고리";
"manage.categories.editHint" = "두 번 탭하여 편집하세요.";
"manage.categories.loading" = "카테고리를 불러오고 있습니다…";
"delete.category.title" = "카테고리를 삭제할까요?";
"delete.category.message" = "%@이(가) 모든 기록에서 해제됩니다. 기록은 유지됩니다. 흔들어서 실행 취소할 수 있습니다.";
"delete.category.confirm" = "삭제";
"error.categoryExists" = "같은 이름의 카테고리가 이미 있습니다.";
"error.conflict" = "다른 기기에서 편집되었습니다. 최신 버전을 표시합니다.";
"error.localPersistence" = "로컬에 저장하지 못했습니다. 다시 시도하세요.";
"categoryEditor.createTitle" = "새 카테고리";
"categoryEditor.editTitle" = "카테고리 편집";
"categoryEditor.nameLabel" = "이름";
"categoryEditor.namePlaceholder" = "예: 운동";
"categoryEditor.iconLabel" = "아이콘";
"categoryEditor.iconUnavailable" = "이 아이콘은 이 iOS 버전에서 사용할 수 없어 태그로 표시됩니다.";
"categoryEditor.save" = "저장";
"categoryEditor.cancel" = "취소";
"categoryEditor.dismissLabel" = "닫기";
"categoryEditor.confirmSaveLabel" = "카테고리 저장";
"categoryEditor.delete" = "카테고리 삭제";
"category.nameRequired" = "카테고리 이름을 입력하세요.";
"category.nameTooLong" = "이름은 60자 이하여야 합니다.";
"planner.title" = "오늘 할 일";
"planner.progressLabel" = "%2$d개 중 %1$d개 완료";
"planner.emptyHint" = "아직 할 일이 없습니다. 아래에서 추가하세요.";
"planner.inProgress" = "진행 중";
"planner.composerPlaceholder" = "할 일 추가하기";
"planner.createTitle" = "새 할 일";
"planner.add" = "추가";
"planner.editorTitle" = "할 일 편집";
"planner.save" = "저장";
"planner.markDone" = "완료로 표시";
"planner.reopen" = "다시 열기";
"planner.noMatch" = "일치하는 항목이 없습니다";
"planner.reorder" = "순서 변경";
"planner.blockedStart" = "먼저 타이머를 중지하세요.";
"planner.nameTooLong" = "이름이 너무 깁니다(최대 %lld자).";
"planner.deleteRunning" = "실행 중인 할 일은 삭제할 수 없습니다";
```

`catalogIcon.*` candidate glossary (all `CatalogIcon.allCases`; VoiceOver names, noun-style):

```strings
"catalogIcon.clock" = "시계";
"catalogIcon.laptopcomputer" = "노트북";
"catalogIcon.briefcase" = "서류 가방";
"catalogIcon.book" = "책";
"catalogIcon.pencil.and.ruler" = "연필과 자";
"catalogIcon.brain.head.profile" = "뇌";
"catalogIcon.figure.walk" = "걷기";
"catalogIcon.figure.run" = "달리기";
"catalogIcon.figure.strengthtraining" = "근력 운동";
"catalogIcon.figure.yoga" = "요가";
"catalogIcon.figure.cycling" = "자전거 타기";
"catalogIcon.figure.swimming" = "수영";
"catalogIcon.figure.soccer" = "축구";
"catalogIcon.figure.basketball" = "농구";
"catalogIcon.figure.tennis" = "테니스";
"catalogIcon.figure.gymnastics" = "체조";
"catalogIcon.figure.mindandbody" = "마음과 몸";
"catalogIcon.figure.core.training" = "코어 운동";
"catalogIcon.dumbbell" = "덤벨";
"catalogIcon.bicycle" = "자전거";
"catalogIcon.books" = "도서";
"catalogIcon.graduationcap" = "학사모";
"catalogIcon.desktopcomputer" = "데스크톱 컴퓨터";
"catalogIcon.keyboard" = "키보드";
"catalogIcon.gamecontroller" = "게임 컨트롤러";
"catalogIcon.fork.knife" = "포크와 나이프";
"catalogIcon.cup.and.saucer" = "컵과 받침";
"catalogIcon.carrot" = "당근";
"catalogIcon.bed.double" = "침대";
"catalogIcon.moon.stars" = "달과 별";
"catalogIcon.moon.zzz" = "잠자는 달";
"catalogIcon.film" = "영화";
"catalogIcon.music.note" = "음표";
"catalogIcon.guitar" = "기타";
"catalogIcon.camera" = "카메라";
"catalogIcon.tv" = "텔레비전";
"catalogIcon.musicalnotes" = "음표";
"catalogIcon.paintbrush" = "붓";
"catalogIcon.house" = "집";
"catalogIcon.car.fill" = "자동차";
"catalogIcon.airplane" = "비행기";
"catalogIcon.cart" = "장바구니";
"catalogIcon.phone" = "전화";
"catalogIcon.hammer" = "망치";
"catalogIcon.heart" = "하트";
"catalogIcon.leaf" = "나뭇잎";
"catalogIcon.sparkles" = "반짝임";
"catalogIcon.pawprint" = "발자국";
"catalogIcon.dog" = "개";
"catalogIcon.cat" = "고양이";
"catalogIcon.fish" = "물고기";
"catalogIcon.bird" = "새";
"catalogIcon.washer" = "세탁기";
"catalogIcon.dryer" = "건조기";
"catalogIcon.dishwasher" = "식기세척기";
"catalogIcon.refrigerator" = "냉장고";
"catalogIcon.sofa" = "소파";
"catalogIcon.shower" = "샤워";
"catalogIcon.lamp.table" = "탁상등";
"catalogIcon.person.2" = "사람들";
"catalogIcon.figure.and.child.holdinghands" = "가족";
"catalogIcon.stroller" = "유모차";
"catalogIcon.teddybear" = "테디베어";
"catalogIcon.stethoscope" = "청진기";
"catalogIcon.pill" = "알약";
"catalogIcon.tag" = "태그";
```

Open length-flag notes (review flag only, never release gate per delta spec):
watch `guest.deleteLocalDataConfirmMessage`, `account.deleteMessage`,
`account.permanentFooter`, `history.search.error.operator`, `syncEnrollment.message` —
longest candidates; judge measures EN×1.3 and checks compact-iPhone/accessibility fit.

## 6. App + Live Activity accessibility (candidate notes for reviewer)

- All `timer.*`, `entry.*`, `categoryEditor.*`, `manage.categories.*`, `undo.*`,
  `name.*`, `planner.*` VoiceOver labels have ko candidates above; no EN fallback expected.
- Live Activity (appex reads same bundle): `activity.savedWithDuration`,
  `timer.running` / `timer.compactRunning` / `timer.compactStop`,
  `timer.startedAt` / `timer.startedYesterday` must read as Korean in island + lock UI.
  No custom layout change; system ActivityKit layout only.
- Icon a11y: every `catalogIcon.*` has a noun candidate; `iconUnavailable` explains tag fallback.
- OTP: `otp.codeLabel`/`otp.codeHint` give the 6-digit field its spoken name + edit hint.
- No clipped/overlapping/blocked surfaces may remain at default + accessibility sizes
  (compact iPhone + iPad matrix in §7); VoiceOver pass records blockers, none pre-claimed here.

## 7. Synthetic test / reviewer context (for layout + judge, no device run in prep)

- Region/format: `ko_KR`, South Korea. Calendar gregorian, numbering latn (default).
  Dates/times/intervals via system formatters only.
- 12/24-hour: follows iOS Settings. Verify both: 12h shows 오전/오후 + h:mm;
  24h shows H:mm. Surfaces: `timer.startedAt`, `timer.startedYesterday`,
  History timeframe, entry form Start/End, day totals. No app override.
- Text sizes: default + largest accessibility on compact iPhone (e.g. SE-class)
  + iPad. Watch: Recents chips, History pinned day header, Insights footnote
  (`insights.footnote`), `guest.deleteLocalDataConfirmMessage`,
  `notes.editorSubtitle`, `planner.progressLabel`, search diagnostics.
- VoiceOver: full walkthrough Track → My Day → History/search → Insights →
  Categories → Profile/Account + Live Activity island/lock reading.
- Fallback: unsupported language still falls back (existing behavior unchanged);
  `ko` shows zero raw keys / zero EN fallback for translated keys.
- Invariance probe (implementation only): seed `ko` starters on new guest/account file;
  switch language to/from ko renames nothing, reseeds nothing, rewrites no user text;
  timer/planner/sync/data byte-identical.

## 8. Hangul / counters / spacing / time checks (procedure, not yet executed)

- Hangul IME (device keyboard, ko): compose jamo → syllable block in Track name field,
  My Day composer + task editor, History search field.
  - Commit (확정) inserts the block; deletion removes one jamo then the block per iOS behavior.
  - Wrapping: chips/rows wrap without clipping at default + AX sizes.
  - Mixed EN+ko + numbers + `•` + `%@` placeholders wrap correctly.
- Counters: `%d개`, `%1$d/%2$d`, `%d/2000`, `%lld자`, `6자리`, `60자` — no missing particle crash,
  no `%@`/`%d` drift (format gate at implementation).
- Spacing: keep `•` with spaces, `:` with no preceding space (`메모:`), `%@ 전`,
  `오늘 할 일`, `선택됨, %1$d / %2$d`. Judge confirms natural spacing.
- 12/24h: toggle system 24-hour time ON/OFF under `ko_KR`, re-read §7 surfaces.
  No device/simulator run was performed in this prep (per gate).

## 9. Blind back-translation input (candidate-only, opaque IDs, separate from source)

Separate session required (task 3.2). This file is the SOURCE side and must NOT be
pasted into the BT session. The BT session receives ONLY the opaque-ID file below
(candidate ko + neutral usage context). No EN source, no rationale, no glossary
justification, no pilot internals.

Planned opaque-ID file (to be materialized at implementation, NOT in this prep):
`openspec/changes/add-korean-localization/blind-bt-input.json` — shape:

```json
{
  "locale": "ko",
  "region": "KR",
  "items": [
    {"id": "K001", "candidate": "<ko text>", "context": "Track tab label"},
    {"id": "K002", "candidate": "<ko text>", "context": "Error banner after failed sync"}
  ]
}
```

- IDs: `K001…` stable, no key names, no EN.
- Context: neutral usage only (screen/state/audience), e.g. "planner empty state",
  "accessibility label for icon button", "Live Activity running line".
- Three distinct model families: translator → blind back-translator → reviewer must be
  three different families; exact model IDs/variants recorded in the packet.
  Family pins + judge calibration come from the landed pilot (#287) — NOT invented here.
- Adjudication packet (task 3.3): per-key pass/revise/block + reasons + fixes,
  length measurements, re-review of fixes, zero unresolved blockers.
  Result labeled LLM-reviewed, never native-verified. No spend claims. No native-review claims.
- No BT run in prep (would pre-empt pilot calibration).

## 10. Next steps + blockers (for resumption after pilot lands)

BLOCKED (needs `origin/main` carrying approved #287 delta):

- 1.1 rebase onto fresh `origin/main` (never pilot feature branch), retain all locales.
- 1.2 adopt shared contract (supported-locale/U4, format identity/type, family pins,
  judge calibration, 1.3x flag) with no local forks.
- Then: 2.x `ko.lproj` + `project.yml` + `xcodegen`, 3.x translation final + blind BT +
  packet, 4.x tests/CI + format/plural + dates, 5.x seed decks + invariance,
  6.x politeness/Hangul/spacing/counter/12-24h, 7.x smoke matrix + PR evidence,
  8.x backend/iOS gates (separate verifier agents, serialized `xcodebuild`) + docs.

ALLOWED now (done here): 1.3 prep only — this file.

Do NOT in this gated state: wire/register `ko`, alter shared policy/baseline spec,
run Xcode/simulator, claim the compound locale task complete, `/review`, ready/merge/archive.
Push only to existing draft PR #305 with attribution when the orchestrator resumes;
separate backend/iOS verifiers then, one `xcodebuild` at a time.

---
*Prep author: implementer draft for resumption. No judge verdict. No native verification.*
*Attribution (when pushed): `Co-Authored-By: opencode/<role> (<model>, ses_daed446f6ffefoM89wtmv7n9n5) <opencode@local>`*
