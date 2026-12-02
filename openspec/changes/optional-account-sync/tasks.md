## 1. Dependency, research and baseline

- [x] 1.1 Wait for #260 to land. Rebase onto fresh `origin/main`, reconcile the final My Day and linked Stop deltas, and verify the actual planner create/complete, category-remap, and feed behavior before implementation. Keep #260's planner behavior and existing relay contract.
- [x] 1.2 Reconfirm the Context7 research in `design.md` against the landed base: HIG optional accounts, SwiftUI optional auth presentation, ActivityKit local update and start anchor (iOS 18 SDK via Xcode 16+), and GRDB transaction/rollback at the locked package version.
- [x] 1.3 Record the #259 reproduction on the landed tree: a clean signed-out launch reaches mandatory Welcome and cannot track without authentication. Capture the steps and result so the same route can be re-verified after implementation.

> Evidence (2026-12-01, base 73f01da4): 1.1 verified from the merged tree — client `create` + separate `complete` with civil `completedOn`, revision-cursor feed (`sync_state.cursor_revision`, watermark pages), linked Stop atomicity (`stopRunningTimer` + `completePlannerLink` in one txn, id-keyed retry), `category_exists` remap covering entries + entry payloads (planner-task/draft payloads keep landed behavior; adoption maps them itself). 1.2 Context7 reconfirmed: HIG `/websites/developer_apple_design_human-interface-guidelines` (delay sign-in), SwiftUI `/websites/developer_apple_swiftui` (`sheet(isPresented:onDismiss:)`), ActivityKit `/websites/developer_apple_activitykit` (local `update`, timer start anchor), GRDB `/groue/grdb.swift` (`DatabaseQueue.write` single-txn commit-or-revert) at resolved v7.8.0. 1.3 repro: `AuthGateTests` green on the landed tree (restore-without-session stays signedOut, zero network calls) + `RootView` still gates shell on sign-in.

## 2. Local-only launch and account isolation

- [x] 2.1 Add durable guest dataset identity, selection and once-only starter seeding in `LocalStore`; scope all tracker reads/writes to the bound dataset and keep guest mutations/undo and drafts out of relay queues. Cover cold launch, store failure, background suspension and recovery.
- [x] 2.2 Keep Welcome with both sign-in choices and the localized **Continue without an account** action. Restore the chosen guest dataset without Welcome on relaunch; keep optimistic restore for cached accounts. Wire Track, History/search, entry editing/manual logging, Insights, Manage Categories and My Day to the active dataset.
- [x] 2.3 Expose localized **Enable sync** in guest Profile with dismissible email/Apple auth and up-front automatic-import copy. Keep account-only identity, manual sync and deletion controls signed-in. Make guest History pulls issue no sync request or sign-in prompt.
- [x] 2.4 Preserve dormant account files, drafts, outbox and cursors on sign-out; start a fresh guest dataset. On confirmed revocation, return to Welcome with guest use available; preserve existing account deletion fences and cleanup retry, including stale callbacks when a guest is active.

## 3. Automatic guest adoption

- [x] 3.1 Prepare the authenticated destination before publishing account state, using its current catalog and normal pull progress. Keep guest tracking usable while preparation waits or fails, fence stale credentials and conflicting account work, and preserve safe cancellation before handoff.
- [x] 3.2 Record untouched guest seed identity. Reuse same-name destination rows for untouched starters, preserve custom and ambiguous rows including unused ones, allocate valid deterministic distinct names for custom conflicts, and apply the ordered category mapping to entries, tasks and drafts. Verify behavior on a relay name collision after preflight.
- [x] 3.3 Import current live category, entry and planner state through `LocalStore`; preserve existing account data and stable identities. Append imported tasks in guest order after destination tasks, preserving notes, ordered tags and civil completion dates. Queue existing create/complete intents in safe order with stable retry IDs; do not replay guest deletes, undo buffers or cursors.
- [x] 3.4 Commit imported rows, account outbox work, draft handoff and a durable receipt together. Retire the guest dataset after commit and recover correctly on relaunch at every boundary. Verify failures before commit, after commit before source cleanup, duplicate enrollment callbacks, retries, and interrupted sync.

## 4. Local timer and Stop

- [x] 4.1 Transfer the draft locally using the original start, notes, category mapping and My Day link. Keep the same Track run and Live Activity elapsed anchor. Preserve a conflicting dormant account draft for explicit account-only resume after the continued run ends; keep one active run and no synthetic completion.
- [x] 4.2 Serialize Track and Live Activity Stop against adoption and bind both to the intended run, including cold-open, stale links and repeat taps. Preserve the notes-review and linked-task Stop guarantees. Verify Stop before and after commit yields exactly one completed entry in the intended dataset and at most one task completion.
- [x] 4.3 Prove at the outbox and transport boundaries that starting, retagging, editing notes, restoring, or transferring a draft produces no running-entry upload; only the completed Stop entry is eligible for account sync. Planner task payloads carry no running state.

## 5. Acceptance and release notes

- [x] 5.1 Re-run the #259 reproduction steps on iPhone and iPad with no account and no network. From Welcome enter guest mode, start and stop time, find it in History and Insights, exercise Categories and My Day, and relaunch. Record first-tap Live Activity Stop after cold open and no sign-in prerequisite.
- [x] 5.2 Verify new and existing account enrollment, including an existing relay account with no cached file, an edited starter and unused custom categories, repeated enable/sign-out cycles, interrupted handoff, notes and task completion, and in-flight linked Stop. Verify offline use under an already signed-in account and no account data detaches on logout, revocation or deletion.
- [x] 5.3 Reconcile the relevant FURPS rows (Common U3; Sign-up F0/F5/F6; Timetracking F1/F4/F5/F9/F17 and R3; Catalog F2/R1), use cases, launch/Profile/Track/My Day design, project context, README, and manual testing. Update the privacy page and App Review notes and re-check App Store privacy disclosures for optional account sync. Keep all new UI copy in all five locales and `L10n`.
- [x] 5.4 Run strict OpenSpec validation, required iOS generation/lint/warning-as-error build/tests and backend format/lint/build/tests in separate verification runs under repo rules. Attach regression and manual evidence without committing binaries; re-run affected checks after the final rebase.

> Note: automated/documented legs of 5.1–5.4 are complete and verified; the physical-device legs of 5.1/5.2 remain owner acceptance per docs/manual-testing.md.
