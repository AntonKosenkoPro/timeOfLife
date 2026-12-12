// swiftlint:disable file_length
import Foundation
import OSLog
import SwiftUI

import LifioLiveActivityCore

/// Composition root. Builds the real production graph and exposes the
/// objects views/view models need. Everything is injectable for tests.
///
/// The local store is account-bound (account-bound-store spec): it starts
/// UNBOUND and binds to the signed-in account's `lifio_<userId>.db` file.
/// `TimerService`, `UndoBufferStore`, and `SyncController` all hold the same
/// `LocalStore` actor instance, so every view/feature resolves the ACTIVE
/// account's data through `container.localStore` — the accessor shape is
/// stable across account changes (no service-graph rebuild needed).
/// The tracker dataset the shell presents (optional-account-sync): either
/// the local-only guest dataset or one authenticated account. At most one
/// dataset is bound and mutable at a time; the other (dormant accounts, a
/// retired guest) is inaccessible to tracker surfaces.
enum ActiveDataset: Equatable {
    /// Local-only use: the string is the guest dataset id.
    case guest(String)
    /// Authenticated use: the string is the account user id.
    case account(String)
}

@MainActor
final class AppContainer: ObservableObject {
    private let baseURL: URL
    private let apiClient: APIClient
    private let keychain: KeychainStoring
    private let sessionCache: SessionCache
    private let repository: AuthRepository
    let sessionStore: SessionStore
    let navigation: AppNavigationStack
    let connectivity: Connectivity
    let authService: AuthService
    let appleService: AppleSignInService
    let timerService: TimerService
    /// Owns the account-deletion lifecycle (submit, status resolution,
    /// scoped cleanup). Wired with the same graph pieces as everything else.
    let deletionCoordinator: AccountDeletionCoordinator
    /// The local-only dataset choice (optional-account-sync): the guest
    /// dataset id chosen via Welcome, restored on relaunch, retired on
    /// adoption. Published so `RootView` can gate the shell on it.
    let guestDatasets: GuestDatasetStore
    /// One-way guest → account adoption (optional-account-sync): stages
    /// the destination and commits the handoff. Also the Stop
    /// serialization gate (`TimerService.handoffGate`).
    let adoption: GuestAdoptionCoordinator
    /// The dataset the shell presents, or nil before launch resolution and
    /// after sign-out (fresh install with no guest and no session, or a
    /// signed-out device → Welcome). Published: `RootView` mounts the guest
    /// or account shell from this, and sync triggers consult it so guest
    /// pulls never run.
    @Published var activeDataset: ActiveDataset?
    /// The active account's local store. UNBOUND until `openLocalStore()`
    /// runs on sign-in/restored session; before that every tracker operation
    /// fails with `LocalStore.LocalStoreError.notBound`.
    let localStore: LocalStore
    let undoBuffer: UndoBufferStore
    let syncController: SyncController
    /// The last `openLocalStore` failure (disk-full, corrupt file, migration
    /// error — and, as of the complexity-reduction pass, integrity failures
    /// too: an `invalidUserID`/`accountMismatch` bind leaves the store
    /// cleanly unbound and surfaces here instead of crashing on sign-in; the
    /// gate stays up with the error and the next sign-in retries the bind).
    /// `openLocalStore` stays non-throwing because `RootView` awaits it
    /// inline during startup.
    @Published var localStoreOpenError: Error?
    /// Strong reference to the holder that wires the API client's refresh hook
    /// back to `authService`. If this were not retained, the holder would
    /// deallocate after `production()` returns and token refresh would fail.
    private let clientHolder: APIClientHolder?

    private static let logger = Logger(subsystem: "com.antonkosenko.timeoflifeapp", category: "store")

