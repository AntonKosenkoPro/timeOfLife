# Manual testing (device smoke checklists)

Unit tests fake the Apple authorization (`AppleAuthorizationProviding`) and can't reach Apple's JWKS or the Dynamic Island, so the checklists below must be verified manually on a **real device**. Run them before any release that touches auth or Live Activities, and after the `release.yml verify` job is green — do not distribute the TestFlight build until both are green.

## Guest mode and Enable sync

Real device, fresh install, no network required for guest steps (airplane mode on where noted).

1. [ ] **Welcome offers guest use** — fresh install launches into Welcome with Sign in with Apple, Continue with Email, the sync-optional note, and **Continue without an account**. Airplane mode on: the guest action still works; both sign-in actions gate correctly.
2. [ ] **Guest tracking + relaunch** — continue without an account: Track opens, start/stop time, find it in History and Insights, manage Categories, plan in My Day. Force-quit and relaunch: Track opens directly with the guest data (no Welcome). No network request is issued; no sign-in is ever required.
3. [ ] **Live Activity in guest mode** — start a timer as guest; the Island/banner mirrors it. Stop from the Island (including after a cold open) saves exactly one entry in the guest dataset.
4. [ ] **Enable sync to a new account** — Profile → Enable sync shows the automatic-import copy; sign in (email or Apple): the sheet dismisses, the account shell reflects the adopted history/categories/tasks, and Profile offers Account + sync status with no import prompt. Sign out starts a fresh guest (previous guest data is in the account, not in the new guest).
5. [ ] **Enable sync to an existing account** — repeat with a relay account that has its own categories/entries (including an unused custom guest category and an edited starter): account data is preserved, untouched guest starters reuse same-name account rows, customs land as their own rows (distinct names on collision), tasks append after account tasks with order/status/dates kept.
6. [ ] **Running timer across enrollment** — start a guest timer, then enable sync mid-run: the run continues with its original start; Stop after the handoff saves one completed entry under the account.
7. [ ] **Revocation keeps guest use** — with a guest dataset active (and a locked account), the app offers re-authentication or guest use from Welcome; guest tracking, drafts, and Live Activities are untouched by the lock or by a later account cleanup.

## Category defaults

Fresh-install only (already-seeded account files never gain the new starter).

1. [ ] **Eight starters on first seeding** — fresh install, sign in; Manage Categories lists Work, Hobby, Sport, Education, Relax, Sleep, Entertainment, Food with `briefcase`, `paintbrush`, `figure.run`, `book`, `cup.and.saucer`, `bed.double`, `tv`, `fork.knife`. Switch device language across every shipped locale on a fresh install; starter names localize, icons stay the same.
2. [ ] **Compact sports picker** — new category → sports choices are `figure.walk`, `figure.run`, `dumbbell`, `figure.yoga`, `figure.cycling`, `figure.swimming` (no `bicycle` duplicate, no other sports); food choices include `carrot`, child choices include `stroller` and `teddybear`.
3. [ ] **Hidden selection survives editing** — sync a category with a hidden sports icon (e.g. `figure.soccer`), open it, change only the name, save; the stored icon is unchanged and renders its original glyph, not `tag`.
4. [ ] **No backfill** — on a device whose file seeded before this change, sign in after upgrade; no Food category appears and surviving names/icons are unchanged.

## Sign in with Apple

Apple's identity-token JWKS is only fetched for real with `APPLE_CLIENT_ID` configured (the entitlement has no effect in the simulator).

Prerequisites: Release build installed on the device (`Product → Destination → your device`, Release scheme archive or Run with Release config), backend reachable with `APPLE_CLIENT_ID=com.antonkosenko.timeoflifeapp` (local or production), a sandbox/production Apple ID.

