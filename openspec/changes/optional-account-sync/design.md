## Context

See [proposal.md](proposal.md) for the scope and the dependency on #260. `RootView` currently makes authentication a prerequisite for binding `LocalStore`. Track, History, Insights, and the planner in #260 consume store snapshots; the relay is not needed to operate them. The planner adds ordered tasks with a civil completion date and an optional task reference on the local timer draft. The app already persists draft edits without uploading a running timer.

## Goals / Non-Goals

**Goals:** Keep one tracker dataset active, make adoption restart-safe, and preserve a continuous local run across the only permitted ownership transition: guest → one authenticated account.

**Non-Goals:** No reverse transfer, generic profile switcher, cross-device running timer, legacy anonymous-format migration, or relay contract change. The relay's existing nullable entry end-time shape is not permission for the client to upload an unfinished entry.

## Decisions

### Separate authentication from tracker readiness

Model Welcome, a bound guest dataset, and a bound account dataset independently of credential restore. Welcome keeps email and Apple sign-in and offers a visible, accessible **Continue without an account** without any network requirement. A user who picked it relaunches into their guest dataset. Profile presents the existing auth methods in a dismissible enrollment flow with up-front copy explaining that enabling sync adds on-device history, categories, and tasks to the account. There is no post-auth import prompt. Account identity, sign-out, server deletion, and manual sync status remain account-only.

Use a distinct App Group file and durable ID per guest dataset; no fake server user ID, entry provenance field, or guest authentication marker. Keep existing account files and data protection. The guest file never produces relay work; loss of connectivity does not switch an authenticated user's active dataset. Explicit sign-out fences account work and starts a fresh guest dataset. Confirmed session loss locks only the affected account and offers re-authentication or guest use. Reusing the account file as a guest file would violate both local privacy and sync ownership.

### Pull before adoption, then commit locally before uploading

While authentication and destination preparation run, the guest dataset remains usable. Stage the authenticated destination under the same ownership and deletion fences used for normal sync. Pull the current category catalog and the account's normal entry/planner changes before resolving import; keep existing incremental cursors on re-login. An existing account with no local cache must see the relay catalog before generating any replacement starters. Stage preparation without publishing the account shell or draining the guest or destination outbox. If preflight fails, leave guest tracking usable and surface a retry; don't report sync as enabled.

At the handoff, serialize guest mutations and capture the latest state through `LocalStore`. In one destination transaction, write categories and their reference mapping, eligible entries, planner tasks, the optional running draft, new account-owned outbox work, and an adoption receipt. Use an account-bound transfer ID derived from a durable guest generation; persist the destination intent before committing. If the process stops before the transaction commits, retry or cancel with the guest data intact. If it stops after commit, recover from the receipt instead of importing again or exposing the consumed guest dataset. Retire that dataset only after confirming the destination commit; fence it against new writes until retirement is complete. Never redirect an in-progress adoption to a second account.

Append current live records with stable identities, not a replay of guest mutations, cursors, or tombstones. Preserve account pending work according to normal recovery and sync rules. Deleted guest records stay deleted: an undo issued before the handoff is reflected in the snapshot; unresolved guest deletions finalize locally at successful adoption and never emit account deletes or copy raw undo buffers. An ordinary restart retains existing undo rules. Draft notes and any same-session Stop review remain scoped to the same logical draft or imported entry; rebinding a review requires verifying the destination record, not replaying stale callbacks.

### Reuse known category counterparts, preserve the rest

Remember which guest rows were seeded and still have not been edited. With the same case-insensitive name under existing catalog rules, map an untouched guest starter to the destination category; preserve the account row and its metadata. No alias table, translation matching, or inference from name and icon. Carry unmatched or edited starters and all custom rows, even unused; resolve uniqueness collisions by a deterministic distinct name that respects catalog validation. Do not generate a second starter set when adopting an already seeded guest catalog into a wholly new dataset; consider the target initialized after adoption. Leave the existing account catalog intact.

Use the same ordered, deduplicating category-ID mapping for entries, My Day tasks, and the timer. If another device creates a colliding category between pull and push, preserve the same precedence on retry. The current category conflict remapper covers entries; adoption must also keep task and draft references and their pending payloads consistent. A custom category is never silently collapsed onto the relay winner of a naming race.

