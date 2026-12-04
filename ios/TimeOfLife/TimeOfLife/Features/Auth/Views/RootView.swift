// swiftlint:disable file_length
import SwiftUI
import Combine

/// Root view: the launch gate (account-bound-local-data, extended by
/// optional-account-sync).
///
/// Signed out with no guest dataset → the auth flow full-screen (Welcome
/// now offers "Continue without an account" alongside sign-in). Signed
/// out with a guest dataset → the app shell against that guest file.
/// Signed in with a guest dataset still active → the guest shell stays
/// mounted while guest → account adoption runs. Signed in with the
/// matching account dataset → the app shell. `SessionStore.state` plus
/// `AppContainer.activeDataset` are the only surfaces every branch
/// consults.
///
/// The local-first lifecycle wiring moves behind the gate: everything that
/// touches the active dataset's store (cold-launch undo-buffer commit,
/// starter seeding, sync activation + the first-sync cycle) runs only once
/// a dataset is bound — see `beginSignIn`/`beginGuest`. The gate itself
/// never reads or writes tracker data (local-first-store spec).
struct RootView: View {
    @EnvironmentObject var session: SessionStore
    @EnvironmentObject var container: AppContainer
    /// Observed directly (not via `container`): phase changes must
    /// invalidate the adoption overlay (Profile precedent for `sync`).
    @EnvironmentObject var adoption: GuestAdoptionCoordinator
    /// The account whose file has finished binding and is safe for tracker
    /// reads. Nil while the bind is in flight (fresh sign-in, restore,
    /// re-login) or after sign-out. The shell mounts only once this matches
    /// the signed-in session id (bind-then-reveal): no tracker read (Track /
    /// shell `.load()`) precedes `openLocalStore`, so a fresh sign-in never
    /// flashes `error.unknown` from `LocalStoreError.notBound`.
    @State private var boundUserID: String?
    /// The guest dataset whose file has finished binding. Mirrors
    /// `boundUserID` for local-only use: the guest shell mounts only once
    /// this matches the persisted guest choice. Cleared when adoption
    /// rebinds to the account (the guest file is then retired).
    @State private var boundGuestID: String?
    /// The in-flight adoption task (guest → account enrollment). Cancelled
    /// when the branch unmounts or the user cancels during preparation; a
    /// committing handoff runs to completion.
    @State private var adoptionTask: Task<Void, Never>?
    /// Confirms the destructive start-over in the guest bind-failure UI
    /// (same guest delete confirmation as Profile — never a single tap).
    @State private var showGateGuestEraseConfirm = false
    /// Serializes the account-bound store lifecycle across rapid
    /// transitions: every sign-in/sign-out cancels its predecessor, so a
    /// late sign-out close can never unbind a newer sign-in's file
    /// (open-after-close).
    @State private var lifecycleTask: Task<Void, Never>?
    /// The gate-preloaded first-paint snapshot (steady-track-launch): set
    /// alongside `boundUserID` once bind, seed, and the snapshot load all
    /// succeed, so the shell mounts with complete data and the first Track
    /// paint never shows an empty store. Nil when no snapshot was resolved
    /// (preload failure) — the shell still mounts and `TrackViewModel`
    /// loads on appear with the recoverable error path.
    @State private var launchSnapshot: TrackSnapshot?
    /// The gate-preloaded Today projection (timer-capture-experience
    /// 12.3): set alongside `launchSnapshot` once bind, seed, and both
    /// snapshot loads all succeed, so Track's progress control paints
    /// actual counts on first paint instead of flashing 0/0 until the
    /// first tab-return, foreground return, or sync-cycle exit reloads.
    /// Nil when no snapshot was resolved (preload failure) — the shell
    /// still mounts and `PlannerViewModel` loads on appear. Cleared with
    /// `launchSnapshot` on sign-out.
    @State private var launchPlannerSnapshot: PlannerToday.Preloaded?
    /// Auth-gate deletion state: the one-time pending-Apple-unlink notice
    /// (set when a submit completes with durable pending revocation) and the
    /// account id offered confirmed-cleanup retry after a post-purge local
    /// failure. Loaded when the signed-out branch appears; dismissing either
    /// never touches another account.
    @State private var showPendingUnlinkNotice = false
    @State private var cleanupRetryAccountID: String?