1. [ ] **Sheet presents** — launch the app (signed-out, the auth flow is the root screen) → tap *Sign in with Apple*; Apple's native authorization sheet appears (not an error).
2. [ ] **Sign-in succeeds** — complete the sheet (try a *Hide My Email* address); the app lands in the shell; Profile shows the session and "Sync now".
3. [ ] **Backend verified the token** — backend log shows the Apple sign-in line for the user (JWKS fetched, `aud` matched); the relay address `*@privaterelay.appleid.com` is stored as the email with `email_verified=true`.
4. [ ] **Sync works** — start/stop a timer, run "Sync now"; the entry appears on the relay (check via a second sign-in on another device/simulator, or the backend DB).
5. [ ] **Per-user resume** — with entries + a running timer on device A, log out and log back in as the **same** account: the file reopens and resumes (entries list intact, timer draft resumes, outbox drains without a re-pull). Logging in as a **different** account opens that account's own file (no cross-account data). Log out and confirm the dormant file is kept (no wipe); only the explicit per-account Erase deletes the active file.
6. [ ] **Revoked session locks, never wipes** — force a server-side revocation of device A's refresh family (reuse detection via a replayed refresh token, a TTL-expired refresh, or a logout-revoked token): the app returns to the auth gate; all local data (entries, categories, timer draft, outbox) is intact. Re-authenticating reopens and resumes the same account file. Logging out of device B must **not** lock or affect device A's session (per-device logout).
7. [ ] **Cancel is silent** — start the Apple flow, dismiss the sheet; no error banner appears.
8. [ ] **Offline gates the button** — airplane mode on; the Apple button is disabled (dimmed); the email path still navigates.
9. [ ] **Idempotent re-sign-in** — sign out, sign in with Apple again; same user (the same account file reattaches, no duplicate account or duplicate seeded categories).
10. [ ] **Hide My Email attribution (email-OTP path)** — on Continue with Email, the system Hide My Email sheet attributes to Lifio (never a numeric PID); the saved alias label in Settings → Apple Account → iCloud → Hide My Email agrees. Requires the `webcredentials:antonkosenko.pro` association verified (`swcd`).

## App Review access (normal screens, local/test backend)

No Design/L10n changes are expected: the shipping six-digit field, 30-second resend cooldown, and `invalid_otp` / `rate_limited` error mapping are reused unchanged. Run against a **local/test backend with a synthetic review binding** (never production budgets or credentials). Prerequisites: backend running locally with the full `REVIEW_*` binding for a synthetic verified email-created account; the iOS app pointed at it (Debug config, `http://127.0.0.1:8080`).

1. [ ] **Repeated login** — sign in with the review email + code on two devices/simulators; both land in the shell. Repeat after ordinary OTP TTL would have elapsed (10m); both succeed with no new request.
2. [ ] **Resend changes nothing** — on the code screen, wait out the 30s cooldown and resend; the request returns 202, no new email arrives, and the same code still signs in.
3. [ ] **Wrong code** — submit an incorrect code; the localized `invalid_otp` banner appears (every shipped locale if copy changed — none expected).
4. [ ] **Throttled** — exhaust the budgets (5 quick attempts); the next verify returns `429 rate_limited` with the localized message and a `Retry-After` header; the app shows the rate-limited banner.
5. [ ] **Two-device independence** — with both devices signed in, sign out on one; the other stays signed in with working sync.
6. [ ] **Ordinary sync/isolation** — create entries on the review account, run "Sync now"; they appear on the relay for that account only. Sign in as a different account; no cross-account data is visible.
7. [ ] **Deletion** — delete the review account from Profile → Account; the purge removes content, sessions, and attempt history. The same code no longer signs in (stays `invalid_otp`); re-registering the email creates a new UUID that the old code does not authorize.
8. [ ] **Rotation/disablement** — after a verifier rotation, the old code fails and the new code works. After disablement, the address restores ordinary mailed OTP (request sends an email; the old review code fails).
9. [ ] **Refresh revocation** — run the operator `revoke` command for the review UUID; the next refresh on every device fails and each device returns to the auth gate with local data intact (lock-not-wipe).

## Email OTP language + AutoFill

Real iPhone + approved test mailbox (never retain codes or addresses in evidence — record locale observed, pass/fail, and device/app-language pairings only). Prerequisites: backend with the localized catalog deployed; test on a **backend-first rollout** (new backend + old app → English email still arrives and verifies, proving fallback).