### Import My Day state with existing relay intents

Keep task identity, name, notes, ordered tags and recorded civil completion date, including tasks outside today's view. Preserve existing account task order and append imported tasks as a block in their guest order using destination position keys. Task completion is separate from creation in #260: stage an idempotent `create` with the imported fields and a subsequent `complete` for an already completed task. Preserve the destination's revision cursor and keep the same operation IDs across retries; use the existing account category-before-dependent-work drain. Completion and rollover still follow the planner's rules. There is no new replay or bulk-import API.

### Continue the same timer and serialize its Stop with adoption

Transfer only to the destination's on-device draft state, mapping both category IDs and the task ID. Preserve the original start anchor, notes, and locked name. Keep the existing ticker and app-published Live Activity attached to that logical run; refresh changed category metadata without a synthetic Start, Stop, or Saved card. The extension remains render-and-link-only. Main-app Stop requests must identify the intended run across store switches and cold launch; a stale request must not stop a different account's or guest's timer.

If Stop wins the handoff race, commit it in the guest file and include the saved entry and any resulting task completion in the import. If adoption wins, Stop commits to the account, queues one ended entry, and completes the linked task if applicable in the normal transaction. No running state is queued in either order. If the destination already holds an unfinished draft from an earlier session on this device, preserve it separately in that account and keep the guest run as the only active run. After that run is stopped, the older draft is explicitly resumable; don't auto-save it, auto-switch to it, or expose it to a guest. A guard requiring users to stop a running timer before enabling sync would defeat continuity.

### Research basis

- App Review [5.1.1(v)](https://developer.apple.com/app-store/review/guidelines/#5.1.1) and Context7 HIG `/websites/developer_apple_design_human-interface-guidelines`: “Onboarding, accounts and privacy: let people get to core functionality without sign-in; defer optional sign-in for syncing data across devices.”
- SwiftUI `/websites/developer_apple_swiftui`, iOS 18 SDK via Xcode 16+: “SwiftUI present and dismiss an optional sign-in flow from a Profile sheet using sheet(isPresented:onDismiss:content:) and dismiss environment.”
- ActivityKit `/websites/developer_apple_activitykit`, iOS 18 SDK via Xcode 16+: “Live Activity content updates, immutable attributes versus mutable ContentState, local App updates and timer start date continuity without remote pushes.” Use the existing local presentation path; no ActivityKit push or scheduling API is needed.
- GRDB.swift `/groue/grdb.swift`, pinned dependency v7.8.0: “How does DatabaseQueue.write group writes in one SQLite transaction and roll back on throw? Is a durable receipt written in the same transaction atomic with the imported data?” [Tagged DatabaseQueue documentation](https://github.com/groue/GRDB.swift/blob/v7.8.0/GRDB/Documentation.docc/Extension/DatabaseQueue.md) confirms single-queue serialization and transaction rollback. The transaction does not make cleanup of a different database file atomic; the receipt handles that recovery boundary.

## Risks / Trade-offs

- Translated or renamed starters can look like duplicates → retain uncertain matches; avoid conflating distinct user categories.
- Authentication, pull, or storage may fail mid-enrollment → guest remains active until the durable handoff; resume the same transfer without a partial account import or duplicate upload.
- A stale Live Activity link, interrupted delete, or async reload may arrive at the ownership boundary → scope results to the dataset and logical run, and test interruption and overlapping Stop.
- A new pre-release build is required to read guest datasets → account files remain compatible with their existing ownership; a rollback build will not surface guest tracking. Do not erase an unadopted guest file as part of rollback.

## Migration Plan

After #260 lands, rebase and reconcile its planner/Stop deltas. Keep existing account files, sessions, and cursors in place; create the new guest dataset only when the user enters local-only use. Ship on the existing relay contracts including #260's planner API. Before resubmitting, validate on iPhone and iPad with no session and no network, then verify both new- and existing-account enrollment, including offline retry and Live Activity Stop. Update the published privacy policy and App Review notes to describe guest storage, automatic enrollment import, and account-only sync/deletion.