    init(
        baseURL: URL,
        apiClient: APIClient,
        keychain: KeychainStoring,
        sessionCache: SessionCache,
        repository: AuthRepository,
        sessionStore: SessionStore,
        navigation: AppNavigationStack,
        connectivity: Connectivity,
        authService: AuthService,
        appleService: AppleSignInService,
        timerService: TimerService,
        localStore: LocalStore,
        undoBuffer: UndoBufferStore,
        syncController: SyncController,
        clientHolder: APIClientHolder? = nil,
        deletionCoordinator: AccountDeletionCoordinator? = nil,
        guestDatasets: GuestDatasetStore? = nil,
        adoption: GuestAdoptionCoordinator? = nil
    ) {
        self.baseURL = baseURL
        self.apiClient = apiClient
        self.keychain = keychain
        self.sessionCache = sessionCache
        self.repository = repository
        self.sessionStore = sessionStore
        self.navigation = navigation
        self.connectivity = connectivity
        self.authService = authService
        self.appleService = appleService
        self.timerService = timerService
        self.localStore = localStore
        self.undoBuffer = undoBuffer
        self.syncController = syncController
        self.clientHolder = clientHolder
        self.guestDatasets = guestDatasets ?? GuestDatasetStore()
        let adoptionCoordinator = adoption ?? GuestAdoptionCoordinator { [connectivity] store, accountID in
            SyncController(
                store: store,
                remote: OfflineCatalog(),
                connectivity: connectivity
            ) { accountID }
        }
        self.adoption = adoptionCoordinator
        timerService.handoffGate = adoptionCoordinator
        self.deletionCoordinator = deletionCoordinator ?? AccountDeletionCoordinator(
            repository: repository,
            deletionStorage: authService.deletionStorage,
            keychain: keychain,
            sessionStore: sessionStore,
            cache: sessionCache,
            syncController: syncController,
            localStore: localStore,
            timerService: timerService,
            navigation: navigation,
            connectivity: connectivity,
            appleService: appleService,
            authService: authService
        )
        registerReapCheck()
        // Starts the database lifecycle policy (fix-database-suspension-kill):
        // `init` runs on foreground and background launches alike, so this
        // covers both. Idempotent; safe in tests and previews.
        DatabaseSuspension.shared.start()
    }

    /// Registers the background reap check (live-activities BG chain): a
    /// background launch runs `AppContainer.init` too, so registering here
    /// covers both foreground and background launches. The handler runs
    /// the orphan-reap funnel (which resolves Saved-vs-silent itself) and
    /// re-arms only while a draft is still live — a finished run ends the
    /// chain, and the next Start re-arms it.
    ///
    /// Suspension bracketing (fix-database-suspension-kill): the handler
    /// resumes the database on entry (a resumed-process launch inherits
    /// parked queues), works, then re-parks only while it still owns the
    /// window. Expiration preempts via the suspension post (interrupting
    /// any in-flight store read, which then fails closed as "no draft" is
    /// never inferred from an error), completes exactly once, and never
    /// re-arms. The generation guard keeps a stale expiration from
    /// re-suspending queues after a newer foreground resume.
    private func registerReapCheck() {
        BackgroundReapScheduler.register { [weak self] in
            guard let self else { return false }
            await self.timerService.endOrphanedActivities()
            // Fail-open toward re-arming: an unreadable store must not drop
            // the chain (the funnel itself already failed closed by ending
            // nothing), or a transient DB error would strand a live banner.
            let draft: RunningTimerDraft?
            do {
                draft = try await self.timerService.runningTimerDraft()
            } catch {
                return true
            }
            return draft != nil
        }
    }

    /// Default production graph wired against `AppConfig.baseURL`. The local
    /// store is built unbound; call `openLocalStore(userID:)` once the
    /// session resolves (restore on launch, verify/apple on login) and
    /// `closeLocalStore()` on sign-out — account-bound-store spec.
    static func production() -> AppContainer {
        let baseURL = AppConfig.baseURL
        // Debug-only MetricKit spike harness (Stage 1, task 7.1): logs
        // payload classes/sizes/frequency, never uploads.
        MetricKitHarness.shared.start()
        let keychain = KeychainStore()
        // The cache must write the session id to the App Group defaults —
        // the same store `ActiveAccountFileResolver` reads for the shared
        // session marker. The id is additionally mirrored to the
        // group-container sidecar file, which is what extension processes
        // actually read (suite UserDefaults detach from cfprefsd in
        // extensions).
        let sessionCache = SessionCache(
            defaults: UserDefaults(suiteName: LocalStore.appGroupID) ?? .standard,
            sessionFileURL: ActiveAccountFileResolver.sessionFileURL()
        )
        let sessionStore = SessionStore()
        let navigation = AppNavigationStack()
        let connectivity = NetworkMonitor()
        let localStore = LocalStore()
        let timerService = TimerService(store: localStore)

        let auth = Self.makeAuthGraph(
            baseURL: baseURL,
            keychain: keychain,
            sessionCache: sessionCache,
            sessionStore: sessionStore
        )
        let (catalog, undoBuffer, syncController) = Self.makeSyncGraph(
            client: auth.client,
            localStore: localStore,
            connectivity: connectivity,
            sessionStore: sessionStore
        )

        let container = AppContainer(
            baseURL: baseURL,
            apiClient: auth.client,
            keychain: keychain,
            sessionCache: sessionCache,
            repository: auth.repository,
            sessionStore: sessionStore,
            navigation: navigation,
            connectivity: connectivity,
            authService: auth.authService,
            appleService: auth.appleService,
            timerService: timerService,
            localStore: localStore,
            undoBuffer: undoBuffer,
            syncController: syncController,
            clientHolder: auth.clientHolder,
            guestDatasets: GuestDatasetStore(
                defaults: UserDefaults(suiteName: LocalStore.appGroupID) ?? .standard
            ),
            adoption: Self.makeAdoptionCoordinator(catalog: catalog, connectivity: connectivity)
        )
        // The handoff commit needs the account lifecycle (rebind, retire,
        // publish, activate) — assigned post-init to avoid a self-capture
        // during initialization. Throwing: a failed rebind rejects the
        // commit so enrollment records `.failed`, not `.done`.
        container.adoption.onCommit = { [weak container] adoption, accountID in
            try await container?.completeAdoption(adoption, accountID: accountID)
        }
        return container
    }