    var body: some View {
        Group {
            if session.isRestoring {
                // Unresolved restore: blank background, never the auth flow
                // — a restorable session must not flash the login screen
                // while `/me` is in flight. The color matches the OS launch
                // screen, so the handoff is invisible (steady-track-launch:
                // no splash, skeleton, spinner, or fade anywhere).
                launchBlank
            } else {
                gatedContent
            }
        }
            .background(Theme.backgroundPrimary.ignoresSafeArea())
            .task {
                // Restores a cached session (signed-in → the binding
                // placeholder above mounts and runs the startup) or leaves
                // the gate up. Restore already signs in optimistically from
                // cache before `/me` returns; the post-resolve trigger below
                // converges sync on verified credentials.
                await container.authService.restoreSession()
                // The launch dataset: a persisted guest choice restores the
                // guest shell (no Welcome flash); otherwise a signed-in
                // session owns its account; otherwise Welcome. A
                // signed-in session WITH a guest choice means an enrollment
                // (or its crash recovery) — adoption owns the shell.
                container.resolveActiveDataset(sessionID: signedInUserID())
                if let syncID = container.syncAccountID() {
                    container.syncController.resume(userID: syncID)
                }
            }
            .onChange(of: session.state) { _, newState in
                switch newState {
                case .signedIn:
                    break
                case .signedOut:
                    beginSignOut()
                }
            }
            .onChange(of: container.connectivity.isConnected) { _, connected in
                if connected, let syncID = container.syncAccountID() {
                    container.syncController.resume(userID: syncID)
                }
            }
            // Single foreground path (fix-database-suspension-kill):
            // `DatabaseSuspension` posts `didResumeNotification`
            // synchronously from its own `willEnterForeground` observer, so
            // a foreground subscription here alongside the resume one would
            // run both handlers for every return: the first `resume` starts
            // a cycle and the second chains a redundant second full cycle
            // (double pull/drain plus a second orphaned-activities sweep).
            // The resume signal implies a foreground return and carries
            // resumable access (a foreground read that raced ahead of the
            // queue resume fails silent and retries here), so it owns the
            // foreground trigger alone — sync resume, orphan reap, and bind
            // retry together.
            .onReceive(NotificationCenter.default.publisher(for: DatabaseSuspension.didResumeNotification)) { _ in
                // Foregrounding never touches the undo buffer (buffered
                // deletions stay restorable until their push succeeds).
                if let syncID = container.syncAccountID() {
                    container.syncController.resume(userID: syncID)
                    // Island Stop while suspended: the Darwin signal may
                    // have been missed, so reap here too (the entry-recency
                    // heuristic resolves Saved-vs-silent; live-activities D8).
                    Task { await container.timerService.endOrphanedActivities() }
                    // Bind retry, gated on a suspension-classified refusal:
                    // `boundUserID` is also nil while `beginSignIn` is still
                    // in flight (restarting it here would cancel the live
                    // prepare and redo the deletion-coordinator resume) and
                    // after a genuine bind failure (which would rerun
                    // cleanup on every foreground). An in-flight bind holds
                    // no error and a genuine failure is not
                    // suspension-classified, so only a refused bind retries.
                    if boundUserID == nil,
                       case let .signedIn(current) = session.state,
                       current.id == syncID,
                       let openError = container.localStoreOpenError,
                       DatabaseSuspension.isSuspensionError(openError) {
                        beginSignIn(userID: current.id)
                    }
                } else if case .guest(let guestID) = container.activeDataset,
                          boundGuestID == nil,
                          let openError = container.localStoreOpenError,
                          DatabaseSuspension.isSuspensionError(openError) {
                    beginGuest(datasetID: guestID)
                }
            }
            // Adoption commit fast-path (optional-account-sync): the handoff
            // already rebound the main store, activated sync, and published
            // the account dataset — mount the account shell directly with
            // fresh (nil) snapshots instead of re-running the bind hold.
            .onReceive(NotificationCenter.default.publisher(for: .activeDatasetChanged)) { note in
                if let accountID = note.object as? String,
                   case let .signedIn(current) = session.state,
                   current.id == accountID {
                    boundGuestID = nil
                    launchSnapshot = nil
                    launchPlannerSnapshot = nil
                    boundUserID = accountID
                    SentryReporter.setUserID(accountID)
                }
            }
    }