1. [ ] **Backend-first fallback** — old app (no language hint) requests a code; the email arrives in English and verifies. Record English-subject/body observed.
2. [ ] **App language drives the email** — set the app language (Settings → Lifio language, or device language) to a non-English shipped locale (e.g. Russian) while the **system language stays English**; request a code. The subject and both plain-text and HTML bodies arrive in the app language. Resend (after the 30s cooldown) arrives in the same language.
3. [ ] **Second locale spot-check** — repeat step 2 with one CJK locale (e.g. Japanese) and confirm non-ASCII subject/body render uncorrupted in Apple Mail/Gmail (no mojibake, no missing glyphs).
4. [ ] **Manual entry** — read the 6-digit code from the localized email and type it digit-by-digit; sign-in succeeds (proves leading zeros / ASCII digits survive localization).
5. [ ] **Paste** — request a fresh code, copy it from the email, paste into the code field; sign-in succeeds.
6. [ ] **QuickType AutoFill** — with the code field focused, confirm the iOS QuickType/Code suggestion appears above the keyboard when the SMS/email arrives (app language differs from system language); tap it to fill and sign in. Record observed AutoFill behavior per mail client tested; an isolated code-line rendering check alone is NOT AutoFill evidence.
7. [ ] **Unsupported caller still works** — request with no `Accept-Language` (e.g. curl without the header); `202` returns and the email is English (no new error, no rate-limit change).
8. [ ] **Evidence hygiene** — confirm recorded evidence contains only locales observed, client names, and pass/fail per step; no OTP codes, mailbox addresses, or raw headers retained.

## My Day planner

Simulator covers layout, sync convergence, and the linked Stop path; the items below need fingers, keyboards, and a real Island.