    /// The auth graph for the production account lifecycle. Extracted so
    /// `production()` stays within the linter's function-body limit.
    private struct AuthGraph {
        var client: APIClient
        var clientHolder: APIClientHolder
        var repository: AuthRepository
        var authService: AuthService
        var appleService: AppleSignInService
    }

    private static func makeAuthGraph(
        baseURL: URL,
        keychain: KeychainStoring,
        sessionCache: SessionCache,
        sessionStore: SessionStore
    ) -> AuthGraph {
        let (client, clientHolder) = makeAuthClient(baseURL: baseURL, keychain: keychain)
        let repository = RemoteAuthRepository(client: client)
        let authService = AuthService(
            repository: repository,
            keychain: keychain,
            cache: sessionCache,
            sessionStore: sessionStore
        )
        clientHolder.service = authService
        return AuthGraph(
            client: client,
            clientHolder: clientHolder,
            repository: repository,
            authService: authService,
            appleService: AppleSignInService()
        )
    }

    /// The sync graph for the production account lifecycle: the relay
    /// client, the undo buffer, and the session-gated sync controller.
    /// Extracted so `production()` stays within the linter's function-body
    /// limit.
    private static func makeSyncGraph(
        client: APIClient,
        localStore: LocalStore,
        connectivity: Connectivity,
        sessionStore: SessionStore
    ) -> (RemoteCatalogRepository, UndoBufferStore, SyncController) {
        let catalog = RemoteCatalogRepository(client: client)
        let undoBuffer = UndoBufferStore(store: localStore)
        let syncController = SyncController(
            store: localStore,
            remote: catalog,
            connectivity: connectivity,
            telemetry: SyncTelemetry()
        ) { [weak sessionStore] in
            // The same-account guard reads the session user at guard time:
            // the session's `userId` must match the account `activate()`
            // bound, or the cycle is refused/aborted (sync-client spec).
            guard case let .signedIn(session) = sessionStore?.state else { return nil }
            return session.id
        }
        return (catalog, undoBuffer, syncController)
    }

    /// The guest → account adoption coordinator for the production graph:
    /// staging syncs run against the shared relay client and connectivity,
    /// settling under the destination account's own session guard.
    private static func makeAdoptionCoordinator(
        catalog: RemoteCatalogRepository,
        connectivity: Connectivity
    ) -> GuestAdoptionCoordinator {
        GuestAdoptionCoordinator { staging, accountID in
            SyncController(
                store: staging,
                remote: catalog,
                connectivity: connectivity,
                telemetry: SyncTelemetry()
            ) { accountID }
        }
    }

    // MARK: - Account-bound store lifecycle (account-bound-store spec)

