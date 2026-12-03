import Testing
import Foundation
@testable import TimeOfLife

/// Explicit sign-out returns to Welcome (optional-account-sync bugfix):
/// signing out of an account clears the active dataset with NO guest bound —
/// no auto-created fresh guest, no Track shell. A fresh guest dataset is
/// created only when the user taps Welcome's "Continue without an account".
/// Account files stay dormant and intact; re-login resumes the same file.
@MainActor
@Suite("SignOutToWelcome")
struct SignOutToWelcomeTests {

    @Test("explicit sign-out clears the account dataset and binds no guest")
    func signOutClearsAccountDatasetWithNoGuest() async throws {
        let container = try makeContainer()
        container.activeDataset = .account("u1")

        await container.signOut()

        #expect(container.activeDataset == nil, "sign-out returns to Welcome: no dataset bound")
        #expect(
            container.guestDatasets.currentGuestDatasetID == nil,
            "sign-out must NOT auto-bind a fresh guest dataset"
        )
    }

    @Test("Continue without an account binds a fresh guest dataset")
    func chooseGuestBindsFreshGuest() throws {
        let container = try makeContainer()

        let id = container.chooseGuest()

        #expect(container.activeDataset == .guest(id))
        #expect(container.guestDatasets.currentGuestDatasetID == id)
    }

    @Test("sign-out keeps an already-active guest dataset")
    func signOutKeepsActiveGuest() async throws {
        let container = try makeContainer()
        let guestID = container.chooseGuest()

        await container.signOut()

        #expect(container.activeDataset == .guest(guestID))
        #expect(container.guestDatasets.currentGuestDatasetID == guestID)
    }

    @Test("sign-out preserves the dormant account file for re-login")
    func signOutPreservesAccountFile() async throws {
        let container = try makeContainer()
        let userID = "sow-" + UUID().uuidString.lowercased()
        _ = await container.prepareAccountStore(userID: userID)
        let fileURL = LocalStore.databaseURL(userID: userID)
        #expect(FileManager.default.fileExists(atPath: fileURL.path))

        container.activeDataset = .account(userID)
        await container.signOut()

        #expect(container.activeDataset == nil)
        #expect(
            FileManager.default.fileExists(atPath: fileURL.path),
            "logout keeps all account files dormant and intact"
        )
        let resumed = await container.prepareAccountStore(userID: userID)
        #expect(resumed, "re-login reopens the same dormant file")
        #expect(await container.localStore.boundUserID == userID)
        #expect(try await container.localStore.categories().count == 8)
        // Close before deleting the file: removing an open database logs a
        // sqlite vnode warning, so unbind first. There is deliberately no
        // `defer` cleanup here — it would run while the store is still
        // bound on an early throw and delete the file from under the open
        // connection (a leaked tmp file on failure is strictly safer).
        await container.closeLocalStore()
        removeAccountFile(userID: userID)
    }

    // MARK: - Helpers (mirroring SignInLifecycleTests)

    private func makeContainer() throws -> AppContainer {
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
        return AppContainer(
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
            ) { nil }
        )
    }

    private func removeAccountFile(userID: String) {
        try? LocalStore.removeDatabaseFiles(at: LocalStore.databaseURL(userID: userID))
    }
}