1. [ ] **Repeated Return** — with software and hardware keyboards, submit several task names in a row; each appends at the end in submission order, the draft clears, the new row expands in and scrolls into view above the keyboard, focus and the keyboard stay, and the composer never moves. Focusing the empty composer (fresh entry or tap) scrolls a long list to its bottom.
2. [ ] **Compact screens** — on a small phone (e.g. SE) with the keyboard open, the composer, first rows, and the toolbar progress stay reachable; the Track readout and Start/Stop never shift when counts change.
3. [ ] **Large Dynamic Type** — at the largest accessibility sizes, My Day rows, the composer, and the progress control stay readable and tappable (44 pt targets); scrolling the list never moves the composer.
4. [ ] **VoiceOver reorder** — with VoiceOver on, enter reorder mode via the Reorder toolbar control (no Edit button anywhere) and reorder tasks via the rotor/drag handles; order persists across relaunch and syncs to a second device in the same order. No delete affordances appear in reorder mode.
5. [ ] **Start/Stop frames unchanged** — start and stop linked and ordinary timers on Track; the numeric readout, name row, tag selector, and Start/Stop keep their exact frames (the planner adds toolbar chrome only).
6. [ ] **Immediate running Track** — start a task from My Day; Track presents the running timer at once with no further navigation.
7. [ ] **Two-device convergence** — add/reorder/complete tasks offline on two devices, then sync both; both show the same rows in the same order with both additions and all independent field edits.
8. [ ] **Linked cold-open Live Activity Stop** — start a task from My Day, terminate the app, then Stop from the Island or Lock Screen banner; the app cold-opens, saves the entry, completes exactly that task once, and shows the ordinary Saved card. (Unit + simulator tests cover the path; the Island/banner tap itself is device-only.)
9. [ ] **Row swipes** — drag a row left and right: native Mail-style pills reveal (trailing delete, leading complete/reopen), tapping an action fires it, a deep swipe acts on release, and vertical scrolling still works. There is no edit mode: the Reorder control surfaces drag handles only, with no delete affordances. The running task offers no delete in either mode.
10. [ ] **Instant counts** — cold-open with warm planner data; Track shows the actual done/total counts on first paint with no 0/0 flash.
11. [ ] **Task editor sheet** — tap a task row; the editor sheet opens with the Name, ordered Categories, and Notes fields in that order (the manual entry form minus Start/End: the Name row pushes the shared name picker exactly like the Log Time form — Back discards the picker typing; Notes pushes the shared editor with copy-on-open X/✓). Rename + retag + annotate, save: the row updates in place with no entry change; saving an invalid name or over-limit notes stays open with the draft intact. Editing the running task shows the `In progress` subheader and a read-only Name (locked label, not the picker row) while Categories and Notes stay editable and converge live. The bottom delete is the shared red destructive `Delete` (same look and wording as the entry editing form) removing the task into the durable undo buffer and popping the sheet — for the running task the delete is dimmed and the tap shows an explicit red error under it with shake + reject haptic instead of deleting. Tapping a completed task does nothing; reopen it to edit. Tag and annotate a task, start it: the run carries exactly those tags and notes; an untagged task still inherits exact-text Recents.
12. [ ] **Live linked-Stop counts** — start a task from My Day, Stop on Track; the toolbar control refreshes to the new done/total in place with no navigation, and the icon follows completion (unchecked at 0, checklist partial, checked at N/N).
13. [ ] **Icon states** — with 0 done, some done, and all done (non-empty), the progress control shows `checklist.unchecked`, `checklist`, and `checklist.checked` respectively.
14. [ ] **Notes sync** — annotate a task, sync; a second device shows the notes. Edit notes offline on both devices; both converge per the relay's latest-intent rule with no duplication.
15. [ ] **Live bidirectional sync** — with a linked run active, toggle a category and edit notes on Track: the My Day row follows at once with no navigation. Save category/notes changes on the running task in the sheet: the running draft follows in place with the ticker and locked name untouched (the Live Activity chips follow the set).
16. [ ] **Richer rows** — tagged rows show small icon+name category chips under the task name (cap 2 + `+n`) with the notes indicator trailing them; the running task reads the accent-colored localized `In progress` label instead of Start. The nav bar carries no timer-running subtitle in either case (item 19). VoiceOver announces name, then categories, then notes; toggle still moves no sibling.
17. [ ] **Chips with categories** — with the keyboard open, the chips line sits between the list and the composer (above the composer, directly below the list); each chip shows its suggestion's first category icon (full local history of distinct logged names, no pool cap: empty shows up to the 5 newest, typed ranks exact case-insensitive first then prefix newest-first, cap 5; local only, no network); tap one: the composer fills, the line narrows to that chip in the filled-accent selected presentation, and the tap plays the selection haptic; submit: the success haptic plays and the created task carries the full staged set at the end of the list and shows its chips under the name. Clear the draft (×): the full strip returns.
18. [ ] **My Day title and composer** — the page title reads `My Day` (locale-appropriate) with no Edit button anywhere; the Reorder toolbar control toggles drag handles with no delete affordances. A neutral circular compose control (`square.and.pencil`) matching the capsule height (min 44pt) sits left of the composer card; its VoiceOver label reads new-task (distinct from Add/submit) and tapping it opens the sheet, never submitting the draft. The card keeps its contrasting border in both appearances and under Increase Contrast; on iOS 26+ the composer card, chips, and compose control render Liquid Glass, on iOS 18 the Theme fallback chrome. The empty hint and counts are unchanged. VoiceOver order is list → chips → composer.
19. [ ] **Explicit errors, composer swipe-dismiss** — start an ordinary (non-planner) timer on Track, open My Day: the nav bar reads `My Day` with no subtitle. Tap a dimmed Start: the row shows a short red error (`You can't start a task while another is running`, locale-appropriate) that shakes, the reject haptic plays, and nothing starts — readable at the largest Dynamic Type with no truncation. Open the running task's sheet: the Name is a locked label while Categories/Notes stay editable; tap the dimmed red `Delete`: an explicit red error appears under it with shake + reject haptic and nothing is deleted. There is no dismiss button anywhere: Return on an empty draft dismisses the keyboard; a downward swipe starting on the composer dismisses discretely (no finger-tracking); a valid Return still never dismisses. With VoiceOver on, the swipe does nothing (single-finger swipes navigate instead) — dismiss via empty Return only.
20. [ ] **Create sheet (composer-seeded)** — tap the compose control left of the composer with text typed (with and without a selected chip): the editor sheet opens with a `New task` title, Name from the draft, Categories from the staged set when a chip is selected (empty for plain typed input), blank Notes, and NO delete control (five locales); tapping it with an empty draft opens a blank form, cancelling leaves the inline draft and any staged set intact, and the tap never submits the draft. Fill/confirm name + set + notes, save: one task appends at the end, the row expands in and scrolls into view, the sheet closes. Invalid name or over-limit notes keeps the sheet open with the draft intact; the running-task sheet still shows its Delete (disabled with the red error, never deleted via create).
21. [ ] **Directional list dismiss** — with a long list and the keyboard open, drag DOWNWARD until the drag reaches the keyboard: the keyboard tracks the finger offscreen and stays dismissed (draft, chips, selection untouched, nothing submits); reverse mid-drag to cancel. Flick or scroll UPWARD instead: the keyboard stays open and browsing is never interrupted.
22. [ ] **§27 owner polish + §28 compose control** — with the keyboard open, sight the entry cluster against the owner Lifio screenshot (capsule against the earlier iMessage reference, clear against Mail): the visible gaps keyboard↔capsule, capsule↔chips (or no-match placeholder), and chips-or-placeholder↔last row are equal, in both chips and placeholder states. The compose control is a neutral circle matching the capsule height (min 44pt, `square.and.pencil`) in both appearances and under Increase Contrast; its VoiceOver label reads new-task (distinct from Add/submit); tapping it opens the sheet, never submitting the draft. The clear glyph near the capsule trailing cap is high-contrast in both appearances; tapping it clears the draft (and any staged set) with the keyboard open and focus kept. Submit a task (Return and create-sheet paths): the new end row scrolls into view together with its expanding insertion — no ~1s lag — with focus, end order, and keyboard stillness preserved.