    /// Binds the local store to the signed-in account: opens (creating if
    /// needed) `lifio_<userId>.db` in the App Group. Called by the signed-in
    /// path in `RootView` — restore-on-launch and both sign-in flows — and
    /// awaited before any store operation (undo commitAll, seeding, first
    /// sync cycle) touches the file.
    ///
    /// Every failure (integrity or retryable) is logged and surfaced via
    /// `localStoreOpenError` instead of crashing on sign-in: the store stays
    /// cleanly unbound and the gate stays up with the error.
    ///
    /// Returns whether the store is bound afterwards. The caller (`RootView`
    /// `beginSignIn`) MUST check this: a failed open leaves the store cleanly
    /// unbound, so mounting the shell on `false` would run every tracker read
    /// against `notBound`. The error is cleared on entry so a retry never sees
    /// a stale failure.
    @discardableResult
    func openLocalStore(userID: String) async -> Bool {
        localStoreOpenError = nil
        do {
            try await localStore.openAccount(userID: userID)
            return true
        } catch {
            localStoreOpenError = error
            Self.logger.error("LocalStore account binding failed: \(String(describing: error), privacy: .public)")
            // Sync-distress breadcrumb (observability Stage 0): fixed
            // string only — the error can carry file paths.
            SentryReporter.addSyncDistressBreadcrumb("local store open failed")
            return false
        }
    }

    /// Closes the active account file and keeps it on disk (logout keeps all
    /// files: dirty outbox + running timer draft stay in the dormant file).
    /// Called on the signed-out path in `RootView`.
    func closeLocalStore() async {
        await localStore.closeAccount()
    }

    /// Prepares the account's local store for shell reveal
    /// (fix-track-empty-after-reinstall): opens the account file, commits
    /// deletions buffered by the previous process, then seeds the starter
    /// categories — all BEFORE the caller reveals the shell, so the first
    /// Track paint already carries the seed and never flashes an empty
    /// store. Sync activation stays with the caller (background, post-reveal).
    ///
    /// Returns whether the store is bound AND seeded. The caller (`RootView`
    /// `beginSignIn`) MUST check this and must not reveal on `false`: the
    /// gate stays up with `localStoreOpenError` (same branch as a failed
    /// bind, with the same sign-out escape) and the next sign-in retries.
    /// `seedNames` defaults to the localized starter set; tests inject a
    /// short array to drive the seed-failure path.
    @discardableResult
    func prepareAccountStore(
        userID: String,
        seedNames: [String] = String.starterCategoryNames
    ) async -> Bool {
        let opened = await openLocalStore(userID: userID)
        guard opened else { return false }
        // Best-effort like before: a commit failure must not block reveal —
        // the buffer retries on the next launch.
        try? await undoBuffer.commitAll()
        do {
            _ = try await localStore.seedStarterCategoriesIfNeeded(names: seedNames)
        } catch {
            localStoreOpenError = error
            Self.logger.error("LocalStore starter seeding failed: \(String(describing: error), privacy: .public)")
            return false
        }
        return true
    }

    /// Explicit sign-out (optional-account-sync): clears the session and
    /// returns to Welcome with no dataset bound. A fresh guest dataset is
    /// created only when the user taps Welcome's "Continue without an
    /// account" (`chooseGuest`). An already-active guest dataset stays
    /// untouched. All user-initiated sign-outs route through here.
    func signOut() async {
        await authService.logout()
        if case .account = activeDataset {
            activeDataset = nil
        }
    }

    /// Deletes ONLY the active account's database file (explicit per-account
    /// Erase in Profile; never a side effect of logout/switch/revoke). The
    /// store ends unbound; the caller clears the session artifacts. Throwing:
    /// a failed file removal propagates so the UI can report it instead of
    /// claiming success. Refuses while a guest adoption is in flight
    /// (preparing or committing): the destination file may be the handoff
    /// target, so this throws `alreadyInProgress` and deletes nothing — and
    /// the store itself additionally refuses a retired dataset.
    func eraseLocalData() async throws {
        guard !adoption.isBusy else { throw AdoptionError.alreadyInProgress }
        try await localStore.eraseAll()
    }