    /// The pre-mount hold: full-bleed background only, matching the OS
    /// launch screen color — the handoff from the system launch image is
    /// invisible, and there is deliberately no brand, text, spinner, or
    /// skeleton here (steady-track-launch: nothing says "wait").
    private var launchBlank: some View {
        Theme.backgroundPrimary
            .ignoresSafeArea()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityHidden(true)
    }

    /// The launch gate (restoring resolved): Welcome full-screen while
    /// signed out with no guest dataset, the guest shell while local-only,
    /// the adoption shell while an enrollment is pending, and the account
    /// shell once the account's store is bound, seeded, and
    /// snapshot-loaded — the first paint is complete
    /// (steady-track-launch).
    private var gatedContent: some View {
        Group {
            switch session.state {
        case .signedIn(let current):
            switch container.activeDataset {
            case .guest(let guestID):
                // Signed in from the guest shell (Enable sync): the guest
                // stays mounted and usable while adoption runs; the commit
                // flips `activeDataset`, mounting the account shell.
                guestBranch(guestID: guestID, adoptingAs: current.id)
            case .account(let accountID) where accountID == current.id:
                accountBranch(userID: current.id)
            case .account, nil:
                // Direct sign-in (no dataset yet) or a stale dataset
                // marker: bind the account file, then reveal.
                accountBranch(userID: current.id)
            }
        case .signedOut:
            switch container.activeDataset {
            case .guest(let guestID):
                guestBranch(guestID: guestID, adoptingAs: nil)
            case .account, nil:
                AuthFlowView()
                    .task { await loadGateDeletionState() }
                    .overlay(alignment: .top) {
                        if showPendingUnlinkNotice {
                            pendingUnlinkBanner
                        }
                    }
                    .alert(
                        L10n.accountCleanupRetryTitle.text,
                        isPresented: Binding(
                            get: { cleanupRetryAccountID != nil },
                            set: { if !$0 { cleanupRetryAccountID = nil } }
                        )
                    ) {
                        Button(L10n.accountCleanupRetryConfirm.text) {
                            Task { await retryGateCleanup() }
                        }
                        .accessibilityIdentifier("GateCleanupRetryButton")
                        Button(L10n.commonOk.text, role: .cancel) { cleanupRetryAccountID = nil }
                    } message: {
                        Text(L10n.accountCleanupRetryMessage.text)
                    }
            }
        }
        }
    }

