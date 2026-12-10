# Re-review packet — Korean v2 (fixed rows + highest-risk subset)

You already adjudicated the full v2 packet. The 18 rows listed as REVISE/BLOCK have been updated to the fixed Korean strings shown in the Candidate column. Re-review each of the rows below against SOURCE: emit CONFIRM (fix is correct and consistent) or OVERRIDE (fix is wrong/incomplete — give reason + corrected Korean string).
Output a plain table with exactly four columns: ID | verdict | reason | corrected-candidate (empty when CONFIRM). No other commentary.

Rows: K008, K016, K079, K081, K120, K133, K135, K139, K141, K162, K175, K180, K195, K208, K214, K217, K220, K223, K239, K026, K039, K042, K118, K216, K218, K244, K264, K265, K182, K259

| ID | Key | EN source | Candidate (Korean, fixed) | Back-translation (of prior candidate) | Context | EN len | KO len | Ratio |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| K008 | account.deleteMessage | This permanently deletes your Lifio account and all synced entries, categories, and notes, and removes this account's data from this device. Your other devices will be signed out. | Lifio 계정을 영구적으로 삭제합니다. 동기화된 모든 기록, 카테고리, 메모도 영구적으로 삭제하며, 이 기기에서 해당 계정의 데이터를 제거합니다. 다른 기기에서는 로그아웃됩니다. | Permanently deletes all entries, categories, and notes synced with your Lifio account, and removes that account's data from this device. You will be signed out on other devices. | Account settings | 179 | 100 | 0.56 |
| K016 | account.permanentFooter | Permanently deletes your Lifio account and synced data, plus this account's data on this device. Your other devices will be signed out. | Lifio 계정을 영구적으로 삭제합니다. 동기화된 데이터도 영구적으로 삭제되며, 이 기기에서 해당 계정의 데이터도 삭제됩니다. 다른 기기에서는 로그아웃됩니다. | Permanently deletes the data synced with your Lifio account, and also deletes that account's data from this device. You will be signed out on other devices. | Account settings | 135 | 88 | 0.65 |
| K079 | catalogIcon.musicalnotes | Music notes | 여러 음표 | Music notes | Icon accessibility name | 11 | 5 | 0.45 |
| K081 | catalogIcon.pawprint | Paw print | 동물 발자국 | Footprints | Icon accessibility name | 9 | 6 | 0.67 |
| K120 | delete.category.message | %@ will be untagged from all entries. Your entries are kept. You can shake to undo. | 모든 기록에서 “%@” 카테고리 태그가 제거됩니다. 기록은 그대로 남습니다. 기기를 흔들면 실행 취소할 수 있습니다. | %@ will be removed from all entries. The entries are kept. You can shake to undo. | Delete category confirm | 83 | 65 | 0.78 |
| K133 | entry.duration | Duration: %@ | 소요 시간: %@ | Duration: %@ | Entry editor | 12 | 9 | 0.75 |
| K135 | entry.invalidInterval | End must be after Start | 종료 시간은 시작 시간보다 늦어야 합니다 | The end time must be later than the start time | Entry editor | 23 | 22 | 0.96 |
| K139 | entry.notesPlaceholder | Optional notes | 메모 입력(선택 사항) | Optional notes | Entry editor | 14 | 12 | 0.86 |
| K141 | error.apple_not_configured | Sign in with Apple is temporarily unavailable. Please try again later. | 지금은 Apple로 로그인할 수 없습니다. 나중에 다시 시도하세요. | Sign in with Apple is temporarily unavailable. Try again later. | Error message | 70 | 37 | 0.53 |
| K162 | guest.deleteLocalDataConfirmMessage | This permanently deletes all time entries, tasks, categories, drafts, and pending local data on this device. No account is involved, so there is nothing to sync or recover afterwards. | 이 기기의 모든 시간 기록, 할 일, 카테고리, 임시 저장 내용 및 처리 대기 중인 로컬 데이터를 영구적으로 삭제합니다. 계정이 연결되어 있지 않으므로 삭제 후에는 데이터를 동기화하거나 복구할 수 없습니다. | Permanently deletes all time entries, to-dos, categories, drafts, and local data waiting to sync on this device. Since no account is connected, it can't be synced or recovered. | Guest data settings | 183 | 115 | 0.63 |
| K175 | history.search.error.duration | Check the duration in \"%@\". Use d/h/m/s units, e.g. 1h, 90m, 2d5h (largest unit first). | “%@”에 입력한 소요 시간을 확인하세요. d/h/m/s 단위를 큰 단위부터 사용하세요(예: 1h, 90m, 2d5h). | Check the duration in “%@”. Use d/h/m/s units (e.g. 1h, 90m, 2d5h, largest unit first). | History screen | 89 | 67 | 0.75 |
| K180 | history.search.error.range | Check the range \"%@\". Use A..B, A..*, or *..B with the earlier bound first. | 범위 “%@”를 확인하세요. A..B, A..*, *..B 중 하나를 사용하세요. 양쪽 값을 모두 입력할 때는 더 이른 값을 먼저 쓰세요. | Check the range “%@”. Use the A..B, A..*, or *..B format and put the earlier bound first. | History screen | 77 | 77 | 1.00 |
| K195 | insights.footnote | An entry with several categories counts fully toward each. | 한 기록에 카테고리가 여러 개 있으면 각 카테고리에 그 기록의 전체 시간이 반영됩니다. | Entries with multiple categories are counted in full under each category. | Insights screen | 58 | 48 | 0.83 |
| K208 | manage.categories.emptySubtitle | Add one to tag your entries. | 기록에 붙일 카테고리를 추가하세요. | Add categories to tag your entries. | Manage categories | 28 | 19 | 0.68 |
| K214 | name.pickerNoMatchHint | No matches — Done will use “%@” as a new name. | 일치하는 항목이 없습니다. “완료”를 누르면 “%@”을(를) 새 이름으로 사용합니다. | No matching items — when you finish, “%@” will be used as the new name. | Name picker | 46 | 47 | 1.02 |
| K217 | notes.editorPlaceholder | Dear diary... | 오늘의 기록을 적어 보세요… | Write about today's entry... | Notes editor | 13 | 15 | 1.15 |
| K220 | notes.stopDecisionMessage | You have unsaved note changes. Review them before saving? | 저장하지 않은 메모 변경 사항이 있습니다. 저장하기 전에 확인할까요? | You have unsaved note changes. Do you want to review before saving? | Notes editor | 57 | 38 | 0.67 |
| K223 | otp.codeHint | Double tap to edit | 두 번 탭하여 편집하세요 | Double-tap to edit | One-time-code screen | 18 | 13 | 0.72 |
| K239 | planner.noMatch | No matches | 일치하는 항목이 없습니다 | No matching items | Day planner | 10 | 13 | 1.30 |
| K026 | app.name | Lifio | Lifio | Lifio | App name | 5 | 5 | 1.00 |
| K039 | catalogIcon.car.fill | Car | 자동차 | Car | Icon accessibility name | 3 | 3 | 1.00 |
| K042 | catalogIcon.cat | Cat | 고양이 | Cat | Icon accessibility name | 3 | 3 | 1.00 |
| K118 | common.ok | OK | 확인 | OK | Shared word | 2 | 2 | 1.00 |
| K216 | notes.editorCounter | %d/2000 | %d/2000 | %d/2000 | Notes editor | 7 | 7 | 1.00 |
| K218 | notes.editorSubtitle | %@ • %d/2000 | %@ • %d/2000 | %@ • %d/2000 | Notes editor | 12 | 12 | 1.00 |
| K244 | planner.title | My Day | 오늘 할 일 | Today's to-dos | Day planner | 6 | 6 | 1.00 |
| K264 | profile.versionDebugSuffix | Debug | Debug | Debug | Profile screen | 5 | 5 | 1.00 |
| K265 | profile.versionInternalSuffix | Internal | Internal | Internal | Profile screen | 8 | 8 | 1.00 |
| K182 | history.search.error.time | Check the time in \"%@\". Use HH:MM or HH:MM:SS (00:00–23:59). | “%@” 안의 시간을 확인하세요. HH:MM 또는 HH:MM:SS(00:00–23:59) 형식을 사용하세요. | Check the time in “%@”. Use HH:MM or HH:MM:SS (00:00–23:59). | History screen | 62 | 60 | 0.97 |
| K259 | profile.syncError | Sync failed. Try again. | 동기화하지 못했습니다. 다시 시도하세요. | Couldn't sync. Try again. | Profile screen | 23 | 22 | 0.96 |