    /// Deletes ONLY the active guest (local-only) dataset file (explicit
    /// guest Delete local data in Profile) and binds nothing afterwards:
    /// the guest choice is retired and the dataset cleared, so the gate
    /// returns to Welcome. Dormant account files are untouched, and an
    /// account-bound store is never erased through this path (nor a guest
    /// file through `eraseLocalData`). Refuses while a guest adoption is in
    /// flight and while the dataset is retired mid-handoff: the claim owns
    /// the file until the destination commits, so this throws and deletes
    /// nothing. The caller surfaces the error instead of claiming success.
    func eraseGuestLocalData() async throws {
        guard !adoption.isBusy else { throw AdoptionError.alreadyInProgress }
        guard case let .guest(datasetID) = activeDataset else { throw AdoptionError.noGuestDataset }
        // Retry after a failed removal: the store is already unbound (the
        // URL is retained for exactly this retry), so reopen the guest file
        // before the ownership check — otherwise a transient file failure
        // strands the shell against an unbound store with a permanently
        // unretryable throw. A reopen failure propagates (never masked as
        // noGuestDataset), and a retired dataset still refuses below.
        if await localStore.boundUserID == nil {
            try await localStore.openGuest(datasetID: datasetID)
        }
        guard await localStore.boundUserID == LocalStore.guestIdentity(datasetID: datasetID) else {
            throw AdoptionError.noGuestDataset
        }
        try await localStore.eraseGuestDataset()
        guestDatasets.retire()
        activeDataset = nil
        navigation.path = []
        navigation.resetTapRequests()
    }

    /// Discards an unbindable guest dataset (guest bind-failure escape
    /// hatch in the gate): deletes the corrupt file when present, retires
    /// the choice, clears the bind error, and binds nothing — the gate
    /// returns to Welcome. Never throws: a failed removal still retires
    /// the choice, so a corrupt file can never strand the gate. Only
    /// touches the named guest dataset; dormant account files are intact.
    /// Also sweeps guest files orphaned by earlier failed adoption cleanups.
    func discardFailedGuestDataset(_ datasetID: String) async {
        try? LocalStore.eraseGuest(datasetID: datasetID)
        guestDatasets.retire()
        if case let .guest(active) = activeDataset, active == datasetID {
            activeDataset = nil
        }
        localStoreOpenError = nil
        navigation.path = []
        navigation.resetTapRequests()
        sweepPendingGuestCleanups()
    }

    // MARK: - Guest datasets (optional-account-sync)

    /// Chooses a fresh guest dataset (Welcome's "Continue without an
    /// account" action only): persists the choice and publishes it as the
    /// active dataset. The caller binds it via `prepareGuestStore`.
    /// Idempotent while a guest is already active: a double-tap returns
    /// the existing choice instead of orphaning a fresh file per tap.
    @discardableResult
    func chooseGuest() -> String {
        if case let .guest(id) = activeDataset { return id }
        let id = guestDatasets.chooseNewGuest()
        activeDataset = .guest(id)
        return id
    }

    /// Resolves the active dataset at launch from durable state: the
    /// persisted guest choice wins (relaunch restores the guest shell
    /// without Welcome); otherwise a signed-in session owns its account;
    /// otherwise nil (fresh install → Welcome). Also sweeps guest files
    /// orphaned by earlier failed adoption cleanups (deferred retry).
    func resolveActiveDataset(sessionID: String?) {
        if let guestID = guestDatasets.currentGuestDatasetID {
            activeDataset = .guest(guestID)
        } else if let sessionID {
            activeDataset = .account(sessionID)
        } else {
            activeDataset = nil
        }
        sweepPendingGuestCleanups()
    }

    /// Deletes guest files orphaned by failed adoption cleanups
    /// (optional-account-sync): `completeAdoption` stashes the dataset id
    /// when the post-commit removal fails, instead of dropping the only
    /// handle to the file. Best-effort and file-scoped: a still-failing
    /// removal stays stashed for the next sweep; successes clear. Never
    /// touches account files (`eraseGuest` only resolves guest paths).
    /// `baseURL` overrides the App Group container (tests pin a throwaway
    /// directory; production uses the shared container).
    func sweepPendingGuestCleanups(in baseURL: URL? = nil) {
        for datasetID in guestDatasets.pendingCleanupIDs {
            do {
                try LocalStore.eraseGuest(datasetID: datasetID, in: baseURL)
                guestDatasets.clearPendingCleanup(datasetID)
            } catch {
                Self.logger.error("Deferred guest cleanup failed: \(String(describing: error), privacy: .public)")
            }
        }
    }

    /// The account id normal sync may run under: the bound account only
    /// when the shell presents that same account. Nil for guests (their
    /// pulls are silent no-ops), for unresolved launch, and while an
    /// enrollment still presents the guest dataset after sign-in.
    func syncAccountID() -> String? {
        guard case let .account(id) = activeDataset,
              case let .signedIn(session) = sessionStore.state,
              session.id == id
        else { return nil }
        return id
    }

