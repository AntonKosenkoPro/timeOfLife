# Blind back-translation packet — Korean (family B input)

You are translating candidate strings for a personal time-tracking app into English.
For EACH row: write the most natural English rendering of the CANDIDATE column only.
Rules: use ONLY the candidate and its context; do NOT guess any original wording.
Output a plain table with exactly two columns: ID | back-translation. No commentary, no extra rows.
Placeholders such as %@, %d, %1$d, %lld and technical tokens (in:, started:, AND/OR, HH:MM, URLs, emoji-free codes) must be preserved verbatim in place.

| ID | Area context | Element | Candidate (Korean) |
| --- | --- | --- | --- |
| K001 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 지금 정리하기 |
| K002 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정은 삭제되었으나 일부 로컬 데이터가 남아 있습니다. 지금 정리를 다시 시도하세요. |
| K003 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정 정리 마무리하기 |
| K004 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정 및 로컬 데이터 삭제 |
| K005 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정을 삭제하지 못했습니다. 다시 시도하세요. |
| K006 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정을 삭제하지 못했습니다 |
| K007 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 로컬 데이터 삭제 |
| K008 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | Lifio 계정과 동기화된 모든 기록, 카테고리, 메모를 영구적으로 삭제하고, 이 기기의 해당 계정 데이터를 제거합니다. 다른 기기에서는 로그아웃됩니다. |
| K009 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 오프라인 상태입니다. 연결 후 다시 시도하세요. |
| K010 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 오프라인 상태입니다 |
| K011 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정과 로컬 데이터를 삭제할까요? |
| K012 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정을 삭제하고 있습니다… |
| K013 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 로그아웃해도 이 기기의 데이터는 유지되며, 다시 로그인하면 복원됩니다. |
| K014 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정 |
| K015 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정이 삭제되었습니다. Apple 인증 해제는 진행 중이며 자동으로 완료됩니다. |
| K016 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | Lifio 계정과 동기화된 데이터를 영구적으로 삭제하고, 이 기기의 해당 계정 데이터도 삭제합니다. 다른 기기에서는 로그아웃됩니다. |
| K017 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 영구 삭제 |
| K018 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 이 기기에서 로그아웃됩니다. 데이터는 이 기기와 서버에 남아 있습니다. |
| K019 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 로그아웃할까요? |
| K020 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정이 그대로 있습니다. 삭제된 데이터가 없습니다. |
| K021 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정이 그대로 있습니다 |
| K022 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 이 계정의 데이터만 이 기기에서 삭제하고 로그아웃합니다. 동기화된 데이터는 서버에 남아 있습니다. |
| K023 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 이 기기 |
| K024 | Account management settings: data deletion, sign-out, and identity sections (titles, explanations, progress, and error states). | interface text | 계정 |
| K025 | System Live Activity end card shown when a timer completes. | interface text | %@ 저장됨 |
| K026 | Application identity: the product name as shown by the operating system (home screen, settings). | interface text | Lifio |
| K027 | Platform sign-in button and its failure message. | button or action label | Apple로 로그인하지 못했습니다. 다시 시도하세요. |
| K028 | Platform sign-in button and its failure message. | button or action label | Apple로 로그인 |
| K029 | Access gate heading shown when the app requires authentication before tracking. | heading text | 기록을 시작하려면 로그인하세요 |
| K030 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 비행기 |
| K031 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 침대 |
| K032 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 자전거 |
| K033 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 새 |
| K034 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 책 |
| K035 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 도서 |
| K036 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 뇌 |
| K037 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 서류 가방 |
| K038 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 카메라 |
| K039 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 자동차 |
| K040 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 당근 |
| K041 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 장바구니 |
| K042 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 고양이 |
| K043 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 시계 |
| K044 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 컵과 받침 |
| K045 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 데스크톱 컴퓨터 |
| K046 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 식기세척기 |
| K047 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 개 |
| K048 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 건조기 |
| K049 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 덤벨 |
| K050 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 가족 |
| K051 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 농구 |
| K052 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 코어 운동 |
| K053 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 자전거 타기 |
| K054 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 체조 |
| K055 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 마음과 몸 |
| K056 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 달리기 |
| K057 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 축구 |
| K058 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 근력 운동 |
| K059 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 수영 |
| K060 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 테니스 |
| K061 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 걷기 |
| K062 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 요가 |
| K063 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 영화 |
| K064 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 물고기 |
| K065 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 포크와 나이프 |
| K066 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 게임 컨트롤러 |
| K067 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 학사모 |
| K068 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 기타 |
| K069 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 망치 |
| K070 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 하트 |
| K071 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 집 |
| K072 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 키보드 |
| K073 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 탁상등 |
| K074 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 노트북 |
| K075 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 나뭇잎 |
| K076 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 달과 별 |
| K077 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 잠자는 달 |
| K078 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 음표 |
| K079 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 음표 |
| K080 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 붓 |
| K081 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 발자국 |
| K082 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 연필과 자 |
| K083 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 사람들 |
| K084 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 전화 |
| K085 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 알약 |
| K086 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 냉장고 |
| K087 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 샤워 |
| K088 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 소파 |
| K089 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 반짝임 |
| K090 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 청진기 |
| K091 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 유모차 |
| K092 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 태그 |
| K093 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 테디베어 |
| K094 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 텔레비전 |
| K095 | VoiceOver accessibility label for a category icon in the icon picker. | accessibility label | 세탁기 |
| K096 | Default category name offered when a new dataset is first created. | interface text | 카테고리 이름을 입력하세요. |
| K097 | Default category name offered when a new dataset is first created. | interface text | 이름은 60자 이하여야 합니다. |
| K098 | Default category name offered when a new dataset is first created. | interface text | 학습 |
| K099 | Default category name offered when a new dataset is first created. | interface text | 여가 |
| K100 | Default category name offered when a new dataset is first created. | interface text | 음식 |
| K101 | Default category name offered when a new dataset is first created. | interface text | 취미 |
| K102 | Default category name offered when a new dataset is first created. | interface text | 휴식 |
| K103 | Default category name offered when a new dataset is first created. | interface text | 수면 |
| K104 | Default category name offered when a new dataset is first created. | interface text | 운동 |
| K105 | Default category name offered when a new dataset is first created. | interface text | 업무 |
| K106 | Category creation and editing sheet (titles, field labels, example text, save and delete actions). | interface text | 취소 |
| K107 | Category creation and editing sheet (titles, field labels, example text, save and delete actions). | interface text | 카테고리 저장 |
| K108 | Category creation and editing sheet (titles, field labels, example text, save and delete actions). | interface text | 새 카테고리 |
| K109 | Category creation and editing sheet (titles, field labels, example text, save and delete actions). | interface text | 카테고리 삭제 |
| K110 | Category creation and editing sheet (titles, field labels, example text, save and delete actions). | interface text | 닫기 |
| K111 | Category creation and editing sheet (titles, field labels, example text, save and delete actions). | interface text | 카테고리 편집 |
| K112 | Category creation and editing sheet (titles, field labels, example text, save and delete actions). | interface text | 아이콘 |
| K113 | Category creation and editing sheet (titles, field labels, example text, save and delete actions). | interface text | 이 아이콘은 이 iOS 버전에서 사용할 수 없어 태그로 표시됩니다. |
| K114 | Category creation and editing sheet (titles, field labels, example text, save and delete actions). | interface text | 이름 |
| K115 | Category creation and editing sheet (titles, field labels, example text, save and delete actions). | interface text | 예: 운동 |
| K116 | Category creation and editing sheet (titles, field labels, example text, save and delete actions). | interface text | 저장 |
| K117 | Common short word reused across screens. | interface text |  및  |
| K118 | Common short word reused across screens. | interface text | 확인 |
| K119 | Confirmation dialog for deleting a category (title, explanation of untagging, confirm action). | interface text | 삭제 |
| K120 | Confirmation dialog for deleting a category (title, explanation of untagging, confirm action). | interface text | %@이(가) 모든 기록에서 해제됩니다. 기록은 유지됩니다. 흔들어서 실행 취소할 수 있습니다. |
| K121 | Confirmation dialog for deleting a category (title, explanation of untagging, confirm action). | interface text | 카테고리를 삭제할까요? |
| K122 | Email address entry step of the passwordless login: heading, field label, explanation, submit action. | interface text | 이메일 |
| K123 | Email address entry step of the passwordless login: heading, field label, explanation, submit action. | interface text | 계속하기 |
| K124 | Email address entry step of the passwordless login: heading, field label, explanation, submit action. | interface text | 이메일을 입력하시면 일회용 코드를 보내드립니다. |
| K125 | Email address entry step of the passwordless login: heading, field label, explanation, submit action. | interface text | 이메일로 계속하기 |
| K126 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 카테고리 |
| K127 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 기록 추가 |
| K128 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 기록 저장 |
| K129 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 삭제 |
| K130 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 이 기록이 삭제됩니다. 흔들어서 실행 취소할 수 있습니다. |
| K131 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 이 기록을 삭제할까요? |
| K132 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 닫기 |
| K133 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 기간: %@ |
| K134 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 기록 편집 |
| K135 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 종료 시간은 시작 시간보다 이후여야 합니다 |
| K136 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 이름 |
| K137 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 예: 헬스 |
| K138 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 메모 |
| K139 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 선택 메모 |
| K140 | Time-entry editing form: field labels, example text, duration line, save and delete actions, validation errors. | interface text | 이 기록이 다른 곳에서 변경되었습니다. 닫았다가 다시 연 뒤 시도하세요. |
| K141 | Error message after a failed operation. | error message after a failed operation | Apple로 로그인을 일시적으로 사용할 수 없습니다. 나중에 다시 시도하세요. |
| K142 | Error message after a failed operation. | error message after a failed operation | 같은 이름의 카테고리가 이미 있습니다. |
| K143 | Error message after a failed operation. | error message after a failed operation | 다른 기기에서 편집되었습니다. 최신 버전을 표시합니다. |
| K144 | Error message after a failed operation. | error message after a failed operation | 서버 오류가 발생했습니다. 다시 시도하세요. |
| K145 | Error message after a failed operation. | error message after a failed operation | Apple로 로그인하지 못했습니다. 다시 시도하세요. |
| K146 | Error message after a failed operation. | error message after a failed operation | 입력 내용을 확인하세요. |
| K147 | Error message after a failed operation. | error message after a failed operation | 코드가 올바르지 않습니다. 다시 시도하세요. |
| K148 | Error message after a failed operation. | error message after a failed operation | 세션이 만료되었습니다. 다시 로그인하세요. |
| K149 | Error message after a failed operation. | error message after a failed operation | 기기 정보가 없습니다. 앱을 업데이트한 뒤 다시 시도하세요. |
| K150 | Error message after a failed operation. | error message after a failed operation | 로컬에 저장하지 못했습니다. 다시 시도하세요. |
| K151 | Error message after a failed operation. | error message after a failed operation | 오프라인 상태입니다. |
| K152 | Error message after a failed operation. | error message after a failed operation | 시도 횟수가 너무 많습니다. 새 코드를 요청하세요. |
| K153 | Error message after a failed operation. | error message after a failed operation | 이 코드는 만료되었습니다. 새 코드를 요청하세요. |
| K154 | Error message after a failed operation. | error message after a failed operation | 시도 횟수가 너무 많습니다. 나중에 다시 시도하세요. |
| K155 | Error message after a failed operation. | error message after a failed operation | 세션이 이미 업데이트되었습니다. 다시 시도하세요. |
| K156 | Error message after a failed operation. | error message after a failed operation | 로그인 충돌이 발생했습니다. 다시 시도하세요. |
| K157 | Error message after a failed operation. | error message after a failed operation | 세션이 만료되었습니다. 다시 로그인하세요. |
| K158 | Error message after a failed operation. | error message after a failed operation | 보안상의 이유로 세션이 무효화되었습니다. 다시 로그인하세요. |
| K159 | Error message after a failed operation. | error message after a failed operation | 세션이 만료되었습니다. 다시 로그인하세요. |
| K160 | Error message after a failed operation. | error message after a failed operation | 문제가 발생했습니다. 다시 시도하세요. |
| K161 | Local-only data management for users without an account (titles and irreversible-deletion explanation). | interface text | 로컬 데이터 삭제 |
| K162 | Local-only data management for users without an account (titles and irreversible-deletion explanation). | interface text | 이 기기의 모든 시간 기록, 할 일, 카테고리, 임시 저장 내용 및 동기화 대기 중인 로컬 데이터를 영구적으로 삭제합니다. 계정이 연결되어 있지 않으므로 동기화하거나 복구할 수 없습니다. |
| K163 | Local-only data management for users without an account (titles and irreversible-deletion explanation). | interface text | 로컬 데이터를 삭제할까요? |
| K164 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 오늘 |
| K165 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 어제 |
| K166 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 완료된 세션이 여기에 타임라인으로 표시됩니다. |
| K167 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 아직 내용이 없습니다 |
| K168 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 메모 있음 |
| K169 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 진행 중 |
| K170 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 시간 기록 |
| K171 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 일치 |
| K172 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 오프라인 상태입니다. 연결 후 다시 시도하세요. |
| K173 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 검색 지우기 |
| K174 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | “%@” 뒤의 날짜를 확인하세요. YYYY-MM-DD, YYYY-MM-DDTHH:MM:SSZ 또는 HH:MM 형식을 사용하세요. |
| K175 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | “%@” 안의 기간을 확인하세요. d/h/m/s 단위를 사용하세요(예: 1h, 90m, 2d5h, 큰 단위부터). |
| K176 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | “%@” 뒤에 값이 없습니다. |
| K177 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | has:“%@”를 확인하세요. has:notes 또는 has:category를 사용하세요(-has:로 부정). |
| K178 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | “%@”를 확인하세요. 그룹 사이에는 AND/OR를 사용하세요. 괄호와 부정 한정자(-has:notes, -has:category 제외)는 지원되지 않습니다. |
| K179 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 따옴표가 닫히지 않았습니다. 모든 \"를 닫고 구문 안에서는 \\\" 또는 \\\\를 사용하세요. |
| K180 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 범위 “%@”를 확인하세요. A..B, A..*, *..B 형식을 사용하고 이른 경계를 먼저 쓰세요. |
| K181 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 알 수 없는 필드 “%@”입니다. name, categories, notes를 사용하세요. |
| K182 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | “%@” 안의 시간을 확인하세요. HH:MM 또는 HH:MM:SS(00:00–23:59) 형식을 사용하세요. |
| K183 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 알 수 없는 한정자 “%@”입니다. in:, started:, ended:, duration:, has:를 사용하세요. |
| K184 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 예: morning gym in:name,notes started:2026-10-01..2026-10-31 OR swim has:notes |
| K185 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 일치하는 기록이 없습니다 |
| K186 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 다른 단어나 날짜로 시도해 보세요. |
| K187 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 메모: |
| K188 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 이름과 카테고리로 기록 검색 |
| K189 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 동기화 실패 |
| K190 | History list of committed time entries: day labels, empty states, search field, search diagnostics, sync and offline notices. | interface text | 기록됨 |
| K191 | Aggregated statistics screen: time periods, grouping options, empty states, explanatory footnote. | interface text | 오늘은 아직 기록이 없습니다. |
| K192 | Aggregated statistics screen: time periods, grouping options, empty states, explanatory footnote. | interface text | 이번 주에는 아직 기록이 없습니다. |
| K193 | Aggregated statistics screen: time periods, grouping options, empty states, explanatory footnote. | interface text | 시간을 조금 기록하면 패턴이 나타납니다. |
| K194 | Aggregated statistics screen: time periods, grouping options, empty states, explanatory footnote. | interface text | 아직 내용이 없습니다 |
| K195 | Aggregated statistics screen: time periods, grouping options, empty states, explanatory footnote. | interface text | 여러 카테고리가 있는 기록은 각 카테고리에 전체가 집계됩니다. |
| K196 | Aggregated statistics screen: time periods, grouping options, empty states, explanatory footnote. | interface text | 활동별 |
| K197 | Aggregated statistics screen: time periods, grouping options, empty states, explanatory footnote. | interface text | 카테고리별 |
| K198 | Aggregated statistics screen: time periods, grouping options, empty states, explanatory footnote. | interface text | 카테고리 없음 |
| K199 | Aggregated statistics screen: time periods, grouping options, empty states, explanatory footnote. | interface text | 전체 기간 |
| K200 | Aggregated statistics screen: time periods, grouping options, empty states, explanatory footnote. | interface text | 오늘 |
| K201 | Aggregated statistics screen: time periods, grouping options, empty states, explanatory footnote. | interface text | 이번 주 |
| K202 | Manual time-logging sheet: titles, start/end labels, cancel action. | interface text | 취소 |
| K203 | Manual time-logging sheet: titles, start/end labels, cancel action. | interface text | 종료 |
| K204 | Manual time-logging sheet: titles, start/end labels, cancel action. | interface text | 시작 |
| K205 | Manual time-logging sheet: titles, start/end labels, cancel action. | interface text | 시간 기록 |
| K206 | Category list management screen: titles, empty states, loading text, add action, edit hint, row label. | interface text | 카테고리 추가 |
| K207 | Category list management screen: titles, empty states, loading text, add action, edit hint, row label. | interface text | 두 번 탭하여 편집하세요. |
| K208 | Category list management screen: titles, empty states, loading text, add action, edit hint, row label. | interface text | 기록에 태그할 카테고리를 추가하세요. |
| K209 | Category list management screen: titles, empty states, loading text, add action, edit hint, row label. | interface text | 아직 카테고리가 없습니다 |
| K210 | Category list management screen: titles, empty states, loading text, add action, edit hint, row label. | interface text | 카테고리를 불러오고 있습니다… |
| K211 | Category list management screen: titles, empty states, loading text, add action, edit hint, row label. | interface text | 카테고리 |
| K212 | Category list management screen: titles, empty states, loading text, add action, edit hint, row label. | interface text | 카테고리 |
| K213 | Shared name-selection sheet: title, clear action, no-match hint that reuses the typed text. | interface text | 이름 지우기 |
| K214 | Shared name-selection sheet: title, clear action, no-match hint that reuses the typed text. | interface text | 일치하는 항목이 없습니다 — 완료하면 “%@”을(를) 새 이름으로 사용합니다. |
| K215 | Shared name-selection sheet: title, clear action, no-match hint that reuses the typed text. | interface text | 이름 선택 |
| K216 | Note-taking editor: placeholder, character counter, timer-stopped decision prompts. | interface text | %d/2000 |
| K217 | Note-taking editor: placeholder, character counter, timer-stopped decision prompts. | interface text | 오늘의 기록을 적어보세요... |
| K218 | Note-taking editor: placeholder, character counter, timer-stopped decision prompts. | interface text | %@ • %d/2000 |
| K219 | Note-taking editor: placeholder, character counter, timer-stopped decision prompts. | interface text | 변경 사항 버리기 |
| K220 | Note-taking editor: placeholder, character counter, timer-stopped decision prompts. | interface text | 저장하지 않은 메모 변경 사항이 있습니다. 저장하기 전에 확인하시겠습니까? |
| K221 | Note-taking editor: placeholder, character counter, timer-stopped decision prompts. | interface text | 메모 확인하기 |
| K222 | Note-taking editor: placeholder, character counter, timer-stopped decision prompts. | interface text | 타이머가 중지되었습니다 |
| K223 | One-time-code entry step: heading, instruction naming the destination, resend action with countdown, screen-reader descriptions. | interface text | 두 번 탭하여 편집하기 |
| K224 | One-time-code entry step: heading, instruction naming the destination, resend action with countdown, screen-reader descriptions. | interface text | 일회용 코드, %d자리 |
| K225 | One-time-code entry step: heading, instruction naming the destination, resend action with countdown, screen-reader descriptions. | interface text | 코드 다시 보내기 |
| K226 | One-time-code entry step: heading, instruction naming the destination, resend action with countdown, screen-reader descriptions. | interface text | %ds 후에 코드 다시 보내기 |
| K227 | One-time-code entry step: heading, instruction naming the destination, resend action with countdown, screen-reader descriptions. | interface text | %@ 주소로 보낸 6자리 코드를 입력하세요 |
| K228 | One-time-code entry step: heading, instruction naming the destination, resend action with countdown, screen-reader descriptions. | interface text | 코드 입력 |
| K229 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 추가 |
| K230 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 먼저 타이머를 중지하세요. |
| K231 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 할 일 추가하기 |
| K232 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 새 할 일 |
| K233 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 실행 중인 할 일은 삭제할 수 없습니다 |
| K234 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 할 일 편집 |
| K235 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 아직 할 일이 없습니다. 아래에서 추가하세요. |
| K236 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 진행 중 |
| K237 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 완료로 표시 |
| K238 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 이름이 너무 깁니다(최대 %lld자). |
| K239 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 일치하는 항목이 없습니다 |
| K240 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | %2$d개 중 %1$d개 완료 |
| K241 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 다시 열기 |
| K242 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 순서 변경 |
| K243 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 저장 |
| K244 | Day-planner task list: composer placeholder, task actions, empty hints, running-task guards, progress line with two counts. | interface text | 오늘 할 일 |
| K245 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 계정 |
| K246 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 카테고리 |
| K247 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 동기화 켜기 |
| K248 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 취소 |
| K249 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 지우기 |
| K250 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 로컬 데이터 지우기 |
| K251 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 이 기기의 모든 카테고리, 기록 및 동기화 대기 데이터를 영구적으로 삭제하고 로그아웃합니다. |
| K252 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 로컬 데이터를 지울까요? |
| K253 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 동기화를 켜기 전까지 기록은 이 기기에만 저장됩니다. |
| K254 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | %@ 전 |
| K255 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 1분 이내 |
| K256 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 이 기기 |
| K257 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 카테고리와 시간 기록은 이 기기에 저장됩니다. 동기화는 선택 사항입니다. |
| K258 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 로그아웃 |
| K259 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 동기화하지 못했습니다. 다시 시도하세요. |
| K260 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 지금 동기화 |
| K261 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 동기화 완료 |
| K262 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 동기화 중… |
| K263 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | 프로필 |
| K264 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | Debug |
| K265 | Profile and settings screen: section titles, sync status lines, data-erase and sign-out actions. | interface text | Internal |
| K266 | Sign-out confirmation dialog action. | button or action label | 취소 |
| K267 | Optional data-sync enrollment sheet: explanation, progress, retry and error states. | interface text | 취소 |
| K268 | Optional data-sync enrollment sheet: explanation, progress, retry and error states. | interface text | 동기화 설정이 취소되었습니다. |
| K269 | Optional data-sync enrollment sheet: explanation, progress, retry and error states. | interface text | 동기화 설정이 이미 진행 중입니다. |
| K270 | Optional data-sync enrollment sheet: explanation, progress, retry and error states. | interface text | 가져올 기기 내 기록이 없습니다. |
| K271 | Optional data-sync enrollment sheet: explanation, progress, retry and error states. | interface text | 계정을 준비하지 못했습니다. 연결을 확인하고 다시 시도하세요. |
| K272 | Optional data-sync enrollment sheet: explanation, progress, retry and error states. | interface text | 동기화 설정을 사용할 수 없습니다. 다시 시도하세요. |
| K273 | Optional data-sync enrollment sheet: explanation, progress, retry and error states. | interface text | 이 기기의 기록, 카테고리, 할 일이 계정에 자동으로 추가됩니다. 기존 계정 데이터는 유지됩니다. |
| K274 | Optional data-sync enrollment sheet: explanation, progress, retry and error states. | interface text | 계정을 준비하고 있습니다… |
| K275 | Optional data-sync enrollment sheet: explanation, progress, retry and error states. | interface text | 다시 시도 |
| K276 | Optional data-sync enrollment sheet: explanation, progress, retry and error states. | interface text | 동기화 켜기 |
| K277 | Main tab bar item label. | tab label | 내역 |
| K278 | Main tab bar item label. | tab label | 인사이트 |
| K279 | Main tab bar item label. | tab label | 기록 |
| K280 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 최근 |
| K281 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | %@, 타이머 실행 중 |
| K282 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 타이머 중지 및 저장 |
| K283 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 시작하려면 활동 이름을 입력하세요 |
| K284 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 무엇을 하셨나요? |
| K285 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 준비됨 |
| K286 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 기록한 활동이 여기에 표시됩니다. |
| K287 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 실행 중 |
| K288 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 저장됨 |
| K289 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 저장 중… |
| K290 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | %@ 선택하기 |
| K291 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 시작 |
| K292 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 시작 시간 확인 |
| K293 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 시작 시간 |
| K294 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 시작 시간을 15분 늦추기 |
| K295 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 시작 시간을 30분 늦추기 |
| K296 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 오늘 |
| K297 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 어제 |
| K298 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | %@에 시작 |
| K299 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 어제 %@에 시작 |
| K300 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 중지 |
| K301 | Main tracking screen: activity prompt, start/stop actions, timer states, recents, name selection, start-time editor. | interface text | 타이머를 중지하고 기록을 저장합니다 |
| K302 | Banner offering to resume a dormant timer draft, naming the activity. | interface text | %@ 계속하기 |
| K303 | VoiceOver selection-state announcement. | accessibility label | 선택되지 않음 |
| K304 | VoiceOver selection-state announcement. | accessibility label | 선택됨 |
| K305 | VoiceOver selection-state announcement. | accessibility label | 선택됨, %1$d / %2$d |
| K306 | Inline form-validation message fragment. | validation message | 이메일은 |
| K307 | Inline form-validation message fragment. | validation message | 유효한 이메일 주소여야 합니다 |
| K308 | Inline form-validation message fragment. | validation message | 254자 이하여야 합니다 |
| K309 | Inline form-validation message fragment. | validation message | 이메일을 입력하세요. |
| K310 | Inline form-validation message fragment. | validation message | 코드는 |
| K311 | Inline form-validation message fragment. | validation message | 6자리 코드여야 합니다 |
| K312 | Inline form-validation message fragment. | validation message | 코드를 입력하세요. |
| K313 | First-run greeting screen: tagline and the actions that start the email route or continue without an account. | interface text | 이메일로 계속하기 |
| K314 | First-run greeting screen: tagline and the actions that start the email route or continue without an account. | interface text | 계정 없이 계속하기 |
| K315 | First-run greeting screen: tagline and the actions that start the email route or continue without an account. | interface text | 계정은 기기 간 동기화에만 필요합니다. |
| K316 | First-run greeting screen: tagline and the actions that start the email route or continue without an account. | interface text | 개인 시간 기록 앱. |
