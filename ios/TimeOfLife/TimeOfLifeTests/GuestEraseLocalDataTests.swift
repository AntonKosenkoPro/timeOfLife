// swiftlint:disable file_length
import Testing
import Foundation
@testable import TimeOfLife

/// Guest Delete local data (optional-account-sync correction #1): the guest
/// Profile danger row permanently erases the active guest dataset file and
/// binds nothing afterwards (Welcome returns). Cancel leaves everything
/// untouched; the account erase is unaffected (and vice versa); a dataset
/// mid-adoption is never erasable.
@MainActor
@Suite("Guest erase local data", .serialized)
struct GuestEraseLocalDataTests {

    // MARK: - Harness

    private struct Harness {
        let container: AppContainer
        let guestDatasets: GuestDatasetStore
        let adoption: GuestAdoptionCoordinator
        let sessionStore: SessionStore
        let base: URL
        let guestID: String
    }

    private func makeHarness(
        guestID: String = "gtest-" + UUID().uuidString.lowercased(),
        adoption: GuestAdoptionCoordinator? = nil
    ) throws -> Harness {
        let built = try makeContainer(guestID: guestID, adoption: adoption)
        let base = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return Harness(
            container: built.container, guestDatasets: built.guestDatasets,
            adoption: built.adoption, sessionStore: built.sessionStore,
            base: base, guestID: guestID
        )
    }