    /// The account branch: the shell once the account's file is bound, the
    /// bind hold (then reveal) otherwise. A failed bind keeps the gate up
    /// with the error surfaced instead of the shell — the store is unbound,
    /// so no tracker read may mount.
    private func accountBranch(userID: String) -> some View {
        Group {
            if boundUserID == userID {
                AppShellView(
                    vm: AppShellViewModel(),
                    container: container,
                    trackSnapshot: launchSnapshot,
                    plannerSnapshot: launchPlannerSnapshot
                )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                // Bind-then-reveal: the gate holds a blank background (never
                // a spinner or splash) until the account's file is bound. The
                // startup runs here — not in `onChange` — so it fires on
                // every shell mount, including the restore-driven one.
                if container.localStoreOpenError != nil {
                    // Bind failure dead-ends here without an escape hatch:
                    // beginSignIn (the only site that clears the error via
                    // openLocalStore) runs solely in the blank hold below,
                    // and the shell with Profile's sign-out is unreachable
                    // while this gate is up. So offer sign-out right here
                    // (same L10n key + logout shape as ProfileView) — the
                    // next sign-in retries the bind.
                    VStack(spacing: 12) {
                        Text(L10n.errorLocalPersistence.text)
                            .font(.footnote)
                            .foregroundStyle(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .accessibilityIdentifier("LocalStoreOpenError")
                        Button(L10n.profileSignOut.text, role: .destructive) {
                            Task { await container.signOut() }
                        }
                        .accessibilityIdentifier("GateSignOutButton")
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    launchBlank
                        .task { beginSignIn(userID: userID) }
                }
            }
        }
    }

    /// The guest branch: the shell once the guest file is bound, the bind
    /// hold otherwise. While `adoptingAs` is set (signed in from the guest
    /// shell), the same guest shell stays mounted and usable during
    /// destination preparation, with the adoption overlay on top; the
    /// commit flips the dataset and mounts the account shell.
    private func guestBranch(guestID: String, adoptingAs userID: String?) -> some View {
        Group {
            if boundGuestID == guestID {
                AppShellView(
                    vm: AppShellViewModel(),
                    container: container,
                    trackSnapshot: launchSnapshot,
                    plannerSnapshot: launchPlannerSnapshot
                )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .overlay(alignment: .top) {
                        if userID != nil {
                            adoptionOverlay
                        }
                    }
                    .task {
                        if let userID {
                            await runAdoptionIfNeeded(userID: userID, guestID: guestID)
                        }
                    }
            } else {
                if container.localStoreOpenError != nil {
                    guestBindFailureView(guestID: guestID)
                } else {
                    launchBlank
                        .task { beginGuest(datasetID: guestID) }
                }
            }
        }
    }

    /// Guest bind-failure escape hatch: Retry re-runs the bind, and Delete
    /// local data discards the corrupt file and returns to Welcome — a
    /// persistently unopenable guest file must never strand the gate with no
    /// way out (unlike the account branch, no sign-out escape exists here:
    /// there is no session to sign out of). Destructive start-over reuses
    /// the guest delete confirmation (Profile precedent): a single
    /// accidental tap must never permanently erase the guest file — the
    /// seeding-failure case opens a valid file, so data loss would be
    /// silent. Extracted so `guestBranch` stays within the function-body
    /// limit.
    private func guestBindFailureView(guestID: String) -> some View {
        VStack(spacing: 12) {
            Text(L10n.errorLocalPersistence.text)
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("LocalStoreOpenError")
            Button(L10n.syncEnrollmentRetry.text) {
                beginGuest(datasetID: guestID)
            }
            .accessibilityIdentifier("GateGuestRetryButton")
            Button(L10n.guestDeleteLocalData.text, role: .destructive) {
                showGateGuestEraseConfirm = true
            }
            .accessibilityIdentifier("GateGuestStartOverButton")
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .alert(L10n.guestDeleteLocalDataConfirmTitle.text, isPresented: $showGateGuestEraseConfirm) {
            Button(L10n.profileEraseConfirm.text, role: .destructive) {
                Task { await container.discardFailedGuestDataset(guestID) }
            }
            Button(L10n.profileEraseCancel.text, role: .cancel) {}
        } message: {
            Text(L10n.guestDeleteLocalDataConfirmMessage.text)
        }
    }

    /// Runs once per signed-in shell mount: every sign-in path (fresh OTP/
    /// Apple sign-in, silent session restore at launch, re-login) lands here.
    /// Ordering matters (seed-before-reveal): the account's file is opened
    /// (`lifio_<userId>.db` via `prepareAccountStore`, account-bound-store
    /// spec — nothing may touch a tracker file before an account is bound),
    /// a restart finalizes deletions buffered by the previous process, and
    /// starter categories seed idempotently (per-file marker) — all BEFORE
    /// the shell mounts, so the first Track paint already carries the seed.
    /// The first Track snapshot resolves in the same step (steady-track-launch),
    /// so the first paint carries local recents and the running draft too.
    /// Sync activation (pull-first first-sync, sync-client spec) runs after
    /// the reveal, in the background; Track converges on pulled data via its
    /// sync-exit reload.
    ///
    /// The caller cancels superseded lifecycles, so every suspension point
    /// re-checks cancellation and the live session: a sign-out that lands
    /// mid-prepare must neither reveal the shell nor activate sync for it.
    private func beginSignIn(userID: String) {
        lifecycleTask?.cancel()
        lifecycleTask = Task {
            if Task.isCancelled { return }
            // Deletion-lifecycle resume: finishes another account's delayed
            // cleanup (exact UUID only), re-fences our own pending intent,
            // and (re)starts native Apple observation. Never touches the
            // newly active account's files or session.
            await container.deletionCoordinator.resume(accountID: userID)
            if Task.isCancelled { return }
            let ready = await container.prepareAccountStore(userID: userID)
            if Task.isCancelled { return }
            guard case let .signedIn(current) = session.state, current.id == userID else { return }
            // A failed prepare leaves the store unbound (failed open) or
            // bound-but-unseeded (failed seed): either way the gate stays up
            // (the error is surfaced via `localStoreOpenError` above) and
            // `boundUserID` is never set — no tracker read may mount. The
            // next sign-in (or relaunch restore) retries the prepare.
            guard ready else { return }
            // Best-effort snapshot: the shell mounts with it and paints
            // complete; on failure the snapshot stays nil and TrackViewModel
            // loads on appear with the recoverable error path. Either way
            // `boundUserID` is set in the same MainActor turn, so the mount
            // never observes a half-prepared gate.
            // The two preloads overlap (`async let`): both are read-only
            // store queries serialized by the queue, so the gate pays the
            // max instead of the sum on every sign-in/restore. Each `try?`
            // still applies independently — one failing never nils the other.
            async let trackSnapshot = container.timerService.loadSnapshot(recentsLimit: TrackViewModel.recentsLimit)
            async let plannerSnapshot = PlannerViewModel.preload(store: container.localStore)
            launchSnapshot = try? await trackSnapshot
            // Same-step Today preload (timer-capture-experience 12.3):
            // the progress control reads the planner snapshot directly,
            // and nothing reloads it before first paint otherwise.
            launchPlannerSnapshot = try? await plannerSnapshot
            if Task.isCancelled { return }
            guard case let .signedIn(current) = session.state, current.id == userID else { return }
            boundUserID = userID
            // Direct sign-in owns its account dataset: publish it before
            // activation so sync resume/history paths (which read
            // `syncAccountID()`) work for the rest of the process, not just
            // after a relaunch. The guest branch never runs this — adoption
            // publishes the account dataset on commit instead.
            container.activeDataset = .account(userID)
            // The account shell is mounted: no stale guest reveal may
            // survive beside it (covers the missed-commit-notification
            // path — the fast-path already clears these on commit).
            boundGuestID = nil
            // Crash-reporting identity (observability Stage 0): opaque
            // account id only, never email.
            SentryReporter.setUserID(userID)
            container.syncController.activate(userID: userID)
        }
    }

    /// Runs once per guest shell mount: opens the guest dataset file
    /// (`lifio_guest_<datasetID>.db` via `prepareGuestStore`), finalizes
    /// deletions buffered by the previous process, and seeds the starter
    /// categories — all BEFORE the shell mounts, so the first Track paint
    /// already carries the guest snapshot (same bind-then-reveal contract
    /// as `beginSignIn`). No sync activation ever runs for a guest: the
    /// guest dataset must never produce relay work (sync-client spec).
    ///
    /// The pending account-close (sign-out teardown) is awaited first: the
    /// store actor serializes the close and this open, but arrival order
    /// is not guaranteed, so an explicit wait keeps the close from landing
    /// after the open and stranding the fresh guest unbound.
    private func beginGuest(datasetID: String) {
        lifecycleTask?.cancel()
        // Capture the pending teardown BEFORE replacing the slot: awaiting
        // the slot itself would await this task (deadlock). The store actor
        // serializes the close and this open, but arrival order is not
        // guaranteed — the explicit wait keeps the close from landing after
        // the open and stranding the fresh guest unbound.
        let previousTeardown = lifecycleTask
        lifecycleTask = Task {
            await previousTeardown?.value
            if Task.isCancelled { return }
            // A sign-out that lands mid-prepare must not reveal the shell:
            // the branch re-checks the live dataset below.
            let ready = await container.prepareGuestStore(datasetID: datasetID)
            if Task.isCancelled { return }
            guard case .guest(let active) = container.activeDataset, active == datasetID else { return }
            // A failed prepare leaves the store unbound: the gate stays up
            // with the error (the branch offers retry + fresh start) and
            // `boundGuestID` is never set — no tracker read may mount.
            guard ready else { return }
            async let trackSnapshot = container.timerService.loadSnapshot(recentsLimit: TrackViewModel.recentsLimit)
            async let plannerSnapshot = PlannerViewModel.preload(store: container.localStore)
            launchSnapshot = try? await trackSnapshot
            launchPlannerSnapshot = try? await plannerSnapshot
            if Task.isCancelled { return }
            guard case .guest(let active) = container.activeDataset, active == datasetID else { return }
            boundGuestID = datasetID
            // A signed-out device attributes crashes to no account: clear
            // any previous account identity (observability Stage 0). The
            // adoption fast-path sets the account id on commit.
            if case .signedOut = session.state {
                SentryReporter.setUserID(nil)
            }
        }
    }

    /// Starts the guest → account enrollment once the guest shell is
    /// mounted (optional-account-sync): destination staging runs with the
    /// guest shell usable, then the handoff claims, imports, and commits.
    /// The commit flips `activeDataset`, mounting the account shell; the
    /// overlay surfaces progress and retry. Re-entry (re-renders, crash
    /// recovery relaunches) resumes the same transfer idempotently.
    private func runAdoptionIfNeeded(userID: String, guestID: String) async {
        guard adoptionTask == nil else { return }
        guard !adoption.isBusy else { return }
        if case .done(let accountID) = adoption.phase, accountID == userID { return }
        adoptionTask = Task {
            defer { adoptionTask = nil }
            do {
                try await adoption.enroll(
                    accountID: userID,
                    guest: container.localStore,
                    guestDatasetID: guestID
                )
            } catch {
                // Phase already records the outcome (`.failed`, or `.idle`
                // after cancel) — the overlay reads it. Nothing to report
                // through the task itself.
            }
        }
        await adoptionTask?.value
    }

    /// Non-blocking adoption progress (optional-account-sync): preparation
    /// and commit keep the guest shell usable underneath; only dismissal
    /// before the commit cancels. A failed enrollment offers retry without
    /// losing the guest dataset.
    private var adoptionOverlay: some View {
        Group {
            switch adoption.phase {
            case .preparing:
                HStack(spacing: 8) {
                    ProgressView()
                    Text(L10n.syncEnrollmentPreparing.text)
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                    Button(L10n.syncEnrollmentCancel.text) {
                        adoption.cancel()
                        adoptionTask?.cancel()
                        // A bare cancel would strand the signed-in guest
                        // shell with no retry path (the sheet only
                        // dismisses on a session transition). Surface the
                        // cancel as a retryable failure instead.
                        adoption.fail(AdoptionError.cancelled.message)
                    }
                    .accessibilityIdentifier("AdoptionCancelButton")
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Theme.backgroundPrimary)
                .accessibilityIdentifier("AdoptionProgressBanner")
            case .committing:
                HStack(spacing: 8) {
                    ProgressView()
                    Text(L10n.syncEnrollmentPreparing.text)
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Theme.backgroundPrimary)
                .accessibilityIdentifier("AdoptionProgressBanner")
            case .failed(let message):
                HStack(spacing: 8) {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                    Button(L10n.syncEnrollmentRetry.text) {
                        adoption.reset()
                        Task {
                            if case .guest(let guestID) = container.activeDataset,
                               case let .signedIn(current) = session.state {
                                await runAdoptionIfNeeded(userID: current.id, guestID: guestID)
                            }
                        }
                    }
                    .accessibilityIdentifier("AdoptionRetryButton")
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Theme.backgroundPrimary)
                .accessibilityIdentifier("AdoptionErrorBanner")
            case .idle, .done:
                EmptyView()
            }
        }
    }

    /// Loads auth-gate deletion state when the signed-out branch appears:
    /// the pending-unlink notice (if the last submit completed with durable
    /// pending Apple revocation) and cleanup retry (if a confirmed deletion
    /// left a local marker behind).
    private func loadGateDeletionState() async {
        showPendingUnlinkNotice = container.deletionCoordinator.lastOutcomeWasPendingRevocation
        let markers = await container.deletionCoordinator.pendingCleanupAccounts()
        cleanupRetryAccountID = markers.first
    }

    /// One-time pending Apple-unlink notice: informational only, never a
    /// confirmation. Dismissing clears it without touching any account.
    private var pendingUnlinkBanner: some View {
        HStack {
            Text(L10n.accountPendingAppleUnlink.text)
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Button(L10n.commonOk.text) {
                container.deletionCoordinator.dismissPendingUnlinkNotice()
                showPendingUnlinkNotice = false
            }
        }
        .padding()
        .background(Theme.backgroundPrimary)
        .accessibilityIdentifier("GatePendingUnlinkBanner")
    }

    /// Retries confirmed cleanup for the exact UUID from the gate, then
    /// reloads the remaining markers: a second pending account is offered
    /// next instead of hiding until the gate re-appears.
    private func retryGateCleanup() async {
        guard let accountID = cleanupRetryAccountID else { return }
        _ = await container.deletionCoordinator.retryCleanup(accountID: accountID)
        cleanupRetryAccountID = await container.deletionCoordinator.pendingCleanupAccounts().first
    }

    /// Tears down the signed-in lifecycle on every transition to `.signedOut`
    /// (optional-account-sync): stops sync, closes the account's file
    /// (logout keeps all files), and returns to Welcome with no dataset
    /// bound — both explicit sign-out and session locks (revocation /
    /// exhaustion) land on Welcome with guest use available. A fresh guest
    /// dataset is created only when the user taps Welcome's "Continue
    /// without an account". A guest that was already active (revocation
    /// during enrollment) stays exactly as it is — the lock never rotates
    /// it away.
    /// The close runs only after the in-flight cycle actually ended and
    /// only while still signed out, so a fast re-login's file stays bound
    /// (open-after-close). Stale auth routes are cleared so the gate never
    /// reopens on a pre-filled OTP screen.
    private func beginSignOut() {
        // Sync stops before the file closes: an in-flight cycle aborts at
        // its next stage guard, then the account's file goes dormant.
        container.syncController.deactivate()
        // An in-flight enrollment cannot survive the session loss: cancel
        // preparation (a committing handoff is already past cancel and
        // runs to completion through the receipt).
        adoption.cancel()
        adoptionTask?.cancel()
        adoption.reset()
        // Crash-reporting identity (observability Stage 0): a signed-out
        // device must not attribute later crashes to the previous account.
        SentryReporter.setUserID(nil)
        container.navigation.path = []
        container.navigation.resetTapRequests()
        boundUserID = nil
        launchSnapshot = nil
        launchPlannerSnapshot = nil
        // A stale bind error must never leak into a later sign-in: the error
        // branch's sign-out is the only escape from a failed bind, and the
        // next beginSignIn clears on entry anyway — belt and braces.
        container.localStoreOpenError = nil
        // Sign-out always returns to Welcome with no dataset bound: clear
        // an account marker so the gate shows Welcome instead of mounting
        // a guest shell the user never chose. A fresh guest dataset is
        // created only via Welcome's "Continue without an account".
        // An already-active guest is never rotated.
        if case .account = container.activeDataset {
            container.activeDataset = nil
        }
        lifecycleTask?.cancel()
        lifecycleTask = Task {
            // Other-device deletion check: after a generic session rejection
            // the monitor confirms deletion with the original UUID's own
            // valid status credential, or locks with files intact. Explicit
            // sign-outs cleared their monitoring in `AuthService.logout`, so
            // this is a no-op for them.
            _ = await container.deletionCoordinator.handleSessionRejection()
            await waitForSyncShutdown()
            guard !Task.isCancelled else { return }
            // Rapid re-login flips the state before the close runs: skip it.
            // The guard and the close share one MainActor turn, so no flip
            // can slip between them — the close always precedes a later open.
            guard case .signedOut = session.state else { return }
            await container.closeLocalStore()
        }
    }

    /// Waits until SyncController's in-flight cycle actually ends
    /// (`deactivate()` only requests cancellation) so `closeLocalStore`
    /// never pulls the file out from under a running cycle — which would
    /// surface `notBound` as `.error` instead of `.inactive` and strand the
    /// next sign-in's `activate` (it only runs from `.inactive`). Bounded:
    /// the cycle is already cancelled, so it resolves on its next
    /// suspension point. Delegates to the controller's state publisher
    /// (no busy-poll).
    private func waitForSyncShutdown() async {
        await container.syncController.waitForCycleEnd(timeout: 2)
    }

    /// The authenticated session's `userId`, or nil when signed out.
    /// Feeds launch dataset resolution (a signed-in session with no guest
    /// choice owns its account).
    private func signedInUserID() -> String? {
        if case let .signedIn(session) = session.state { return session.id }
        return nil
    }
}
