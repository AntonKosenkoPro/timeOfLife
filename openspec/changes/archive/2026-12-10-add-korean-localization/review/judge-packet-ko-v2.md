# Judge packet — Korean v2 (family C input; current ko.lproj candidates incl. K117 fix + deepseek v2 back-translation)

You are the reviewer adjudicating a Korean localization of a personal time-tracking app.
For EACH row compare SOURCE (English original), CANDIDATE (Korean translation), and BACK-TRANSLATION (independent English rendering of the candidate made without seeing the source).
Per row, emit exactly one verdict: PASS (accurate, natural, consistent), REVISE (usable but needs a fix — give the fixed Korean string), or BLOCK (wrong meaning, broken placeholder, impolite register, or violates the glossary — give reason + fixed Korean string).
Rules: placeholders (%@, %d, %1$d, %2$d, %lld, %ds) must match SOURCE in identity/type (positional reorder allowed); technical tokens (in:, started:, ended:, duration:, has:, AND/OR, -has:, HH:MM, YYYY-MM-DD, d/h/m/s units) stay English; register must be consistent polite 해요체 per the glossary; brand Lifio and Debug/Internal stay English.
Output a plain table with exactly four columns: ID | verdict | reason | fixed-candidate (empty when PASS). No other commentary.

| ID | Key | EN source | Candidate (Korean) | Back-translation | Context | EN len | KO len | Ratio |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| K001 | account.cleanupRetryConfirm | Clean up now | 지금 정리하기 | Clean up now | Account settings | 12 | 7 | 0.58 |
| K002 | account.cleanupRetryMessage | Your account was deleted, but some local data could not be removed. Retry cleanup now. | 계정은 삭제되었으나 일부 로컬 데이터가 남아 있습니다. 지금 정리를 다시 시도하세요. | The account was deleted, but some local data remains. Try cleaning up again now. | Account settings | 86 | 47 | 0.55 |
| K003 | account.cleanupRetryTitle | Finish account cleanup | 계정 정리 마무리하기 | Finish cleaning up the account | Account settings | 22 | 11 | 0.50 |
| K004 | account.deleteConfirm | Delete account and local data | 계정 및 로컬 데이터 삭제 | Delete account and local data | Account settings | 29 | 14 | 0.48 |
| K005 | account.deleteError | Could not delete your account. Please try again. | 계정을 삭제하지 못했습니다. 다시 시도하세요. | Couldn't delete the account. Try again. | Account settings | 48 | 25 | 0.52 |
| K006 | account.deleteFailedTitle | Couldn't delete account | 계정을 삭제하지 못했습니다 | Couldn't delete the account | Account settings | 23 | 14 | 0.61 |
| K007 | account.deleteLocalData | Delete local data | 로컬 데이터 삭제 | Delete local data | Account settings | 17 | 9 | 0.53 |
| K008 | account.deleteMessage | This permanently deletes your Lifio account and all synced entries, categories, and notes, and removes this account's data from this device. Your other devices will be signed out. | Lifio 계정과 동기화된 모든 기록, 카테고리, 메모를 영구적으로 삭제하고, 이 기기의 해당 계정 데이터를 제거합니다. 다른 기기에서는 로그아웃됩니다. | Permanently deletes all entries, categories, and notes synced with your Lifio account, and removes that account's data from this device. You will be signed out on other devices. | Account settings | 179 | 85 | 0.47 |
| K009 | account.deleteOffline | You are offline. Connect and try again. | 오프라인 상태입니다. 연결 후 다시 시도하세요. | You're offline. Connect and try again. | Account settings | 39 | 26 | 0.67 |
| K010 | account.deleteOfflineTitle | You're offline | 오프라인 상태입니다 | You're offline | Account settings | 14 | 10 | 0.71 |
| K011 | account.deleteTitle | Delete account and local data? | 계정과 로컬 데이터를 삭제할까요? | Delete the account and local data? | Account settings | 30 | 18 | 0.60 |
| K012 | account.deletingProgress | Deleting account… | 계정을 삭제하고 있습니다… | Deleting the account… | Account settings | 17 | 14 | 0.82 |
| K013 | account.identityFooter | Signing out keeps this device's data. Signing back in restores it. | 로그아웃해도 이 기기의 데이터는 유지되며, 다시 로그인하면 복원됩니다. | Signing out keeps this device's data, and it is restored when you sign in again. | Account settings | 66 | 39 | 0.59 |
| K014 | account.identitySection | Account | 계정 | Account | Account settings | 7 | 2 | 0.29 |
| K015 | account.pendingAppleUnlink | Account deleted. Apple authorization unlinking is still in progress and completes automatically. | 계정이 삭제되었습니다. Apple 인증 해제는 진행 중이며 자동으로 완료됩니다. | The account was deleted. Revoking Apple authorization is in progress and will complete automatically. | Account settings | 96 | 44 | 0.46 |
| K016 | account.permanentFooter | Permanently deletes your Lifio account and synced data, plus this account's data on this device. Your other devices will be signed out. | Lifio 계정과 동기화된 데이터를 영구적으로 삭제하고, 이 기기의 해당 계정 데이터도 삭제합니다. 다른 기기에서는 로그아웃됩니다. | Permanently deletes the data synced with your Lifio account, and also deletes that account's data from this device. You will be signed out on other devices. | Account settings | 135 | 73 | 0.54 |
| K017 | account.permanentSection | Permanent Deletion | 영구 삭제 | Delete permanently | Account settings | 18 | 5 | 0.28 |
| K018 | account.signOutConfirmMessage | You will be signed out on this device. Your data stays on this device and on the relay. | 이 기기에서 로그아웃됩니다. 데이터는 이 기기와 서버에 남아 있습니다. | You will be signed out on this device. The data remains on this device and on the server. | Account settings | 87 | 39 | 0.45 |
| K019 | account.signOutConfirmTitle | Sign out? | 로그아웃할까요? | Sign out? | Account settings | 9 | 8 | 0.89 |
| K020 | account.stillExists | Your account still exists. No data was deleted. | 계정이 그대로 있습니다. 삭제된 데이터가 없습니다. | The account is still there. No data was deleted. | Account settings | 47 | 28 | 0.60 |
| K021 | account.stillExistsTitle | Account still exists | 계정이 그대로 있습니다 | The account is still there | Account settings | 20 | 12 | 0.60 |
| K022 | account.thisDeviceFooter | Removes only this account's data from this device and signs you out. Synced data stays on the relay. | 이 계정의 데이터만 이 기기에서 삭제하고 로그아웃합니다. 동기화된 데이터는 서버에 남아 있습니다. | Deletes only this account's data from this device and signs you out. Synced data remains on the server. | Account settings | 100 | 54 | 0.54 |
| K023 | account.thisDeviceSection | This Device | 이 기기 | This device | Account settings | 11 | 4 | 0.36 |
| K024 | account.title | Account | 계정 | Account | Account settings | 7 | 2 | 0.29 |
| K025 | activity.savedWithDuration | Saved %@ | %@ 저장됨 | %@ saved | Live Activity end card | 8 | 6 | 0.75 |
| K026 | app.name | Lifio | Lifio | Lifio | App name | 5 | 5 | 1.00 |
| K027 | appleSignIn.error | Sign in with Apple failed. Please try again. | Apple로 로그인하지 못했습니다. 다시 시도하세요. | Couldn't sign in with Apple. Try again. | Sign in with Apple | 44 | 29 | 0.66 |
| K028 | appleSignIn.title | Sign in with Apple | Apple로 로그인 | Sign in with Apple | Sign in with Apple | 18 | 10 | 0.56 |
| K029 | authGate.title | Log in to start tracking | 기록을 시작하려면 로그인하세요 | Sign in to start tracking | Launch gate | 24 | 16 | 0.67 |
| K030 | catalogIcon.airplane | Airplane | 비행기 | Airplane | Icon accessibility name | 8 | 3 | 0.38 |
| K031 | catalogIcon.bed.double | Bed | 침대 | Bed | Icon accessibility name | 3 | 2 | 0.67 |
| K032 | catalogIcon.bicycle | Bicycle | 자전거 | Bicycle | Icon accessibility name | 7 | 3 | 0.43 |
| K033 | catalogIcon.bird | Bird | 새 | Bird | Icon accessibility name | 4 | 1 | 0.25 |
| K034 | catalogIcon.book | Book | 책 | Book | Icon accessibility name | 4 | 1 | 0.25 |
| K035 | catalogIcon.books | Books | 도서 | Books | Icon accessibility name | 5 | 2 | 0.40 |
| K036 | catalogIcon.brain.head.profile | Brain | 뇌 | Brain | Icon accessibility name | 5 | 1 | 0.20 |
| K037 | catalogIcon.briefcase | Briefcase | 서류 가방 | Briefcase | Icon accessibility name | 9 | 5 | 0.56 |
| K038 | catalogIcon.camera | Camera | 카메라 | Camera | Icon accessibility name | 6 | 3 | 0.50 |
| K039 | catalogIcon.car.fill | Car | 자동차 | Car | Icon accessibility name | 3 | 3 | 1.00 |
| K040 | catalogIcon.carrot | Carrot | 당근 | Carrot | Icon accessibility name | 6 | 2 | 0.33 |
| K041 | catalogIcon.cart | Shopping cart | 장바구니 | Shopping cart | Icon accessibility name | 13 | 4 | 0.31 |
| K042 | catalogIcon.cat | Cat | 고양이 | Cat | Icon accessibility name | 3 | 3 | 1.00 |
| K043 | catalogIcon.clock | Clock | 시계 | Clock | Icon accessibility name | 5 | 2 | 0.40 |
| K044 | catalogIcon.cup.and.saucer | Cup and saucer | 컵과 받침 | Cup and saucer | Icon accessibility name | 14 | 5 | 0.36 |
| K045 | catalogIcon.desktopcomputer | Desktop computer | 데스크톱 컴퓨터 | Desktop computer | Icon accessibility name | 16 | 8 | 0.50 |
| K046 | catalogIcon.dishwasher | Dishwasher | 식기세척기 | Dishwasher | Icon accessibility name | 10 | 5 | 0.50 |
| K047 | catalogIcon.dog | Dog | 개 | Dog | Icon accessibility name | 3 | 1 | 0.33 |
| K048 | catalogIcon.dryer | Dryer | 건조기 | Dryer | Icon accessibility name | 5 | 3 | 0.60 |
| K049 | catalogIcon.dumbbell | Dumbbell | 덤벨 | Dumbbell | Icon accessibility name | 8 | 2 | 0.25 |
| K050 | catalogIcon.figure.and.child.holdinghands | Family | 가족 | Family | Icon accessibility name | 6 | 2 | 0.33 |
| K051 | catalogIcon.figure.basketball | Basketball | 농구 | Basketball | Icon accessibility name | 10 | 2 | 0.20 |
| K052 | catalogIcon.figure.core.training | Core training | 코어 운동 | Core workout | Icon accessibility name | 13 | 5 | 0.38 |
| K053 | catalogIcon.figure.cycling | Cycling | 자전거 타기 | Cycling | Icon accessibility name | 7 | 6 | 0.86 |
| K054 | catalogIcon.figure.gymnastics | Gymnastics | 체조 | Gymnastics | Icon accessibility name | 10 | 2 | 0.20 |
| K055 | catalogIcon.figure.mindandbody | Mind and body | 마음과 몸 | Mind and body | Icon accessibility name | 13 | 5 | 0.38 |
| K056 | catalogIcon.figure.run | Running | 달리기 | Running | Icon accessibility name | 7 | 3 | 0.43 |
| K057 | catalogIcon.figure.soccer | Soccer | 축구 | Soccer | Icon accessibility name | 6 | 2 | 0.33 |
| K058 | catalogIcon.figure.strengthtraining | Strength training | 근력 운동 | Strength training | Icon accessibility name | 17 | 5 | 0.29 |
| K059 | catalogIcon.figure.swimming | Swimming | 수영 | Swimming | Icon accessibility name | 8 | 2 | 0.25 |
| K060 | catalogIcon.figure.tennis | Tennis | 테니스 | Tennis | Icon accessibility name | 6 | 3 | 0.50 |
| K061 | catalogIcon.figure.walk | Walking | 걷기 | Walking | Icon accessibility name | 7 | 2 | 0.29 |
| K062 | catalogIcon.figure.yoga | Yoga | 요가 | Yoga | Icon accessibility name | 4 | 2 | 0.50 |
| K063 | catalogIcon.film | Film | 영화 | Movie | Icon accessibility name | 4 | 2 | 0.50 |
| K064 | catalogIcon.fish | Fish | 물고기 | Fish | Icon accessibility name | 4 | 3 | 0.75 |
| K065 | catalogIcon.fork.knife | Fork and knife | 포크와 나이프 | Fork and knife | Icon accessibility name | 14 | 7 | 0.50 |
| K066 | catalogIcon.gamecontroller | Game controller | 게임 컨트롤러 | Game controller | Icon accessibility name | 15 | 7 | 0.47 |
| K067 | catalogIcon.graduationcap | Graduation cap | 학사모 | Graduation cap | Icon accessibility name | 14 | 3 | 0.21 |
| K068 | catalogIcon.guitar | Guitar | 기타 | Guitar | Icon accessibility name | 6 | 2 | 0.33 |
| K069 | catalogIcon.hammer | Hammer | 망치 | Hammer | Icon accessibility name | 6 | 2 | 0.33 |
| K070 | catalogIcon.heart | Heart | 하트 | Heart | Icon accessibility name | 5 | 2 | 0.40 |
| K071 | catalogIcon.house | House | 집 | House | Icon accessibility name | 5 | 1 | 0.20 |
| K072 | catalogIcon.keyboard | Keyboard | 키보드 | Keyboard | Icon accessibility name | 8 | 3 | 0.38 |
| K073 | catalogIcon.lamp.table | Table lamp | 탁상등 | Desk lamp | Icon accessibility name | 10 | 3 | 0.30 |
| K074 | catalogIcon.laptopcomputer | Laptop | 노트북 | Laptop | Icon accessibility name | 6 | 3 | 0.50 |
| K075 | catalogIcon.leaf | Leaf | 나뭇잎 | Leaf | Icon accessibility name | 4 | 3 | 0.75 |
| K076 | catalogIcon.moon.stars | Moon and stars | 달과 별 | Moon and stars | Icon accessibility name | 14 | 4 | 0.29 |
| K077 | catalogIcon.moon.zzz | Sleeping moon | 잠자는 달 | Sleeping moon | Icon accessibility name | 13 | 5 | 0.38 |
| K078 | catalogIcon.music.note | Music note | 음표 | Music note | Icon accessibility name | 10 | 2 | 0.20 |
| K079 | catalogIcon.musicalnotes | Music notes | 음표 | Music notes | Icon accessibility name | 11 | 2 | 0.18 |
| K080 | catalogIcon.paintbrush | Paintbrush | 붓 | Paintbrush | Icon accessibility name | 10 | 1 | 0.10 |
| K081 | catalogIcon.pawprint | Paw print | 발자국 | Footprints | Icon accessibility name | 9 | 3 | 0.33 |
| K082 | catalogIcon.pencil.and.ruler | Pencil and ruler | 연필과 자 | Pencil and ruler | Icon accessibility name | 16 | 5 | 0.31 |
| K083 | catalogIcon.person.2 | People | 사람들 | People | Icon accessibility name | 6 | 3 | 0.50 |
| K084 | catalogIcon.phone | Phone | 전화 | Phone | Icon accessibility name | 5 | 2 | 0.40 |
| K085 | catalogIcon.pill | Pill | 알약 | Pill | Icon accessibility name | 4 | 2 | 0.50 |
| K086 | catalogIcon.refrigerator | Refrigerator | 냉장고 | Refrigerator | Icon accessibility name | 12 | 3 | 0.25 |
| K087 | catalogIcon.shower | Shower | 샤워 | Shower | Icon accessibility name | 6 | 2 | 0.33 |
| K088 | catalogIcon.sofa | Sofa | 소파 | Sofa | Icon accessibility name | 4 | 2 | 0.50 |
| K089 | catalogIcon.sparkles | Sparkles | 반짝임 | Sparkles | Icon accessibility name | 8 | 3 | 0.38 |
| K090 | catalogIcon.stethoscope | Stethoscope | 청진기 | Stethoscope | Icon accessibility name | 11 | 3 | 0.27 |
| K091 | catalogIcon.stroller | Stroller | 유모차 | Stroller | Icon accessibility name | 8 | 3 | 0.38 |
| K092 | catalogIcon.tag | Tag | 태그 | Tag | Icon accessibility name | 3 | 2 | 0.67 |
| K093 | catalogIcon.teddybear | Teddy bear | 테디베어 | Teddy bear | Icon accessibility name | 10 | 4 | 0.40 |
| K094 | catalogIcon.tv | Television | 텔레비전 | Television | Icon accessibility name | 10 | 4 | 0.40 |
| K095 | catalogIcon.washer | Washer | 세탁기 | Washing machine | Icon accessibility name | 6 | 3 | 0.50 |
| K096 | category.nameRequired | Enter a category name. | 카테고리 이름을 입력하세요. | Enter a category name. | Starter category name | 22 | 15 | 0.68 |
| K097 | category.nameTooLong | Name must be at most 60 characters. | 이름은 60자 이하여야 합니다. | The name must be 60 characters or fewer. | Starter category name | 35 | 17 | 0.49 |
| K098 | category.seed.education | Education | 학습 | Study | Starter category name | 9 | 2 | 0.22 |
| K099 | category.seed.entertainment | Entertainment | 여가 | Leisure | Starter category name | 13 | 2 | 0.15 |
| K100 | category.seed.food | Food | 음식 | Food | Starter category name | 4 | 2 | 0.50 |
| K101 | category.seed.hobby | Hobby | 취미 | Hobby | Starter category name | 5 | 2 | 0.40 |
| K102 | category.seed.relax | Relax | 휴식 | Rest | Starter category name | 5 | 2 | 0.40 |
| K103 | category.seed.sleep | Sleep | 수면 | Sleep | Starter category name | 5 | 2 | 0.40 |
| K104 | category.seed.sport | Sport | 운동 | Exercise | Starter category name | 5 | 2 | 0.40 |
| K105 | category.seed.work | Work | 업무 | Work | Starter category name | 4 | 2 | 0.50 |
| K106 | categoryEditor.cancel | Cancel | 취소 | Cancel | Category editor | 6 | 2 | 0.33 |
| K107 | categoryEditor.confirmSaveLabel | Save category | 카테고리 저장 | Save category | Category editor | 13 | 7 | 0.54 |
| K108 | categoryEditor.createTitle | New category | 새 카테고리 | New category | Category editor | 12 | 6 | 0.50 |
| K109 | categoryEditor.delete | Delete category | 카테고리 삭제 | Delete category | Category editor | 15 | 7 | 0.47 |
| K110 | categoryEditor.dismissLabel | Close | 닫기 | Close | Category editor | 5 | 2 | 0.40 |
| K111 | categoryEditor.editTitle | Edit category | 카테고리 편집 | Edit category | Category editor | 13 | 7 | 0.54 |
| K112 | categoryEditor.iconLabel | Icon | 아이콘 | Icon | Category editor | 4 | 3 | 0.75 |
| K113 | categoryEditor.iconUnavailable | This icon is unavailable on this iOS version and is shown as a tag. | 이 아이콘은 이 iOS 버전에서 사용할 수 없어 태그로 표시됩니다. | This icon isn't available on this iOS version, so it is shown as a tag. | Category editor | 67 | 37 | 0.55 |
| K114 | categoryEditor.nameLabel | Name | 이름 | Name | Category editor | 4 | 2 | 0.50 |
| K115 | categoryEditor.namePlaceholder | e.g. Sport | 예: 운동 | e.g. Exercise | Category editor | 10 | 5 | 0.50 |
| K116 | categoryEditor.save | Save | 저장 | Save | Category editor | 4 | 2 | 0.50 |
| K117 | common.and | and | 및 | and | Shared word | 3 | 1 | 0.33 |
| K118 | common.ok | OK | 확인 | OK | Shared word | 2 | 2 | 1.00 |
| K119 | delete.category.confirm | Delete | 삭제 | Delete | Delete category confirm | 6 | 2 | 0.33 |
| K120 | delete.category.message | %@ will be untagged from all entries. Your entries are kept. You can shake to undo. | %@이(가) 모든 기록에서 해제됩니다. 기록은 유지됩니다. 흔들어서 실행 취소할 수 있습니다. | %@ will be removed from all entries. The entries are kept. You can shake to undo. | Delete category confirm | 83 | 52 | 0.63 |
| K121 | delete.category.title | Delete category? | 카테고리를 삭제할까요? | Delete this category? | Delete category confirm | 16 | 12 | 0.75 |
| K122 | emailEntry.email | Email | 이메일 | Email | Email entry screen | 5 | 3 | 0.60 |
| K123 | emailEntry.submit | Continue | 계속하기 | Continue | Email entry screen | 8 | 4 | 0.50 |
| K124 | emailEntry.subtitle | Enter your email and we’ll send you a one-time code. | 이메일을 입력하시면 일회용 코드를 보내드립니다. | Enter your email and we'll send you a one-time code. | Email entry screen | 52 | 26 | 0.50 |
| K125 | emailEntry.title | Continue with Email | 이메일로 계속하기 | Continue with email | Email entry screen | 19 | 9 | 0.47 |
| K126 | entry.categoriesLabel | Categories | 카테고리 | Category | Entry editor | 10 | 4 | 0.40 |
| K127 | entry.confirmAddLabel | Add entry | 기록 추가 | Add entry | Entry editor | 9 | 5 | 0.56 |
| K128 | entry.confirmSaveLabel | Save entry | 기록 저장 | Save entry | Entry editor | 10 | 5 | 0.50 |
| K129 | entry.deleteConfirm | Delete | 삭제 | Delete | Entry editor | 6 | 2 | 0.33 |
| K130 | entry.deleteMessage | This entry will be deleted. You can shake to undo. | 이 기록이 삭제됩니다. 흔들어서 실행 취소할 수 있습니다. | This entry will be deleted. You can shake to undo. | Entry editor | 50 | 32 | 0.64 |
| K131 | entry.deleteTitle | Delete this entry? | 이 기록을 삭제할까요? | Delete this entry? | Entry editor | 18 | 12 | 0.67 |
| K132 | entry.dismissLabel | Close | 닫기 | Close | Entry editor | 5 | 2 | 0.40 |
| K133 | entry.duration | Duration: %@ | 기간: %@ | Duration: %@ | Entry editor | 12 | 6 | 0.50 |
| K134 | entry.editTitle | Edit entry | 기록 편집 | Edit entry | Entry editor | 10 | 5 | 0.50 |
| K135 | entry.invalidInterval | End must be after Start | 종료 시간은 시작 시간보다 이후여야 합니다 | The end time must be later than the start time | Entry editor | 23 | 23 | 1.00 |
| K136 | entry.nameLabel | Name | 이름 | Name | Entry editor | 4 | 2 | 0.50 |
| K137 | entry.namePlaceholder | e.g. Gym | 예: 헬스 | e.g. Gym | Entry editor | 8 | 5 | 0.62 |
| K138 | entry.notesLabel | Notes | 메모 | Notes | Entry editor | 5 | 2 | 0.40 |
| K139 | entry.notesPlaceholder | Optional notes | 선택 메모 | Optional notes | Entry editor | 14 | 5 | 0.36 |
| K140 | entry.staleError | This entry changed elsewhere. Dismiss and reopen it, then try again. | 이 기록이 다른 곳에서 변경되었습니다. 닫았다가 다시 연 뒤 시도하세요. | This entry was changed elsewhere. Close and reopen it, then try again. | Entry editor | 68 | 40 | 0.59 |
| K141 | error.apple_not_configured | Sign in with Apple is temporarily unavailable. Please try again later. | Apple로 로그인을 일시적으로 사용할 수 없습니다. 나중에 다시 시도하세요. | Sign in with Apple is temporarily unavailable. Try again later. | Error message | 70 | 43 | 0.61 |
| K142 | error.categoryExists | A category with this name already exists. | 같은 이름의 카테고리가 이미 있습니다. | A category with the same name already exists. | Error message | 41 | 21 | 0.51 |
| K143 | error.conflict | Edited on another device. Showing the latest version. | 다른 기기에서 편집되었습니다. 최신 버전을 표시합니다. | It was edited on another device. Showing the latest version. | Error message | 53 | 30 | 0.57 |
| K144 | error.internal_error | The server encountered an error. Please try again. | 서버 오류가 발생했습니다. 다시 시도하세요. | A server error occurred. Try again. | Error message | 50 | 24 | 0.48 |
| K145 | error.invalid_apple_token | Sign in with Apple failed. Please try again. | Apple로 로그인하지 못했습니다. 다시 시도하세요. | Couldn't sign in with Apple. Try again. | Error message | 44 | 29 | 0.66 |
| K146 | error.invalid_body | Please check your input. | 입력 내용을 확인하세요. | Check your input. | Error message | 24 | 13 | 0.54 |
| K147 | error.invalid_otp | Incorrect code. Try again. | 코드가 올바르지 않습니다. 다시 시도하세요. | The code is incorrect. Try again. | Error message | 26 | 24 | 0.92 |
| K148 | error.invalid_refresh | Session expired. Please sign in again. | 세션이 만료되었습니다. 다시 로그인하세요. | Your session has expired. Sign in again. | Error message | 38 | 23 | 0.61 |
| K149 | error.invalid_request | Missing device information. Please update the app and try again. | 기기 정보가 없습니다. 앱을 업데이트한 뒤 다시 시도하세요. | Device information is missing. Update the app and try again. | Error message | 64 | 33 | 0.52 |
| K150 | error.localPersistence | Could not save locally. Please try again. | 로컬에 저장하지 못했습니다. 다시 시도하세요. | Couldn't save locally. Try again. | Error message | 41 | 25 | 0.61 |
| K151 | error.offline | You are offline. | 오프라인 상태입니다. | You're offline. | Error message | 16 | 11 | 0.69 |
| K152 | error.otp_attempts_exceeded | Too many attempts. Request a new code. | 시도 횟수가 너무 많습니다. 새 코드를 요청하세요. | Too many attempts. Request a new code. | Error message | 38 | 28 | 0.74 |
| K153 | error.otp_expired | This code has expired. Request a new one. | 이 코드는 만료되었습니다. 새 코드를 요청하세요. | This code has expired. Request a new code. | Error message | 41 | 27 | 0.66 |
| K154 | error.rate_limited | Too many attempts. Try again later. | 시도 횟수가 너무 많습니다. 나중에 다시 시도하세요. | Too many attempts. Try again later. | Error message | 35 | 29 | 0.83 |
| K155 | error.refresh_attempt_completed | Session already updated. Please try again. | 세션이 이미 업데이트되었습니다. 다시 시도하세요. | The session was already updated. Try again. | Error message | 42 | 27 | 0.64 |
| K156 | error.refresh_attempt_conflict | Sign-in conflict. Please try again. | 로그인 충돌이 발생했습니다. 다시 시도하세요. | A sign-in conflict occurred. Try again. | Error message | 35 | 25 | 0.71 |
| K157 | error.refresh_expired | Session expired. Please sign in again. | 세션이 만료되었습니다. 다시 로그인하세요. | Your session has expired. Sign in again. | Error message | 38 | 23 | 0.61 |
| K158 | error.token_reuse | Session invalidated for security. Please sign in again. | 보안상의 이유로 세션이 무효화되었습니다. 다시 로그인하세요. | Your session was invalidated for security reasons. Sign in again. | Error message | 55 | 33 | 0.60 |
| K159 | error.unauthorized | Session expired. Please sign in again. | 세션이 만료되었습니다. 다시 로그인하세요. | Your session has expired. Sign in again. | Error message | 38 | 23 | 0.61 |
| K160 | error.unknown | Something went wrong. Please try again. | 문제가 발생했습니다. 다시 시도하세요. | Something went wrong. Try again. | Error message | 39 | 21 | 0.54 |
| K161 | guest.deleteLocalData | Delete local data | 로컬 데이터 삭제 | Delete local data | Guest data settings | 17 | 9 | 0.53 |
| K162 | guest.deleteLocalDataConfirmMessage | This permanently deletes all time entries, tasks, categories, drafts, and pending local data on this device. No account is involved, so there is nothing to sync or recover afterwards. | 이 기기의 모든 시간 기록, 할 일, 카테고리, 임시 저장 내용 및 동기화 대기 중인 로컬 데이터를 영구적으로 삭제합니다. 계정이 연결되어 있지 않으므로 동기화하거나 복구할 수 없습니다. | Permanently deletes all time entries, to-dos, categories, drafts, and local data waiting to sync on this device. Since no account is connected, it can't be synced or recovered. | Guest data settings | 183 | 104 | 0.57 |
| K163 | guest.deleteLocalDataConfirmTitle | Delete local data? | 로컬 데이터를 삭제할까요? | Delete local data? | Guest data settings | 18 | 14 | 0.78 |
| K164 | history.day.today | Today | 오늘 | Today | History screen | 5 | 2 | 0.40 |
| K165 | history.day.yesterday | Yesterday | 어제 | Yesterday | History screen | 9 | 2 | 0.22 |
| K166 | history.emptySubtitle | Your completed sessions will form a timeline here. | 완료된 세션이 여기에 타임라인으로 표시됩니다. | Completed sessions are shown here as a timeline. | History screen | 50 | 25 | 0.50 |
| K167 | history.emptyTitle | Nothing here yet | 아직 내용이 없습니다 | Nothing here yet | History screen | 16 | 11 | 0.69 |
| K168 | history.hasNotes | has notes | 메모 있음 | Has note | History screen | 9 | 5 | 0.56 |
| K169 | history.inProgress | In progress | 진행 중 | In progress | History screen | 11 | 4 | 0.36 |
| K170 | history.logTime | Log time | 시간 기록 | Time entries | History screen | 8 | 5 | 0.62 |
| K171 | history.matching | matching | 일치 | Match | History screen | 8 | 2 | 0.25 |
| K172 | history.pull.offline | You're offline. Connect and try again. | 오프라인 상태입니다. 연결 후 다시 시도하세요. | You're offline. Connect and try again. | History screen | 38 | 26 | 0.68 |
| K173 | history.search.clear | Clear search | 검색 지우기 | Clear search | History screen | 12 | 6 | 0.50 |
| K174 | history.search.error.date | Check the date after \"%@\". Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ, or HH:MM. | “%@” 뒤의 날짜를 확인하세요. YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ 또는 HH:MM 형식을 사용하세요. | Check the date after “%@”. Use YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ, or HH:MM. | History screen | 76 | 71 | 0.93 |
| K175 | history.search.error.duration | Check the duration in \"%@\". Use d/h/m/s units, e.g. 1h, 90m, 2d5h (largest unit first). | “%@” 안의 기간을 확인하세요. d/h/m/s 단위를 사용하세요(예: 1h, 90m, 2d5h, 큰 단위부터). | Check the duration in “%@”. Use d/h/m/s units (e.g. 1h, 90m, 2d5h, largest unit first). | History screen | 89 | 63 | 0.71 |
| K176 | history.search.error.empty | Missing value after \"%@\". | “%@” 뒤에 값이 없습니다. | There is no value after “%@”. | History screen | 27 | 16 | 0.59 |
| K177 | history.search.error.has | Check has:\"%@\". Use has:notes or has:category (negate with -has:). | has:“%@”를 확인하세요. has:notes 또는 has:category를 사용하세요(-has:로 부정). | Check has:“%@”. Use has:notes or has:category (negate with -has:). | History screen | 68 | 61 | 0.90 |
| K178 | history.search.error.operator | Check \"%@\". Use AND/OR between groups; parentheses and negated qualifiers (except -has:notes and -has:category) are not supported. | “%@”를 확인하세요. 그룹 사이에는 AND/OR를 사용하세요. 괄호와 부정 한정자(-has:notes, -has:category 제외)는 지원되지 않습니다. | Check “%@”. Use AND/OR between groups. Parentheses and negated modifiers (other than -has:notes and -has:category) are not supported. | History screen | 132 | 88 | 0.67 |
| K179 | history.search.error.quote | Unfinished quote. Close every \" and use \\\" or \\\\ inside phrases. | 따옴표가 닫히지 않았습니다. 모든 \"를 닫고 구문 안에서는 \\\" 또는 \\\\를 사용하세요. | A quote is not closed. Close all \" and inside phrases use \\\" or \\\\. | History screen | 69 | 54 | 0.78 |
| K180 | history.search.error.range | Check the range \"%@\". Use A..B, A..*, or *..B with the earlier bound first. | 범위 “%@”를 확인하세요. A..B, A..*, *..B 형식을 사용하고 이른 경계를 먼저 쓰세요. | Check the range “%@”. Use the A..B, A..*, or *..B format and put the earlier bound first. | History screen | 77 | 56 | 0.73 |
| K181 | history.search.error.scope | Unknown field \"%@\". Use name, categories, or notes. | 알 수 없는 필드 “%@”입니다. name, categories, notes를 사용하세요. | Unknown field “%@”. Use name, categories, or notes. | History screen | 53 | 50 | 0.94 |
| K182 | history.search.error.time | Check the time in \"%@\". Use HH:MM or HH:MM:SS (00:00–23:59). | “%@” 안의 시간을 확인하세요. HH:MM 또는 HH:MM:SS(00:00–23:59) 형식을 사용하세요. | Check the time in “%@”. Use HH:MM or HH:MM:SS (00:00–23:59). | History screen | 62 | 60 | 0.97 |
| K183 | history.search.error.unknown | Unknown qualifier \"%@\". Use in:, started:, ended:, duration:, or has:. | 알 수 없는 한정자 “%@”입니다. in:, started:, ended:, duration:, has:를 사용하세요. | Unknown modifier “%@”. Use in:, started:, ended:, duration:, or has:. | History screen | 72 | 66 | 0.92 |
| K184 | history.search.hint | Example: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes | 예: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes | e.g. morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes | History screen | 83 | 77 | 0.93 |
| K185 | history.search.noResults | No matching entries | 일치하는 기록이 없습니다 | No matching entries | History screen | 19 | 13 | 0.68 |
| K186 | history.search.noResults.subtitle | Try different words or dates. | 다른 단어나 날짜로 시도해 보세요. | Try a different word or date. | History screen | 29 | 19 | 0.66 |
| K187 | history.search.notesLabel | Notes: | 메모: | Note: | History screen | 6 | 3 | 0.50 |
| K188 | history.search.prompt | Search entries by name and category | 이름과 카테고리로 기록 검색 | Search entries by name and category | History screen | 35 | 15 | 0.43 |
| K189 | history.syncError.title | Sync failed | 동기화 실패 | Sync failed | History screen | 11 | 6 | 0.55 |
| K190 | history.tracked | tracked | 기록됨 | Recorded | History screen | 7 | 3 | 0.43 |
| K191 | insights.empty.today | Nothing tracked today yet. | 오늘은 아직 기록이 없습니다. | No entries yet today. | Insights screen | 26 | 16 | 0.62 |
| K192 | insights.empty.week | Nothing tracked this week yet. | 이번 주에는 아직 기록이 없습니다. | No entries yet this week. | Insights screen | 30 | 19 | 0.63 |
| K193 | insights.emptySubtitle | Patterns emerge after you have tracked a little time. | 시간을 조금 기록하면 패턴이 나타납니다. | Track a little time and patterns will appear. | Insights screen | 53 | 22 | 0.42 |
| K194 | insights.emptyTitle | Nothing here yet | 아직 내용이 없습니다 | Nothing here yet | Insights screen | 16 | 11 | 0.69 |
| K195 | insights.footnote | An entry with several categories counts fully toward each. | 여러 카테고리가 있는 기록은 각 카테고리에 전체가 집계됩니다. | Entries with multiple categories are counted in full under each category. | Insights screen | 58 | 34 | 0.59 |
| K196 | insights.lens.activity | By activity | 활동별 | By activity | Insights screen | 11 | 3 | 0.27 |
| K197 | insights.lens.category | By category | 카테고리별 | By category | Insights screen | 11 | 5 | 0.45 |
| K198 | insights.noCategory | Without category | 카테고리 없음 | No category | Insights screen | 16 | 7 | 0.44 |
| K199 | insights.period.all | All time | 전체 기간 | All time | Insights screen | 8 | 5 | 0.62 |
| K200 | insights.period.today | Today | 오늘 | Today | Insights screen | 5 | 2 | 0.40 |
| K201 | insights.period.week | This week | 이번 주 | This week | Insights screen | 9 | 4 | 0.44 |
| K202 | logTime.cancel | Cancel | 취소 | Cancel | Log Time sheet | 6 | 2 | 0.33 |
| K203 | logTime.ends | Ends | 종료 | End | Log Time sheet | 4 | 2 | 0.50 |
| K204 | logTime.starts | Starts | 시작 | Start | Log Time sheet | 6 | 2 | 0.33 |
| K205 | logTime.title | Log Time | 시간 기록 | Time entry | Log Time sheet | 8 | 5 | 0.62 |
| K206 | manage.categories.add | Add category | 카테고리 추가 | Add category | Manage categories | 12 | 7 | 0.58 |
| K207 | manage.categories.editHint | Double-tap to edit. | 두 번 탭하여 편집하세요. | Double-tap to edit. | Manage categories | 19 | 14 | 0.74 |
| K208 | manage.categories.emptySubtitle | Add one to tag your entries. | 기록에 태그할 카테고리를 추가하세요. | Add categories to tag your entries. | Manage categories | 28 | 20 | 0.71 |
| K209 | manage.categories.emptyTitle | No categories yet | 아직 카테고리가 없습니다 | No categories yet | Manage categories | 17 | 13 | 0.76 |
| K210 | manage.categories.loading | Loading categories… | 카테고리를 불러오고 있습니다… | Loading categories… | Manage categories | 19 | 16 | 0.84 |
| K211 | manage.categories.rowA11y | Category | 카테고리 | Categories | Manage categories | 8 | 4 | 0.50 |
| K212 | manage.categories.title | Categories | 카테고리 | Category | Manage categories | 10 | 4 | 0.40 |
| K213 | name.clear | Clear name | 이름 지우기 | Clear name | Name picker | 10 | 6 | 0.60 |
| K214 | name.pickerNoMatchHint | No matches — Done will use “%@” as a new name. | 일치하는 항목이 없습니다 — 완료하면 “%@”을(를) 새 이름으로 사용합니다. | No matching items — when you finish, “%@” will be used as the new name. | Name picker | 46 | 43 | 0.93 |
| K215 | name.pickerTitle | Choose name | 이름 선택 | Choose name | Name picker | 11 | 5 | 0.45 |
| K216 | notes.editorCounter | %d/2000 | %d/2000 | %d/2000 | Notes editor | 7 | 7 | 1.00 |
| K217 | notes.editorPlaceholder | Dear diary... | 오늘의 기록을 적어보세요... | Write about today's entry... | Notes editor | 13 | 16 | 1.23 |
| K218 | notes.editorSubtitle | %@ • %d/2000 | %@ • %d/2000 | %@ • %d/2000 | Notes editor | 12 | 12 | 1.00 |
| K219 | notes.stopDecisionDiscard | Discard Changes | 변경 사항 버리기 | Discard changes | Notes editor | 15 | 9 | 0.60 |
| K220 | notes.stopDecisionMessage | You have unsaved note changes. Review them before saving? | 저장하지 않은 메모 변경 사항이 있습니다. 저장하기 전에 확인하시겠습니까? | You have unsaved note changes. Do you want to review before saving? | Notes editor | 57 | 41 | 0.72 |
| K221 | notes.stopDecisionReview | Review Notes | 메모 확인하기 | Review note | Notes editor | 12 | 7 | 0.58 |
| K222 | notes.stopDecisionTitle | Timer stopped | 타이머가 중지되었습니다 | The timer was stopped | Notes editor | 13 | 12 | 0.92 |
| K223 | otp.codeHint | Double tap to edit | 두 번 탭하여 편집하기 | Double-tap to edit | One-time-code screen | 18 | 12 | 0.67 |
| K224 | otp.codeLabel | One-time code, %d digits | 일회용 코드, %d자리 | One-time code, %d digits | One-time-code screen | 24 | 12 | 0.50 |
| K225 | otp.resend | Resend code | 코드 다시 보내기 | Resend code | One-time-code screen | 11 | 9 | 0.82 |
| K226 | otp.resendCountdown | Resend code in %ds | %ds 후에 코드 다시 보내기 | Resend code in %ds | One-time-code screen | 18 | 16 | 0.89 |
| K227 | otp.sentTo | Enter the 6-digit code sent to %@ | %@ 주소로 보낸 6자리 코드를 입력하세요 | Enter the 6-digit code sent to %@ | One-time-code screen | 33 | 23 | 0.70 |
| K228 | otp.title | Enter Code | 코드 입력 | Enter code | One-time-code screen | 10 | 5 | 0.50 |
| K229 | planner.add | Add | 추가 | Add | Day planner | 3 | 2 | 0.67 |
| K230 | planner.blockedStart | Stop the timer first. | 먼저 타이머를 중지하세요. | Stop the timer first. | Day planner | 21 | 14 | 0.67 |
| K231 | planner.composerPlaceholder | Add a task | 할 일 추가하기 | Add to-do | Day planner | 10 | 8 | 0.80 |
| K232 | planner.createTitle | New task | 새 할 일 | New to-do | Day planner | 8 | 5 | 0.62 |
| K233 | planner.deleteRunning | You can't delete the running task | 실행 중인 할 일은 삭제할 수 없습니다 | A running to-do can't be deleted | Day planner | 33 | 21 | 0.64 |
| K234 | planner.editorTitle | Edit task | 할 일 편집 | Edit to-do | Day planner | 9 | 6 | 0.67 |
| K235 | planner.emptyHint | No tasks yet. Add one below. | 아직 할 일이 없습니다. 아래에서 추가하세요. | No to-dos yet. Add one below. | Day planner | 28 | 25 | 0.89 |
| K236 | planner.inProgress | In progress | 진행 중 | In progress | Day planner | 11 | 4 | 0.36 |
| K237 | planner.markDone | Mark done | 완료로 표시 | Mark as done | Day planner | 9 | 6 | 0.67 |
| K238 | planner.nameTooLong | Name is too long (max %lld characters). | 이름이 너무 깁니다(최대 %lld자). | The name is too long (at most %lld characters). | Day planner | 39 | 21 | 0.54 |
| K239 | planner.noMatch | No matches | 일치하는 항목이 없습니다 | No matching items | Day planner | 10 | 13 | 1.30 |
| K240 | planner.progressLabel | Done %1$d of %2$d | %2$d개 중 %1$d개 완료 | %1$d of %2$d done | Day planner | 17 | 16 | 0.94 |
| K241 | planner.reopen | Reopen | 다시 열기 | Reopen | Day planner | 6 | 5 | 0.83 |
| K242 | planner.reorder | Reorder | 순서 변경 | Reorder | Day planner | 7 | 5 | 0.71 |
| K243 | planner.save | Save | 저장 | Save | Day planner | 4 | 2 | 0.50 |
| K244 | planner.title | My Day | 오늘 할 일 | Today's to-dos | Day planner | 6 | 6 | 1.00 |
| K245 | profile.account | Account | 계정 | Account | Profile screen | 7 | 2 | 0.29 |
| K246 | profile.categories | Categories | 카테고리 | Categories | Profile screen | 10 | 4 | 0.40 |
| K247 | profile.enableSync | Enable sync | 동기화 켜기 | Turn on sync | Profile screen | 11 | 6 | 0.55 |
| K248 | profile.eraseCancel | Cancel | 취소 | Cancel | Profile screen | 6 | 2 | 0.33 |
| K249 | profile.eraseConfirm | Erase | 지우기 | Erase | Profile screen | 5 | 3 | 0.60 |
| K250 | profile.eraseLocalData | Erase local data | 로컬 데이터 지우기 | Erase local data | Profile screen | 16 | 10 | 0.62 |
| K251 | profile.eraseLocalDataConfirmMessage | This permanently deletes all categories, entries, and pending sync data on this device, and signs you out. | 이 기기의 모든 카테고리, 기록 및 동기화 대기 데이터를 영구적으로 삭제하고 로그아웃합니다. | Permanently deletes all categories, entries, and data waiting to sync on this device, and signs you out. | Profile screen | 106 | 51 | 0.48 |
| K252 | profile.eraseLocalDataConfirmTitle | Erase local data? | 로컬 데이터를 지울까요? | Erase local data? | Profile screen | 17 | 13 | 0.76 |
| K253 | profile.guestFooter | Your history stays on this device until you enable sync. | 동기화를 켜기 전까지 기록은 이 기기에만 저장됩니다. | Until you turn on sync, entries are saved only on this device. | Profile screen | 56 | 29 | 0.52 |
| K254 | profile.lastSynced.ago | %@ ago | %@ 전 | %@ ago | Profile screen | 6 | 4 | 0.67 |
| K255 | profile.lastSynced.justNow | Less than a minute ago | 1분 이내 | Less than a minute | Profile screen | 22 | 5 | 0.23 |
| K256 | profile.onDevice | On This Device | 이 기기 | This device | Profile screen | 14 | 4 | 0.29 |
| K257 | profile.onDeviceFooter | Categories and time entries are stored on this device. Sync is optional. | 카테고리와 시간 기록은 이 기기에 저장됩니다. 동기화는 선택 사항입니다. | Categories and time entries are saved on this device. Sync is optional. | Profile screen | 72 | 40 | 0.56 |
| K258 | profile.signOut | Sign Out | 로그아웃 | Sign out | Profile screen | 8 | 4 | 0.50 |
| K259 | profile.syncError | Sync failed. Try again. | 동기화하지 못했습니다. 다시 시도하세요. | Couldn't sync. Try again. | Profile screen | 23 | 22 | 0.96 |
| K260 | profile.syncNow | Sync now | 지금 동기화 | Sync now | Profile screen | 8 | 6 | 0.75 |
| K261 | profile.syncedSuccessfully | Synced successfully | 동기화 완료 | Sync complete | Profile screen | 19 | 6 | 0.32 |
| K262 | profile.syncing | Syncing… | 동기화 중… | Syncing… | Profile screen | 8 | 6 | 0.75 |
| K263 | profile.title | Profile | 프로필 | Profile | Profile screen | 7 | 3 | 0.43 |
| K264 | profile.versionDebugSuffix | Debug | Debug | Debug | Profile screen | 5 | 5 | 1.00 |
| K265 | profile.versionInternalSuffix | Internal | Internal | Internal | Profile screen | 8 | 8 | 1.00 |
| K266 | signOut.cancel | Cancel | 취소 | Cancel | Sign-out confirmation | 6 | 2 | 0.33 |
| K267 | syncEnrollment.cancel | Cancel | 취소 | Cancel | Sync enrollment sheet | 6 | 2 | 0.33 |
| K268 | syncEnrollment.error.cancelled | Sync setup was cancelled. | 동기화 설정이 취소되었습니다. | Sync setup was canceled. | Sync enrollment sheet | 25 | 16 | 0.64 |
| K269 | syncEnrollment.error.inProgress | Sync setup is already in progress. | 동기화 설정이 이미 진행 중입니다. | Sync setup is already in progress. | Sync enrollment sheet | 34 | 19 | 0.56 |
| K270 | syncEnrollment.error.noDataset | There is no on-device history to import. | 가져올 기기 내 기록이 없습니다. | There are no on-device entries to import. | Sync enrollment sheet | 40 | 18 | 0.45 |
| K271 | syncEnrollment.error.preparation | Couldn’t prepare your account. Check your connection and try again. | 계정을 준비하지 못했습니다. 연결을 확인하고 다시 시도하세요. | Couldn't prepare the account. Check your connection and try again. | Sync enrollment sheet | 67 | 34 | 0.51 |
| K272 | syncEnrollment.error.unavailable | Sync setup is unavailable. Try again. | 동기화 설정을 사용할 수 없습니다. 다시 시도하세요. | Sync setup is unavailable. Try again. | Sync enrollment sheet | 37 | 29 | 0.78 |
| K273 | syncEnrollment.message | Your on-device history, categories and tasks are added to your account automatically. Existing account data is kept. | 이 기기의 기록, 카테고리, 할 일이 계정에 자동으로 추가됩니다. 기존 계정 데이터는 유지됩니다. | This device's entries, categories, and to-dos will be added to your account automatically. Existing account data is kept. | Sync enrollment sheet | 116 | 54 | 0.47 |
| K274 | syncEnrollment.preparing | Preparing your account… | 계정을 준비하고 있습니다… | Preparing your account… | Sync enrollment sheet | 23 | 14 | 0.61 |
| K275 | syncEnrollment.retry | Try again | 다시 시도 | Try again | Sync enrollment sheet | 9 | 5 | 0.56 |
| K276 | syncEnrollment.title | Enable sync | 동기화 켜기 | Turn on sync | Sync enrollment sheet | 11 | 6 | 0.55 |
| K277 | tab.history | History | 내역 | History | Tab bar | 7 | 2 | 0.29 |
| K278 | tab.insights | Insights | 인사이트 | Insights | Tab bar | 8 | 4 | 0.50 |
| K279 | tab.track | Track | 기록 | Track | Tab bar | 5 | 2 | 0.40 |
| K280 | timer.chooserRecent | Recent | 최근 | Recent | Track timer | 6 | 2 | 0.33 |
| K281 | timer.compactRunning | %@, timer running | %@, 타이머 실행 중 | %@, timer running | Track timer | 17 | 12 | 0.71 |
| K282 | timer.compactStop | Stop and save timer | 타이머 중지 및 저장 | Stop timer and save | Track timer | 19 | 11 | 0.58 |
| K283 | timer.idlePrompt | Enter an activity name to start | 시작하려면 활동 이름을 입력하세요 | Enter an activity name to start | Track timer | 31 | 18 | 0.58 |
| K284 | timer.namePlaceholder | What did you work on? | 무엇을 하셨나요? | What did you do? | Track timer | 21 | 9 | 0.43 |
| K285 | timer.ready | Ready | 준비됨 | Ready | Track timer | 5 | 3 | 0.60 |
| K286 | timer.recentsEmptyHint | Activities you track will appear here. | 기록한 활동이 여기에 표시됩니다. | Activities you track appear here. | Track timer | 38 | 18 | 0.47 |
| K287 | timer.running | Running | 실행 중 | Running | Track timer | 7 | 4 | 0.57 |
| K288 | timer.saved | Saved | 저장됨 | Saved | Track timer | 5 | 3 | 0.60 |
| K289 | timer.saving | Saving… | 저장 중… | Saving… | Track timer | 7 | 5 | 0.71 |
| K290 | timer.selectActivity | Select %@ | %@ 선택하기 | Choose %@ | Track timer | 9 | 7 | 0.78 |
| K291 | timer.start | Start | 시작 | Start | Track timer | 5 | 2 | 0.40 |
| K292 | timer.startConfirm | Confirm start time | 시작 시간 확인 | Confirm start time | Track timer | 18 | 8 | 0.44 |
| K293 | timer.startEditorTitle | Start time | 시작 시간 | Start time | Track timer | 10 | 5 | 0.50 |
| K294 | timer.startForward15 | Move start 15 minutes later | 시작 시간을 15분 늦추기 | Move start time back 15 minutes | Track timer | 27 | 14 | 0.52 |
| K295 | timer.startForward30 | Move start 30 minutes later | 시작 시간을 30분 늦추기 | Move start time back 30 minutes | Track timer | 27 | 14 | 0.52 |
| K296 | timer.startToday | Today | 오늘 | Today | Track timer | 5 | 2 | 0.40 |
| K297 | timer.startYesterday | Yesterday | 어제 | Yesterday | Track timer | 9 | 2 | 0.22 |
| K298 | timer.startedAt | Started %@ | %@에 시작 | Started at %@ | Track timer | 10 | 6 | 0.60 |
| K299 | timer.startedYesterday | Started yesterday %@ | 어제 %@에 시작 | Started yesterday at %@ | Track timer | 20 | 9 | 0.45 |
| K300 | timer.stop | Stop | 중지 | Stop | Track timer | 4 | 2 | 0.50 |
| K301 | timer.stopHint | Stops the timer and saves the entry | 타이머를 중지하고 기록을 저장합니다 | Stops the timer and saves the entry | Track timer | 35 | 19 | 0.54 |
| K302 | track.resumeDormant | Resume %@ | %@ 계속하기 | Continue %@ | Track resume banner | 9 | 7 | 0.78 |
| K303 | undo.notSelected | Not selected | 선택되지 않음 | Not selected | Accessibility selection state | 12 | 7 | 0.58 |
| K304 | undo.selected | Selected | 선택됨 | Selected | Accessibility selection state | 8 | 3 | 0.38 |
| K305 | undo.selectedPosition | Selected, %d of %d | 선택됨, %1$d / %2$d | Selected, %1$d / %2$d | Accessibility selection state | 18 | 16 | 0.89 |
| K306 | validation.email.prefix | Email must | 이메일은 | The email | Validation message | 10 | 4 | 0.40 |
| K307 | validation.email.rule.invalid | be a valid email address | 유효한 이메일 주소여야 합니다 | must be a valid email address | Validation message | 24 | 16 | 0.67 |
| K308 | validation.email.rule.tooLong | be at most 254 characters | 254자 이하여야 합니다 | must be 254 characters or fewer | Validation message | 25 | 13 | 0.52 |
| K309 | validation.emailEmpty | Email is required. | 이메일을 입력하세요. | Enter your email. | Validation message | 18 | 11 | 0.61 |
| K310 | validation.otp.prefix | Code must | 코드는 | The code | Validation message | 9 | 3 | 0.33 |
| K311 | validation.otp.rule.invalid | be a 6-digit code | 6자리 코드여야 합니다 | must be a 6-digit code | Validation message | 17 | 12 | 0.71 |
| K312 | validation.otpEmpty | Enter the code. | 코드를 입력하세요. | Enter the code. | Validation message | 15 | 10 | 0.67 |
| K313 | welcome.continueWithEmail | Continue with Email | 이메일로 계속하기 | Continue with email | Welcome screen | 19 | 9 | 0.47 |
| K314 | welcome.guestAction | Continue without an account | 계정 없이 계속하기 | Continue without an account | Welcome screen | 27 | 10 | 0.37 |
| K315 | welcome.syncOptionalNote | An account is only needed to sync across devices. | 계정은 기기 간 동기화에만 필요합니다. | An account is only needed to sync across devices. | Welcome screen | 49 | 21 | 0.43 |
| K316 | welcome.tagline | Personal time tracker. | 개인 시간 기록 앱. | A personal time-tracking app. | Welcome screen | 22 | 11 | 0.50 |
