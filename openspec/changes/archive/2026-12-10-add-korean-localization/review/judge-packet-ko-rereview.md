# Korean re-review — high-risk subset (family C2, independent session)

You are an independent second reviewer. For EACH row compare SOURCE (English original), CANDIDATE (Korean), and BACK-TRANSLATION (blind English rendering). Context and length ratio provided.
Focus: (1) meaning/action accuracy — would a Korean user do the right thing; (2) placeholder identity/type/order; (3) polite register consistency (해요체: -하세요/-됩니다, noun-style buttons; no 반말); (4) search-syntax tokens that must stay English vs surrounding copy; (5) quote/escape handling in diagnostics.
Verdict per row: CONFIRM (candidate stands) or OVERRIDE (give the corrected Korean string + one-line reason). Table: ID | verdict | reason | corrected (empty when CONFIRM). Then a one-paragraph overall assessment.

| ID | Key | EN source | Candidate (Korean) | Back-translation | Context | Ratio |
| --- | --- | --- | --- | --- | --- | --- |
| K239 | planner.noMatch | No matches | 일치하는 항목이 없습니다 | No matches | Day planner | 1.30 |
| K217 | notes.editorPlaceholder | Dear diary... | 오늘의 기록을 적어보세요... | Write about today's entry... | Notes editor | 1.23 |
| K026 | app.name | Lifio | Lifio | Lifio | App name | 1.00 |
| K039 | catalogIcon.car.fill | Car | 자동차 | Car | Icon accessibility name | 1.00 |
| K042 | catalogIcon.cat | Cat | 고양이 | Cat | Icon accessibility name | 1.00 |
| K117 | common.and | and |  및  | and | Shared word | 1.00 |
| K118 | common.ok | OK | 확인 | OK | Shared word | 1.00 |
| K135 | entry.invalidInterval | End must be after Start | 종료 시간은 시작 시간보다 이후여야 합니다 | End time must be after start time | Entry editor | 1.00 |
| K216 | notes.editorCounter | %d/2000 | %d/2000 | %d/2000 | Notes editor | 1.00 |
| K218 | notes.editorSubtitle | %@ • %d/2000 | %@ • %d/2000 | %@ • %d/2000 | Notes editor | 1.00 |
| K244 | planner.title | My Day | 오늘 할 일 | Today's tasks | Day planner | 1.00 |
| K264 | profile.versionDebugSuffix | Debug | Debug | Debug | Profile screen | 1.00 |
| K179 | history.search.error.quote | Unfinished quote. Close every \" and use \\\" or \\\\ inside phrases. | 따옴표가 닫히지 않았습니다. 모든 \"를 닫고 구문 안에서는 \\\" 또는 \\\\를 사용하세요. | A quote was left unclosed. Close every " and use \" or \\ inside a phrase. | History screen | 0.78 |
| K178 | history.search.error.operator | Check \"%@\". Use AND/OR between groups; parentheses and negated qualifiers (except -has:notes and -has:category) are not supported. | “%@”를 확인하세요. 그룹 사이에는 AND/OR를 사용하세요. 괄호와 부정 한정자(-has:notes, -has:category 제외)는 지원되지 않습니다. | Check "%@". Use AND/OR between groups. Parentheses and negating qualifiers (except -has:notes, -has:category) are not supported. | History screen | 0.67 |
| K174 | history.search.error.date | Check the date after \"%@\". Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ, or HH:MM. | “%@” 뒤의 날짜를 확인하세요. YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ 또는 HH:MM 형식을 사용하세요. | Check the date after "%@". Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ, or HH:MM format. | History screen | 0.93 |
| K184 | history.search.hint | Example: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes | 예: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes | E.g.: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes | History screen | 0.93 |
| K305 | undo.selectedPosition | Selected, %d of %d | 선택됨, %1$d / %2$d | Selected, %1$d of %2$d | Accessibility selection state | 0.89 |
| K240 | planner.progressLabel | Done %1$d of %2$d | %2$d개 중 %1$d개 완료 | %1$d of %2$d done | Day planner | 0.94 |
| K220 | notes.stopDecisionMessage | You have unsaved note changes. Review them before saving? | 저장하지 않은 메모 변경 사항이 있습니다. 저장하기 전에 확인하시겠습니까? | You have unsaved note changes. Would you like to review them before saving? | Notes editor | 0.72 |
| K273 | syncEnrollment.message | Your on-device history, categories and tasks are added to your account automatically. Existing account data is kept. | 이 기기의 기록, 카테고리, 할 일이 계정에 자동으로 추가됩니다. 기존 계정 데이터는 유지됩니다. | Entries, categories, and tasks on this device will be automatically added to your account. Existing account data is kept. | Sync enrollment sheet | 0.47 |
| K162 | guest.deleteLocalDataConfirmMessage | This permanently deletes all time entries, tasks, categories, drafts, and pending local data on this device. No account is involved, so there is nothing to sync or recover afterwards. | 이 기기의 모든 시간 기록, 할 일, 카테고리, 임시 저장 내용 및 동기화 대기 중인 로컬 데이터를 영구적으로 삭제합니다. 계정이 연결되어 있지 않으므로 동기화하거나 복구할 수 없습니다. | Permanently deletes all time entries, tasks, categories, drafts, and locally pending sync data on this device. Since no account is linked, it cannot be synced or recovered. | Guest data settings | 0.57 |
| K008 | account.deleteMessage | This permanently deletes your Lifio account and all synced entries, categories, and notes, and removes this account's data from this device. Your other devices will be signed out. | Lifio 계정과 동기화된 모든 기록, 카테고리, 메모를 영구적으로 삭제하고, 이 기기의 해당 계정 데이터를 제거합니다. 다른 기기에서는 로그아웃됩니다. | Permanently deletes all entries, categories, and notes synced with your Lifio account, and removes this account's data from this device. You will be signed out on other devices. | Account settings | 0.47 |
| K120 | delete.category.message | %@ will be untagged from all entries. Your entries are kept. You can shake to undo. | %@이(가) 모든 기록에서 해제됩니다. 기록은 유지됩니다. 흔들어서 실행 취소할 수 있습니다. | %@ will be removed from all entries. Entries are kept. Shake to undo. | Delete category confirm | 0.63 |
| K214 | name.pickerNoMatchHint | No matches — Done will use “%@” as a new name. | 일치하는 항목이 없습니다 — 완료하면 “%@”을(를) 새 이름으로 사용합니다. | No matches — on Done, "%@" will be used as a new name. | Name picker | 0.93 |