## Wide-screen layouts (add-wide-screen-layouts)

Simulator first (iPad + iPhone Duo sims), then a real iPad + Duo where available. No App Store capture here (that stays in #285).

1. [ ] **iPad both landscapes** — on a full-size iPad in landscape left and right at default text size with the keyboard closed, Track shows My Day on the left and the timer on the right with Start/Stop and planner actions reachable in their panes; the toolbar shows no progress control and the planner header shows done/total once.
2. [ ] **Start/Stop across panes** — start a task from the Today pane, Stop from the timer pane: one committed entry saves, exactly that task completes, and the pane-header count updates in place with no navigation.
3. [ ] **Collapse keeps work** — with an unsaved composer draft (and staged chip) or an open task editor, narrow the window (iPad Split View) or fold the Duo to its outer display: the pushed Today page stays accessible with the draft/staged set intact and the timer keeps its elapsed anchor; expanding again shows the same Today context beside the timer. The toolbar control returns with the same count and still opens Today.
4. [ ] **Phone stays portrait** — rotate a regular iPhone (or the closed Duo): the app keeps its single-column portrait presentation.
5. [ ] **Dual Insights** — on a wide window change the period with both lenses visible: both columns and the single hero total follow it, each column keeps its own bar scale, the footnote stays with By category, and both scroll together. Narrow again: the previously selected lens is selected with the period unchanged.
6. [ ] **History/Profile columns** — on a wide window History stays a single readable column (day labels aligned to the entry icons in-list, pinned, and while searching; query retained across resize) and Profile stays a single readable pushed column with working Back.
7. [ ] **Keyboard + large type + VoiceOver** — with the keyboard open, at the largest accessibility sizes, and with VoiceOver on, no core action clips or shrinks below 44pt; where panes cannot fit, the single-column fallback appears with drafts intact.

## Tab swipe navigation (add-tab-swipe-navigation)

Simulator or device, compact and wide. Verified on iPhone Duo (iOS 27.2, outer + inner) and iPhone 16 Pro (iOS 18.6) during implementation; the VoiceOver/Switch Control, Reduce Motion, accessibility-size and dark-mode items below remain device checks.

1. [ ] **Traverse and boundaries** — swipe left on timer/content: Track → History → Insights; swipe right back twice. A long swipe still moves one tab. Swiping right on Track or left on Insights changes nothing (no refresh flash), and tapping any tab still selects it directly.
2. [ ] **Local gestures win** — vertical scrolling, History pull-to-refresh, diagonal drags, horizontal chip/tag scrolling, the Insights segmented pickers (dragging across segments changes the period/lens, not the tab), and text caret movement never switch tabs.
3. [ ] **History specifics** — a horizontal swipe across an entry row switches tabs without opening the entry; tap still opens the form and long-press still shows the menu (swiping while it is presented does not switch). With search focused (even blank) or a nonblank query, swiping does not switch; clearing the query and ending editing (Close/Cancel) restores it.
4. [ ] **Pushed screens and sheets** — on a pushed entry form, name picker, Today page, or inside Profile/Log Time sheets, swipes (including edge-back, completed or cancelled) never switch tabs; a fresh swipe works again at the root.
5. [ ] **Wide panes** — on wide Track, a swipe on the timer pane switches tabs while drags starting in the Today pane keep planner behavior (row swipe actions, reorder, suggestion scrolling, composer). On wide Insights, a right swipe starting in either column returns to History.
6. [ ] **Assistive and motion** — with VoiceOver on, exploration swipes do not switch tabs and the tab bar remains fully operable; same for Switch Control scanning. With Reduce Motion on, tab switching has no sliding/paging animation. Repeat item 1 at the largest accessibility sizes and in dark mode.

## History row menu: copy, notes preview, delete (add-history-copy-actions, show-history-notes-in-preview)

Simulator or device, signed-in or guest (offline works). Seed entries with exact-case names, one entry with multiline notes, one entry with a long note, and one entry with empty notes.

1. [ ] **Copy name** — long-press a saved History row; the menu offers **Copy name** with a document icon; choosing it then pasting (entry editor notes field, Notes app) yields the exact saved name with its original casing and nothing else.
2. [ ] **Copy notes hidden when blank** — long-press the empty-notes row; the menu offers **Copy name** + **Delete** only, with no **Copy notes** item, and the preview is the default row preview with no notes section.
3. [ ] **Full notes from a search result** — search so a multiline note shows a shortened `Notes:` excerpt; long-press that row and copy notes; the paste holds the full stored text with line breaks, not the excerpt.
4. [ ] **Notes preview** — long-press an entry with a short multiline note; the preview shows that entry's summary and its own full note with line breaks, while regular rows show no note text. Long-press the long-note entry; the preview starts at the beginning of the note and marks omitted text with an ellipsis. Same-name rows with different notes preview their own note.
5. [ ] **Delete with confirmation** — long-press a row; **Delete** shows a trash icon in destructive red. Choosing it presents the "Delete this entry?" alert; confirming removes the entry from its day group (group removed when empty) with shake-to-undo restoring exactly that entry; cancelling leaves the entry, the draft, and the undo registration unchanged. Same from a search result.
6. [ ] **Dismiss writes nothing** — copy a name, then open the menu on another row and dismiss it; pasting still yields the first value, no editor opens, and no undo is registered.
7. [ ] **Tap and gestures unchanged** — tapping any row still pushes the entry form; scrolling, pull-to-refresh, and the search query survive the menu; swiping a row reveals no action.
8. [ ] **VoiceOver** — with VoiceOver on, focus a row; both applicable copy commands and **Delete** (with the same confirmation alert) are invocable without opening the editor, and the row label still never reads the full hidden note.

## Notes Scan Text (add-notes-scan-text)

Real iPhone with camera (the simulator hides the shortcut when iOS reports the action unavailable). No new permission prompt is added by the app; record the first-use system experience only.

1. [ ] **One-tap open** — open any Notes editor (Log Time, History EDIT, Today task editor, Track running notes); with the keyboard up, a leading Scan Text button sits above the keyboard while the counter and X/✓ stay in the navigation area. One tap opens the native Scan Text input directly.
2. [ ] **Insert and cancel** — scan printed text and Insert: it lands at the caret (or replaces the selection) with the counter updated and the editor still open; cancel after a preview leaves the draft and count unchanged. Undo restores the pre-scan text.
3. [ ] **Limits and save** — scan past 2000 runes and confirm: the existing over-limit shake/haptic blocks saving with the draft intact. ✓/X behave exactly as with typed text afterwards.
4. [ ] **Unavailable and disabled** — where iOS offers no Scan Text, the button is absent and typing/pasting are unchanged; on the frozen review surface the field stays locked with X live.
5. [ ] **Stop during preview** — with a scan preview open (nothing inserted), Stop: the saved entry keeps the confirmed notes and end time with no review created by the preview; earlier unconfirmed typed edits still offer the existing Review/Discard flow.

## Live Activities

Live Activities need a real device with Dynamic Island (the simulator shows the Lock Screen banner only) and a signed-in account with at least one category. The "compact"/"minimal" faces below are system Live Activity presentations — unrelated to the removed in-app compact timer (History/Insights render no in-app timer surface since `remove-compact-timer`).

1. [ ] **Island appears** — start a timer on Track; the Dynamic Island shows the compact face (first-category icon + ticking elapsed).
2. [ ] **Expanded card** — long-press the Island; the expanded card shows the exact name, icon, elapsed, Stop, and Go-to-Track.
3. [ ] **Go to Track** — tap the compact face (or the Go row); the app opens on the Track tab with the timer running.
4. [ ] **Stop from the Island** — stop from the expanded card or the Lock Screen banner; the entry saves with no "via" label, the banner shows the Saved card with the final duration, then dismisses within seconds and the Island collapses.
5. [ ] **Dirty-notes Stop** — with the running-notes editor open and unconfirmed text (typed, including a clear; already-✓-confirmed text must NOT prompt), stop from the expanded card or banner: the entry still saves immediately with the confirmed notes and the recorded end time, the Saved card shows and dismisses on its normal schedule, then the app offers **Review Notes** (non-destructive) / **Discard Changes** (destructive, system red, native placement — no fixed side asserted). Review opens the retained editable text without writing; ✓ saves it to that exact entry (History/Insights converge after). Discard — or X/back from review — keeps the confirmed notes with the timer stopped. Background the app with the prompt or review open and return: the text is still there for the same entry. Clean and already-confirmed notes stop with no prompt.
6. [ ] **Minimal face** — with music (or another Live Activity) active, the timer collapses to the icon-only minimal face without layout breakage.
6. [ ] **Lock Screen banner** — lock the device while running; the banner shows icon + name + ticking elapsed + Stop.
7. [ ] **Dismissal delay** — confirm the Saved card lingers long enough to read but never minutes; record the final seconds in the change's spec delta (task 5.1).

## Database suspension safety (real device)

Regression target: `RUNNINGBOARD 0xdead10cc` (file/SQLite lock held during suspension), observed in TestFlight 0.2.8 (152–153). Simulator lifecycle tests cover lock coordination, not the OS-enforced device kill. Use synthetic data and a test account; record device/OS/build, timestamps, and results in the change evidence. Run without a debugger attached, which can change suspension behavior.

1. [ ] **Reload overlap** — with enough synthetic entries to exercise Track/History loads, start sync, immediately go Home or lock the phone, leave it backgrounded, then return. Repeat with the timer running and stopped; check for new `0xdead10cc` reports in device diagnostics/Xcode Organizer.
2. [ ] **Durable state** — confirm the running timer resumes with its original start, saved entries remain present, and pending changes sync once. Separately, while offline, verify a buffered deletion remains undoable after background/foreground (backgrounding itself must not commit it; an existing successful sync push still may).
3. [ ] **Background cleanup** — when the system actually grants the existing Live Activity cleanup task, verify it finishes or expires without retaining a database lock or fabricating a Saved card. If the OS does not grant a run, record this check as not exercised, not passed.
4. [ ] **Account isolation** — background/return, sign out, and sign in as another test account; no prior account content appears and returning to the original account preserves its draft/outbox.
5. [ ] **Cold return** — terminate and relaunch after backgrounding; verify persisted state and Live Activity Stop-link handling remain correct. Cold launch may commit buffered deletions under the existing undo contract; simple backgrounding must not.