    /// Binds the guest dataset for shell reveal (mirrors
    /// `prepareAccountStore`): opens the guest file, finalizes deletions
    /// buffered by the previous process, then seeds the starter categories
    /// — all BEFORE the caller reveals the shell, so the first Track paint
    /// already carries the guest snapshot.
    @discardableResult
    func prepareGuestStore(
        datasetID: String,
        seedNames: [String] = String.starterCategoryNames
    ) async -> Bool {
        do {
            try await localStore.openGuest(datasetID: datasetID)
        } catch {
            localStoreOpenError = error
            Self.logger.error("Guest store binding failed: \(String(describing: error), privacy: .public)")
            return false
        }
        // Crash recovery (optional-account-sync): a claim marker survived a
        // crash between the claim and the commit/cancel, and `bind()` kept
        // the retire fence up — the guest shell would be stranded retired.
        // With no session no adoption can finish the handoff, so release the
        // claim and let the guest continue with exactly the claimed snapshot
        // (the claim finalized deletions; nothing written after it exists).
        // A later re-enroll converges through the snapshot-bound receipt.
        // (Signed-in: the fence stays up and `runAdoptionIfNeeded` re-claims
        // and finishes the handoff.) The peek bypasses the fence, which
        // would otherwise refuse the very read that decides to release it.
        if case .signedOut = sessionStore.state,
           await localStore.peekGuestHandoffClaim() != nil {
            do {
                try await localStore.cancelGuestHandoffClaim()
            } catch {
                localStoreOpenError = error
                Self.logger.error("Guest claim release failed: \(String(describing: error), privacy: .public)")
                return false
            }
        }
        try? await undoBuffer.commitAll()
        do {
            _ = try await localStore.seedStarterCategoriesIfNeeded(names: seedNames)
        } catch {
            localStoreOpenError = error
            Self.logger.error("Guest starter seeding failed: \(String(describing: error), privacy: .public)")
            return false
        }
        return true
    }

    /// Applies the committed handoff on the main store (adoption
    /// coordinator `onCommit`): closes the retired guest binding, rebinds
    /// to the destination account, deletes the retired guest file, retires
    /// the guest choice, publishes the account dataset, and activates
    /// normal sync. Idempotent across crash recovery: the destination
    /// receipt makes the import a no-op on re-entry, and missing guest
    /// files are success.
    ///
    /// Throwing: the import already committed (receipt durable), so a
    /// failed rebind surfaces through the gate instead of stranding the
    /// shell — the dataset is cleared (never the dead guest: its file is
    /// retired) and enrollment records `.failed`. Recovery re-opens the
    /// account file, which already holds the committed import.
    func completeAdoption(_ adoption: GuestAdoptionImport, accountID: String) async throws {
        await localStore.closeAccount()
        do {
            try await localStore.openAccount(userID: accountID)
        } catch {
            // The main store is cleanly unbound and no dataset is
            // published: the signed-in gate falls back to the account bind
            // hold (with its sign-out escape), which retries the rebind.
            // Never leave `.guest` published here — the guest file is
            // retired, so that shell could neither read nor write.
            activeDataset = nil
            localStoreOpenError = error
            Self.logger.error("Adoption rebind failed: \(String(describing: error), privacy: .public)")
            throw error
        }
        do {
            try LocalStore.eraseGuest(datasetID: adoption.guestDatasetID)
        } catch {
            // The guest dataset is retired and unreferenced after this
            // point — but the id is STASHED for a deferred retry (the next
            // launch, discard, or adoption sweeps it) instead of being
            // dropped, so a failed removal no longer orphans the local-only
            // file on disk permanently while the handoff is presented as
            // complete.
            Self.logger.error("Adoption guest cleanup failed: \(String(describing: error), privacy: .public)")
            guestDatasets.stashPendingCleanup(adoption.guestDatasetID)
        }
        guestDatasets.retire()
        sweepPendingGuestCleanups()
        // A sign-out (or session lock) that landed mid-commit wins: never
        // publish the account dataset under a signed-out session. The
        // adopted data stays dormant in the account file for the next
        // sign-in instead of mounting a shell with no session behind it.
        guard case let .signedIn(current) = sessionStore.state, current.id == accountID else {
            await localStore.closeAccount()
            activeDataset = nil
            navigation.path = []
            navigation.resetTapRequests()
            return
        }
        activeDataset = .account(accountID)
        // The observer (`RootView` fast-path) reads the account id from
        // `object`: post it (never nil) so the commit mounts the account
        // shell directly instead of re-running the bind hold.
        NotificationCenter.default.post(name: .activeDatasetChanged, object: accountID)
        syncController.activate(userID: accountID)
        Task { [weak self] in
            guard let self else { return }
            if let draft = try? await self.localStore.timerDraft(),
               let startedAt = draft.startedAt {
                await self.timerService.refreshLiveActivity(
                    text: draft.activityText,
                    categoryIDs: draft.categoryIDs,
                    startedAt: startedAt
                )
            }
        }
    }