    private func makeContainer(
        guestID: String,
        adoption: GuestAdoptionCoordinator?
    ) throws -> (container: AppContainer, guestDatasets: GuestDatasetStore,
          adoption: GuestAdoptionCoordinator, sessionStore: SessionStore) {
        let url = try #require(URL(string: "https://example.com"))
        let repository = FakeAuthRepository()
        let keychain = InMemoryKeychainStore()
        let cache = SessionCache(defaults: try #require(UserDefaults(suiteName: UUID().uuidString)))
        let sessionStore = SessionStore()
        let localStore = LocalStore()
        let connectivity = MockConnectivity(connected: true)
        let authService = AuthService(
            repository: repository, keychain: keychain, cache: cache, sessionStore: sessionStore
        )
        let guestDefaults = UserDefaults(suiteName: UUID().uuidString)
        let guestDatasets = GuestDatasetStore(defaults: guestDefaults) {
            guestID
        }
        let coordinator = adoption ?? GuestAdoptionCoordinator(
            makeStaging: { LocalStore() },
            makeStagingSync: { [connectivity] staging, accountID in
                SyncController(
                    store: staging,
                    remote: OfflineCatalog(),
                    connectivity: connectivity
                ) { accountID }
            }
        )
        let container = AppContainer(
            baseURL: url,
            apiClient: APIClient(baseURL: url, session: .shared),
            keychain: keychain,
            sessionCache: cache,
            repository: repository,
            sessionStore: sessionStore,
            navigation: AppNavigationStack(),
            connectivity: connectivity,
            authService: authService,
            appleService: AppleSignInService(),
            timerService: TimerService(store: localStore),
            localStore: localStore,
            undoBuffer: UndoBufferStore(store: localStore),
            syncController: SyncController(
                store: localStore,
                remote: MockCatalogRepository(),
                connectivity: connectivity
            ) { nil },
            guestDatasets: guestDatasets,
            adoption: coordinator
        )
        return (container, guestDatasets, coordinator, sessionStore)
    }

    private func bindGuest(_ h: Harness) async throws {
        _ = h.container.chooseGuest()
        try await h.container.localStore.openGuest(datasetID: h.guestID, in: h.base)
        h.container.activeDataset = .guest(h.guestID)
    }

    private func makeEntry(id: String = UUID().uuidString, text: String = "Gym") -> TimeEntry {
        TimeEntry(
            id: id,
            activityText: text,
            startedAt: Date(timeIntervalSinceReferenceDate: 2_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 2_600),
            durationSeconds: 600,
            categoryIDs: [],
            notes: "",
            createdAt: Date(timeIntervalSinceReferenceDate: 2_600),
            updatedAt: Date(timeIntervalSinceReferenceDate: 2_600)
        )
    }

    private func makeCategory(name: String) -> Category {
        Category(
            id: UUID().uuidString, name: name, icon: "tag",
            createdAt: Date(timeIntervalSinceReferenceDate: 1_000),
            updatedAt: Date(timeIntervalSinceReferenceDate: 1_000)
        )
    }

    private func guestDBPath(_ h: Harness) -> String {
        LocalStore.guestDatabaseURL(datasetID: h.guestID, in: h.base).path
    }

    // MARK: - Erase removes the guest file and binds nothing

    @Test("guest erase removes the guest file and returns to Welcome")
    func guestEraseRemovesFileAndBindsNothing() async throws {
        let h = try makeHarness()
        try await bindGuest(h)
        let custom = makeCategory(name: "Band practice")
        _ = try await h.container.localStore.createCategory(custom)
        _ = try await h.container.localStore.createEntry(makeEntry(id: "ge-1", text: "Jam"))
        // A dormant account file exists alongside the guest dataset.
        let accountID = "ga-" + UUID().uuidString.lowercased()
        let accountStore = LocalStore()
        try await accountStore.openAccount(userID: accountID, in: h.base)
        _ = try await accountStore.seedStarterCategoriesIfNeeded(names: String.starterCategoryNames)
        await accountStore.closeAccount()
        let accountPath = LocalStore.databaseURL(userID: accountID, in: h.base).path
        #expect(FileManager.default.fileExists(atPath: guestDBPath(h)))
        #expect(FileManager.default.fileExists(atPath: accountPath))

        try await h.container.eraseGuestLocalData()

        #expect(!FileManager.default.fileExists(atPath: guestDBPath(h)))
        #expect(
            h.container.activeDataset == nil,
            "erase binds nothing: the gate returns to Welcome"
        )
        #expect(
            h.guestDatasets.currentGuestDatasetID == nil,
            "the guest choice is retired so relaunch shows Welcome, not the erased dataset"
        )
        await #expect(throws: LocalStore.LocalStoreError.notBound) {
            try await h.container.localStore.categories()
        }
        #expect(
            FileManager.default.fileExists(atPath: accountPath),
            "guest erase never touches dormant account files"
        )
        // The account file still reopens with its data intact.
        _ = try await accountStore.openAccount(userID: accountID, in: h.base)
        #expect(try await accountStore.categories().count == 8)
        await accountStore.closeAccount()
    }

    // MARK: - Cancel / no-erase preserves data

    @Test("sign-out without erase preserves the guest file and dataset")
    func noErasePreservesGuestData() async throws {
        let h = try makeHarness()
        try await bindGuest(h)
        _ = try await h.container.localStore.createEntry(makeEntry(id: "ge-keep", text: "Kept"))
        #expect(FileManager.default.fileExists(atPath: guestDBPath(h)))

        // Leaving the dataset without confirming deletion (here: an explicit
        // sign-out, which must never delete) keeps the file and the choice.
        await h.container.signOut()

        #expect(FileManager.default.fileExists(atPath: guestDBPath(h)))
        #expect(h.container.activeDataset == .guest(h.guestID))
        #expect(h.guestDatasets.currentGuestDatasetID == h.guestID)
        #expect(try await h.container.localStore.entry(id: "ge-keep")?.activityText == "Kept")
    }

    // MARK: - Account erase unaffected

    @Test("account erase removes only the account file, guest untouched")
    func accountEraseLeavesGuestAlone() async throws {
        let h = try makeHarness()
        let accountID = "ae-" + UUID().uuidString.lowercased()
        try await h.container.localStore.openAccount(userID: accountID, in: h.base)
        _ = try await h.container.localStore.createEntry(makeEntry(id: "ae-1", text: "Account entry"))
        await h.container.localStore.closeAccount()
        // A guest dataset file exists alongside; the store is account-bound again.
        let guestStore = LocalStore()
        try await guestStore.openGuest(datasetID: h.guestID, in: h.base)
        _ = try await guestStore.createEntry(makeEntry(id: "ge-1", text: "Guest entry"))
        await guestStore.closeAccount()
        try await h.container.localStore.openAccount(userID: accountID, in: h.base)
        h.sessionStore.setSignedIn(CachedSession(id: accountID, email: "user@example.com", emailVerified: true))
        let accountPath = LocalStore.databaseURL(userID: accountID, in: h.base).path
        #expect(FileManager.default.fileExists(atPath: accountPath))
        #expect(FileManager.default.fileExists(atPath: guestDBPath(h)))

        await AccountViewModel(container: h.container).eraseLocalData()

        #expect(!FileManager.default.fileExists(atPath: accountPath))
        #expect(
            FileManager.default.fileExists(atPath: guestDBPath(h)),
            "account erase never touches a guest file"
        )
        _ = try await guestStore.openGuest(datasetID: h.guestID, in: h.base)
        #expect(try await guestStore.entry(id: "ge-1")?.activityText == "Guest entry")
        await guestStore.closeAccount()
        if case .signedOut = h.sessionStore.state {
        } else {
            Issue.record("expected signed out after account erase")
        }
    }

    // MARK: - Mid-adoption fence

    @Test("erase is refused while the dataset is retired for handoff")
    func eraseRefusedWhileRetired() async throws {
        let h = try makeHarness()
        try await bindGuest(h)
        _ = try await h.container.localStore.createEntry(makeEntry(id: "ge-handoff", text: "Jam"))

        // The claim retires the guest for writes: the handoff owns the file.
        let snapshot = try await h.container.localStore.claimGuestForHandoff(transferID: "t-erase-fence")
        #expect(snapshot.entries.count == 1)

        await #expect(throws: LocalStore.LocalStoreError.datasetRetired) {
            try await h.container.eraseGuestLocalData()
        }
        await #expect(throws: LocalStore.LocalStoreError.datasetRetired) {
            try await h.container.localStore.eraseAll()
        }
        #expect(
            FileManager.default.fileExists(atPath: guestDBPath(h)),
            "a refused erase deletes nothing"
        )

        // Deferred, not lost: releasing the claim makes the same erase succeed.
        try await h.container.localStore.cancelGuestHandoffClaim()
        try await h.container.eraseGuestLocalData()
        #expect(!FileManager.default.fileExists(atPath: guestDBPath(h)))
        #expect(h.container.activeDataset == nil)
    }

    @Test("erase is refused while enrollment is preparing")
    func eraseRefusedWhilePreparing() async throws {
        let mock = MockCatalogRepository()
        let hold = PreparingHold()
        mock.fetchEntryPageHandler = { _, _ in
            // Park the staging pull inside preparation: the test releases
            // this after asserting, so no wall-clock sleep or spin is
            // needed to hold the preparing phase open.
            await hold.signalEntered()
            await hold.waitForRelease()
            throw URLError(.notConnectedToInternet)
        }
        let adoption = GuestAdoptionCoordinator(
            makeStaging: { LocalStore() },
            makeStagingSync: { staging, accountID in
                SyncController(
                    store: staging,
                    remote: mock,
                    connectivity: MockConnectivity(connected: true)
                ) { accountID }
            }
        )
        adoption.onCommit = { _, _ in }
        let h = try makeHarness(adoption: adoption)
        try await bindGuest(h)
        _ = try await h.container.localStore.createEntry(makeEntry(id: "ge-prep", text: "Jam"))
        let stagingBase = h.base.appendingPathComponent("staging")

        let enrollTask = Task {
            try await h.adoption.enroll(
                accountID: "prep-u1",
                guest: h.container.localStore,
                guestDatasetID: h.guestID,
                stagingBaseURL: stagingBase
            )
        }
        // Deterministic: the signal fires strictly after phase=.preparing,
        // so the enrollment is guaranteed to be holding preparation here.
        await hold.waitForEntered()
        #expect(h.adoption.isBusy, "enrollment holds preparing while staging hangs")

        await #expect(throws: AdoptionError.alreadyInProgress) {
            try await h.container.eraseGuestLocalData()
        }
        await #expect(throws: AdoptionError.alreadyInProgress) {
            try await h.container.eraseLocalData()
        }
        #expect(
            FileManager.default.fileExists(atPath: guestDBPath(h)),
            "a refused erase deletes nothing"
        )

        // Fail the staging pull: enrollment records preflightFailed with
        // the guest untouched and usable.
        await hold.release()
        _ = await enrollTask.result
        // The guest survives the failed preparation untouched and usable.
        #expect(FileManager.default.fileExists(atPath: guestDBPath(h)))
        #expect(try await h.container.localStore.entry(id: "ge-prep")?.activityText == "Jam")
    }

    // MARK: - Erase retry after a failed removal

    @Test("erase retries after an unbound store by reopening the guest file")
    func guestEraseRetriesAfterUnbind() async throws {
        // A failed `eraseGuestDataset` unbinds the store (the URL is retained
        // for retry). The next tap must reopen and erase — not refuse with
        // noGuestDataset while the shell stays mounted on an unbound store.
        // Uses the default file base (not the harness `h.base`): the retry
        // reopen resolves the same file `eraseGuestLocalData` targets, so
        // the test exercises the real retry path. Unique id + discard keep
        // the shared fallback container clean for parallel suites.
        let h = try makeHarness()
        let datasetID = "gretry-" + UUID().uuidString.lowercased()
        try await h.container.localStore.openGuest(datasetID: datasetID)
        h.container.activeDataset = .guest(datasetID)
        let dbPath = LocalStore.guestDatabaseURL(datasetID: datasetID).path
        _ = try await h.container.localStore.createEntry(makeEntry(id: "ge-retry", text: "Retry"))
        await h.container.localStore.closeAccount()
        #expect(FileManager.default.fileExists(atPath: dbPath))

        try await h.container.eraseGuestLocalData()

        #expect(!FileManager.default.fileExists(atPath: dbPath))
        #expect(h.container.activeDataset == nil)
        #expect(h.guestDatasets.currentGuestDatasetID == nil)
    }

    // MARK: - Signed-out crash recovery

    @Test("prepareGuestStore releases a stale claim when signed out")
    func prepareGuestStoreReleasesStaleClaimSignedOut() async throws {
        // Crash between the claim and the commit with no session: `bind()`
        // keeps the retire fence up. With no session no adoption can finish
        // the handoff, so preparing releases the claim and the guest
        // continues with exactly the claimed snapshot.
        let h = try makeHarness()
        let datasetID = "grecover-" + UUID().uuidString.lowercased()
        #expect(await h.container.prepareGuestStore(datasetID: datasetID))
        _ = try await h.container.localStore.createEntry(makeEntry(id: "ge-rec", text: "Kept"))
        _ = try await h.container.localStore.claimGuestForHandoff(transferID: "t-recover")
        await h.container.localStore.closeAccount()

        #expect(await h.container.prepareGuestStore(datasetID: datasetID))

        #expect(try await h.container.localStore.guestHandoffClaim() == nil)
        #expect(try await h.container.localStore.entry(id: "ge-rec")?.activityText == "Kept")
        await h.container.discardFailedGuestDataset(datasetID)
    }

    // MARK: - Deferred adoption cleanup

    @Test("failed adoption cleanup stashes the id and a later sweep removes it")
    func deferredGuestCleanupSweeps() async throws {
        let h = try makeHarness()
        let orphanID = "gorphan-" + UUID().uuidString.lowercased()
        let orphan = LocalStore()
        try await orphan.openGuest(datasetID: orphanID, in: h.base)
        _ = try await orphan.createEntry(makeEntry(id: "ge-orphan", text: "Orphan"))
        await orphan.closeAccount()
        let orphanPath = LocalStore.guestDatabaseURL(datasetID: orphanID, in: h.base).path
        #expect(FileManager.default.fileExists(atPath: orphanPath))

        h.guestDatasets.stashPendingCleanup(orphanID)
        #expect(h.guestDatasets.pendingCleanupIDs == [orphanID])

        h.container.sweepPendingGuestCleanups(in: h.base)

        #expect(!FileManager.default.fileExists(atPath: orphanPath))
        #expect(h.guestDatasets.pendingCleanupIDs.isEmpty)
    }

    // MARK: - View contract

    @Test("guest erase row keeps its danger identity and stays wired")
    func guestEraseRowIdentity() throws {
        #expect(ProfileView.guestDeleteLocalDataAccessibilityId == "ProfileGuestDeleteLocalDataButton")
        // Wiring (source-level: no view-introspection harness exists, so the
        // row itself cannot be asserted from the rendered tree): the constant
        // must be installed on the guest danger-section builder — a removed
        // or miswired row fails here instead of passing against a dead
        // constant. Residual gap (documented, not hidden): nothing here can
        // prove the section is reachable in the rendered hierarchy.
        let source = try viewSource(named: "ProfileView.swift", in: "AppShell/Views")
        #expect(
            source.contains(".accessibilityIdentifier(Self.guestDeleteLocalDataAccessibilityId)"),
            "the danger row must install the identifier constant (not a copy of its value)"
        )
        #expect(
            source.contains("guestDangerSection"),
            "the danger section builder must still exist"
        )
    }

    // MARK: - Deterministic staging hold

    /// Reads a view source file relative to this test file (same lookup
    /// shape as WelcomeAuthActionsTests).
    private func viewSource(
        named file: String,
        in subdir: String,
        testFile: String = #filePath
    ) throws -> String {
        var dir = URL(fileURLWithPath: testFile).deletingLastPathComponent()
        for _ in 0..<8 {
            let candidate = dir
                .deletingLastPathComponent()
                .appendingPathComponent("TimeOfLife/Features/\(subdir)/\(file)")
            if FileManager.default.fileExists(atPath: candidate.path) {
                return try String(contentsOf: candidate, encoding: .utf8)
            }
            dir = dir.deletingLastPathComponent()
        }
        throw CocoaError(.fileNoSuchFile)
    }

    /// Deterministic gate for the staging pull: the mock relay signals
    /// when preparation reaches the network and parks until the test
    /// releases it — no wall-clock sleeps or yield-spins.
    private actor PreparingHold {
        private var entered = false
        private var enteredWaiters: [CheckedContinuation<Void, Never>] = []
        private var released = false
        private var releaseWaiters: [CheckedContinuation<Void, Never>] = []

        func signalEntered() {
            entered = true
            let waiters = enteredWaiters
            enteredWaiters = []
            for waiter in waiters { waiter.resume() }
        }

        func waitForEntered() async {
            guard !entered else { return }
            await withCheckedContinuation { enteredWaiters.append($0) }
        }

        func waitForRelease() async {
            guard !released else { return }
            await withCheckedContinuation { releaseWaiters.append($0) }
        }

        func release() {
            released = true
            let waiters = releaseWaiters
            releaseWaiters = []
            for waiter in waiters { waiter.resume() }
        }
    }
}