    /// Builds the API client and the back-reference holder used to break the
    /// auth-service / API-client initialization cycle. Kept separate so the
    /// production factory stays within the linter's function-body limit.
    private static func makeAuthClient(
        baseURL: URL,
        keychain: KeychainStoring
    ) -> (APIClient, APIClientHolder) {
        let clientHolder = APIClientHolder()
        let deviceIdentity = DeviceIdentityStore(keychain: keychain)
        let client = APIClient(
            baseURL: baseURL,
            session: URLSession.shared,
            accessTokenProvider: { [weak keychain] () async -> String? in
                // Tokens live in the single credential snapshot now (split
                // per-token Keychain keys are gone): an unreadable store
                // yields no token, and the refresh path keeps retry intent.
                guard let result = await keychain?.loadSnapshot(),
                      case .success(let snapshot) = result
                else { return nil }
                return snapshot?.accessToken
            },
            refreshHandler: { [weak clientHolder] () async throws -> String in
                guard let service = await clientHolder?.service else {
                    throw APIError.unauthorized
                }
                return try await service.performRefresh()
            },
            // Every session-carrying auth request must carry `X-Device-Id`
            // (device-sessions spec); the backend rejects requests without it.
            deviceIdProvider: { [deviceIdentity] () async -> String in
                await deviceIdentity.current()
            }
        )
        return (client, clientHolder)
    }
}

/// Holds a back-reference so the `APIClient`'s refresh closure can reach the
/// `AuthService` once it's constructed (breaks the init cycle).
@MainActor
final class APIClientHolder {
    weak var service: AuthService?
    init() {}
}

extension Notification.Name {
    /// Posted (in-process) after a guest-to-account adoption rebinds the
    /// main store (optional-account-sync): tracker surfaces reload so no
    /// stale guest snapshot survives (same event-driven reload contract as
    /// `timerStoppedExternally`).
    static let activeDatasetChanged = Notification.Name("activeDatasetChanged")

    /// Posted (in-process) after an Island Stop link is handled by the app:
    /// tracker surfaces reload so no stale running state survives
    /// (live-activities D8; event-driven reload owned by remove-compact-timer).
    static let timerStoppedExternally = Notification.Name("timerStoppedExternally")

    /// Posted (in-process) after any committed timer mutation — linked or
    /// ordinary Start/Stop (day-planner 14.2, extended to unlinked runs for
    /// the wide layout): the running draft appeared or disappeared, so the
    /// Today projection (notably `timerActive`) may have changed. The
    /// planner view model observes this and reloads, so the Track progress
    /// control and the embedded Today pane refresh in place with no
    /// navigation. In compact mode the pushed Today reloads on appear, which
    /// is why ordinary stops historically posted nothing; the embedded
    /// wide pane never re-appears, so it needs the event too.
    static let plannerTimerMutationCommitted = Notification.Name("plannerTimerMutationCommitted")

    /// Posted (in-process) after an editor-sheet save converges a linked
    /// run's draft in the same chokepoint transaction (day-planner 15.2):
    /// the running draft's live categories/notes changed behind the Track
    /// view model, so Track observes this and reloads, converging its
    /// in-memory snapshot (tags, notes editor baseline) with no
    /// navigation. Unlinked saves post nothing.
    static let plannerDraftConverged = Notification.Name("plannerDraftConverged")

    /// Posted (in-process) after a Track-side retag or notes save converges
    /// its linked planner task in the same chokepoint transaction
    /// (day-planner 16.4): the task's ordered set or notes changed behind
    /// the planner view model, so the planner observes this and reloads,
    /// refreshing its snapshot in place with no navigation. Unlinked runs
    /// converge no task and post nothing.
    static let plannerTaskConverged = Notification.Name("plannerTaskConverged")
}
