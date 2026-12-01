#if DEBUG
// swiftlint:disable file_length
import Foundation
import os
import SwiftUI

/// DEBUG-only composition root for the UI-feedback loop.
///
/// The app is launched with `UITEST_SCREEN=<screen>` (see `TimeOfLifeApp`),
/// which routes here instead of `.production()`. This factory wires a stub
/// backend and seeds `SessionStore` + `AppNavigationStack` so the agent can
/// inspect any screen deterministically — no real network, no email, no OTP.
///
/// Never ships: the whole file is `#if DEBUG`. Release builds call
/// `.production()` only.
extension AppContainer {
    /// Seed diagnostics (Console): DEBUG-only fixture, never ships with the
    /// Release graph. Same `os.Logger` pattern as `SyncController`.
    /// `nonisolated` so the synchronous planner seeds (detached tasks)
    /// can log without hopping back to the main actor.
    nonisolated private static let seedLogger = Logger(subsystem: "com.antonkosenko.timeoflifeapp", category: "uitest")

    /// Builds the deterministic UI-testing graph and seeds it to `screen`.
    static func uiTesting(screen: String) -> AppContainer {
        let keychain = InMemoryKeychainStore()
        let sessionCache = SessionCache()
        let sessionStore = SessionStore()
        let navigation = AppNavigationStack()
        let connectivity = MockConnectivity(connected: true)
        // The UI-testing graph pins a per-user test file (account-bound-store
        // spec shape): `lifio_<userId>.db` under a throwaway temp directory,
        // opened already bound so every screen reads one account's data. A
        // file failure must never crash the loop: fall back to an unbound
        // store (screens render empty) instead of `try!`.
        let localStore = (try? LocalStore(
            url: temporaryStoreURL(userID: "ui-test"),
            userID: "ui-test"
        )) ?? LocalStore()
        let timerService = TimerService(store: localStore)
        let repository = UITestingAuthRepository()
        let authService = AuthService(
            repository: repository,
            keychain: keychain,
            cache: sessionCache,
            sessionStore: sessionStore
        )
        // An `APIClient` is required by the container but is never called in
        // this graph (the stub repository answers everything), so wire it
        // with no token/refresh/device-id hooks against the configured base
        // URL — the UI-testing stub never hits the real auth API.
        let apiClient = APIClient(baseURL: AppConfig.baseURL, session: .shared)
        let appleService = AppleSignInService()
        let undoBuffer = UndoBufferStore(store: localStore)
        let syncController = makeStubSyncController(
            store: localStore, connectivity: connectivity, sessionStore: sessionStore
        )

        let container = AppContainer(
            baseURL: AppConfig.baseURL,
            apiClient: apiClient,
            keychain: keychain,
            sessionCache: sessionCache,
            repository: repository,
            sessionStore: sessionStore,
            navigation: navigation,
            connectivity: connectivity,
            authService: authService,
            appleService: appleService,
            timerService: timerService,
            localStore: localStore,
            undoBuffer: undoBuffer,
            syncController: syncController,
            clientHolder: nil
        )

        seedAll(
            screen: screen, keychain: keychain, sessionStore: sessionStore,
            navigation: navigation, localStore: localStore
        )
        return container
    }

    /// Enqueues every deterministic seed for the requested screen.
    private static func seedAll(
        screen: String,
        keychain: InMemoryKeychainStore,
        sessionStore: SessionStore,
        navigation: AppNavigationStack,
        localStore: LocalStore
    ) {
        seed(screen: screen, sessionStore: sessionStore, navigation: navigation)
        seedHistoryIfNeeded(screen: screen, localStore: localStore)
        seedHistorySearchIfNeeded(screen: screen, localStore: localStore)
        seedTrackCategoriesIfNeeded(screen: screen, localStore: localStore)
        seedPlannerHeadersIfNeeded(screen: screen, localStore: localStore)
        seedPlannerWarmIfNeeded(screen: screen, localStore: localStore)
        seedPlannerNotesIfNeeded(screen: screen, localStore: localStore)
        seedPlannerLongIfNeeded(screen: screen, localStore: localStore)
        seedZhFitIfNeeded(screen: screen, localStore: localStore)
        seedDeletionEvidence(keychain: keychain)
    }

    private static func temporaryStoreURL(userID: String) -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: userID))
    }

    /// The signed-in shell with an empty navigation path (the stub Track
    /// root shared by the planner probes; seeding is per-screen).
    private static func signInShell(sessionStore: SessionStore, navigation: AppNavigationStack) {
        sessionStore.setSignedIn(CachedSession(
            id: "ui-test", email: "user@example.com", emailVerified: true
        ))
        navigation.path = []
    }

    /// Places the app on a specific screen for inspection.
    private static func seed(
        screen: String,
        sessionStore: SessionStore,
        navigation: AppNavigationStack
    ) {
        // The stub graph never resolves the restore before the first frame:
        // clear the flag so `RootView` starts on gated content, not the
        // splash. NOTE: `RootView.task` still runs `restoreSession()`, which
        // re-latches `isRestoring = true` for one actor hop before its defer
        // clears it — a transient splash frame can still appear over stub
        // screens; gate the restore in the stub path if that matters.
        sessionStore.setRestoring(false)
        switch screen {
        case "emailEntry":
            // Auth flow pushed to the email entry screen.
            sessionStore.setSignedOut()
            navigation.path = [.emailEntry]
        case "otpEntry":
            // Auth flow pushed to the OTP screen.
            sessionStore.setSignedOut()
            navigation.path = [.otpEntry(email: "user@example.com")]
        case "signedIn":
            // `RootView` renders the app shell (Track) when the session is signed in.
            sessionStore.setSignedIn(CachedSession(
                id: "ui-test", email: "user@example.com", emailVerified: true
            ))
            navigation.path = []
        case "plannerHeaders":
            // Day-planner header/stillness probe (add-day-planner §6): the
            // signed-in shell plus one committed entry, so Today shows a
            // chip for the "Header" prefix in the chips line. Seeded entry
            // text is fixture copy, never user data.
            sessionStore.setSignedIn(CachedSession(
                id: "ui-test", email: "user@example.com", emailVerified: true
            ))
            navigation.path = []
        case "plannerWarm", "plannerNotes", "plannerLong":
            // Day-planner probes on the signed-in shell; seeding is
            // per-screen (`seedPlannerWarmIfNeeded` plants §12's three
            // tasks for "plannerWarm"; `seedPlannerNotesIfNeeded` plants
            // §15's tagged + annotated pair for "plannerNotes";
            // `seedPlannerLongIfNeeded` plants §24's fifteen open tasks
            // for "plannerLong"). Seeded text is fixture copy, never user
            // data.
            signInShell(sessionStore: sessionStore, navigation: navigation)
        case "trackCategories":
            // Deterministic running-track fixture: the shell opens on Track
            // with a running draft (see `seedTrackCategoriesIfNeeded`).
            sessionStore.setSignedIn(CachedSession(
                id: "ui-test", email: "user@example.com", emailVerified: true
            ))
            navigation.path = []
        case "history":
            // History with committed entries across twelve day groups
            // (repro/spike/scroll harness, 264 entries): the shell opens on
            // Track and the loop taps the History tab. Entries carry no
            // categories (fallback icon rows) — the headers, totals, and
            // scroll behavior are what is inspected.
            sessionStore.setSignedIn(CachedSession(
                id: "ui-test", email: "user@example.com", emailVerified: true
            ))
            navigation.path = []
        case "historySearch":
            // History search polish harness (add-history-search section 11):
            // three committed entries across two days with categories and
            // notes, so the result summary and notes-excerpt treatment can
            // be inspected deterministically. `gym in:name,notes` matches
            // all three (30m + 45m + in-progress zero) with excerpts on the
            // first two; `sport in:categories` matches the first two with
            // caption highlights and no excerpts.
            sessionStore.setSignedIn(CachedSession(
                id: "ui-test", email: "user@example.com", emailVerified: true
            ))
            navigation.path = []
        case "zhFit":
            // zh-Hans UI-fit harness (localization change): the shell opens
            // on Track with 21 days of Shanghai-persona entries already
            // committed (see `seedZhFit`). A human drives the timer from
            // idle to check running states themselves.
            sessionStore.setSignedIn(CachedSession(
                id: "ui-test", email: "user@example.com", emailVerified: true
            ))
            navigation.path = []
        default:
            // "welcome" (and any unknown value) → auth-flow root.
            sessionStore.setSignedOut()
            navigation.path = []
        }
    }

    /// Sync controller for the stub graph: same same-account guard shape as
    /// production, reading the stub session. Sync traffic never runs here
    /// (no test screen triggers it), but the wiring must exist for the
    /// container to build.
    private static func makeStubSyncController(
        store: LocalStore,
        connectivity: MockConnectivity,
        sessionStore: SessionStore
    ) -> SyncController {
        let apiClient = APIClient(baseURL: AppConfig.baseURL, session: .shared)
        let catalog = RemoteCatalogRepository(client: apiClient)
        return SyncController(
            store: store,
            remote: catalog,
            connectivity: connectivity
        ) { [weak sessionStore] in
            guard case let .signedIn(session) = sessionStore?.state else { return nil }
            return session.id
        }
    }
    /// Seeds a status-capability-like test value into this graph's SEPARATE
    /// (in-memory, DEBUG-only) Keychain — never the production Keychain. It
    /// enables the Account deletion flow in the harness without real
    /// network/OTP: no production bypass, no shared state. Best-effort: the
    /// stub `me()` below returns the same test value, so restore
    /// re-establishes it even if this seed races.
    private static func seedDeletionEvidence(keychain: InMemoryKeychainStore) {
        let deletionSeed = AccountDeletionStorage(keychain: keychain)
        Task {
            _ = await deletionSeed.saveStatusCredential(
                "status-test-ui-test",
                expiresAt: "2099-01-01T00:00:00Z",
                accountID: "ui-test"
            )
        }
    }
    /// Kicks off History entry seeding for the `"history"` screen.
    /// The seeding task is enqueued at init, ahead of any appear-driven
    /// read (best-effort ordering, not a runtime guarantee: a read that
    /// interleaves mid-seed would see a partial list; History's
    /// appear/disappear reloads cover that).
    private static func seedHistoryIfNeeded(screen: String, localStore: LocalStore) {
        guard screen == "history" else { return }
        Task { await seedHistoryEntries(into: localStore) }
    }

    /// Kicks off the three-entry History search fixture for the
    /// `"historySearch"` screen (section 11 verification only): two
    /// same-day entries plus yesterday's in-progress one, with categories
    /// and notes. Idempotent on `id`, same degrade-to-empty policy as the
    /// History harness above.
    private static func seedHistorySearchIfNeeded(screen: String, localStore: LocalStore) {
        guard screen == "historySearch" else { return }
        Task { await seedHistorySearchEntries(into: localStore) }
    }

    /// Runs a planner seed body to completion before returning: the
    /// §12/§15/§24 probes assert seeded counts from the first paint, so the
    /// rows must commit before `RootView`'s launch preload reads them — a
    /// fire-and-forget seed races that read and flakes nondeterministically
    /// when it loses (the mounted view adopts the pre-seed snapshot and
    /// nothing reloads it). A detached task (never main-actor-inherited —
    /// this type is `@MainActor`) plus a bounded wait: a wedged store
    /// degrades to empty after the timeout and the probe fails loudly on
    /// the wrong counts instead of hanging launch.
    private static func runPlannerSeedSync(
        store: LocalStore,
        _ body: @Sendable @escaping (LocalStore) async -> Void
    ) {
        let done = DispatchSemaphore(value: 0)
        Task.detached {
            await body(store)
            done.signal()
        }
        if done.wait(timeout: .now() + 10) == .timedOut {
            seedLogger.error("UITest seed: planner seed timed out; continuing unseeded")
        }
    }

    /// Two open tasks plus one completed today for the `"plannerWarm"`
    /// screen (day-planner §12 probe): the Today projection carries actual
    /// counts ("1 of 3") from the first paint. Same degrade-to-empty
    /// policy as the History seeds: a failed seed leaves Today empty, and
    /// the probe fails loudly on the wrong counts instead of guessing.
    private static func seedPlannerWarmIfNeeded(screen: String, localStore: LocalStore) {
        guard screen == "plannerWarm" else { return }
        runPlannerSeedSync(store: localStore) { store in
            do {
                for (id, name, key) in [
                    ("uitest-warm-alpha", "Warm Alpha", "500000"),
                    ("uitest-warm-beta", "Warm Beta", "500001"),
                    ("uitest-warm-gamma", "Warm Gamma", "500002"),
                ] as [(String, String, String)] {
                    let result = try await store.createPlannerTask(
                        id: id, name: name, positionKey: key,
                        operationID: UUID().uuidString
                    )
                    guard case .saved = result else {
                        seedLogger.error("UITest seed: plannerWarm task failed: \(name, privacy: .public)")
                        return
                    }
                }
                let completed = try await store.completePlannerTask(
                    id: "uitest-warm-gamma", completedOn: PlannerCivilDate.today(),
                    operationID: UUID().uuidString
                )
                guard case .saved = completed else {
                    seedLogger.error("UITest seed: plannerWarm completion failed")
                    return
                }
            } catch {
                seedLogger.error("UITest seed: plannerWarm threw: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    /// Fifteen open tasks for the `"plannerLong"` screen (day-planner §24
    /// drag-dismiss probe): a scrollable Today list, so a real drag scrolls
    /// and the scroll-view dismiss fires. Same degrade-to-empty policy as
    /// the History seeds: a failed seed leaves Today short, and the probe
    /// fails loudly on the wrong counts instead of guessing.
    private static func seedPlannerLongIfNeeded(screen: String, localStore: LocalStore) {
        guard screen == "plannerLong" else { return }
        // Synchronous (runPlannerSeedSync rationale): the §24 probe
        // counts rows from the first paint.
        runPlannerSeedSync(store: localStore) { store in
            do {
                for i in 1...15 {
                    let name = String(format: "Long %02d", i)
                    let result = try await store.createPlannerTask(
                        id: "uitest-long-\(i)", name: name,
                        positionKey: String(format: "61%04d", i),
                        operationID: UUID().uuidString
                    )
                    guard case .saved = result else {
                        seedLogger.error("UITest seed: plannerLong task failed: \(name, privacy: .public)")
                        return
                    }
                }
            } catch {
                seedLogger.error("UITest seed: plannerLong threw: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    /// One tagged + annotated task and one bare task for the
    /// `"plannerNotes"` screen (day-planner §15 probe): "Note Alpha"
    /// carries the "Desk Work" set and a seeded note, "Note Beta" is bare
    /// (the probe Starts it for the linked run). The category id is fixed
    /// so the probe can address its Track chip by identifier. Same
    /// degrade-to-probe-failure policy as the other seeds.
    private static func seedPlannerNotesIfNeeded(screen: String, localStore: LocalStore) {
        guard screen == "plannerNotes" else { return }
        // Synchronous (runPlannerSeedSync rationale): the §15 probe
        // addresses the seeded chip by identifier from the first paint.
        runPlannerSeedSync(store: localStore) { store in
            do {
                // The category id is fixed so the probe can address its
                // Track chip by identifier: resolve (or create) the
                // deterministic id instead of adopting whatever pre-existing
                // "Desk Work" row a reused store carries.
                let workID = "uitest-note-work"
                if try await store.category(id: workID) == nil {
                    do {
                        try await store.createCategory(Category(
                            id: workID, name: "Desk Work", icon: "briefcase"
                        ))
                    } catch {
                        seedLogger.error("UITest seed: plannerNotes category failed: \(error.localizedDescription, privacy: .public)")
                        return
                    }
                }
                for (id, name, key) in [
                    ("uitest-note-alpha", "Note Alpha", "500000"),
                    ("uitest-note-beta", "Note Beta", "500001"),
                ] as [(String, String, String)] {
                    let result = try await store.createPlannerTask(
                        id: id, name: name, positionKey: key,
                        operationID: UUID().uuidString
                    )
                    guard case .saved = result else {
                        seedLogger.error("UITest seed: plannerNotes task failed: \(name, privacy: .public)")
                        return
                    }
                }
                guard case .saved = try await store.retagPlannerTask(
                    id: "uitest-note-alpha", categoryIDs: [workID],
                    operationID: UUID().uuidString
                ) else {
                    seedLogger.error("UITest seed: plannerNotes retag failed")
                    return
                }
                guard case .saved = try await store.setPlannerTaskNotes(
                    id: "uitest-note-alpha", notes: "seeded note",
                    operationID: UUID().uuidString
                ) else {
                    seedLogger.error("UITest seed: plannerNotes notes failed")
                    return
                }
            } catch {
                seedLogger.error("UITest seed: plannerNotes threw: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    /// One committed entry for the `"plannerHeaders"` screen, so a "Header"
    /// draft shows a chip in the chips line between the composer and the
    /// keyboard. Same degrade-to-empty policy as the History seeds: a
    /// failed seed leaves Today without chips, and the probe fails loudly
    /// on the missing chip instead of guessing.
    private static func seedPlannerHeadersIfNeeded(screen: String, localStore: LocalStore) {
        guard screen == "plannerHeaders" else { return }
        Task {
            let calendar = Calendar(identifier: .gregorian)
            let todayStart = calendar.startOfDay(for: Date())
            let entry = TimeEntry(
                id: "uitest-planner-suggestion",
                activityText: "Header probe",
                startedAt: calendar.date(byAdding: .minute, value: 600, to: todayStart)!,
                endedAt: calendar.date(byAdding: .minute, value: 630, to: todayStart)!,
                durationSeconds: 1800
            )
            do {
                let result = try await localStore.createEntry(entry)
                if case .failure = result {
                    seedLogger.error("UITest seed: plannerHeaders entry failed")
                }
            } catch {
                seedLogger.error("UITest seed: plannerHeaders entry threw: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    private static func seedHistorySearchEntries(into store: LocalStore) async {
        let sportID = await resolveHistorySearchSportID(into: store)
        let calendar = Calendar(identifier: .gregorian)
        let todayStart = calendar.startOfDay(for: Date())
        let yesterdayStart = calendar.date(byAdding: .day, value: -1, to: todayStart)!
        let fixtures: [TimeEntry] = [
            TimeEntry(
                id: "uitest-hs-a",
                activityText: "Morning Gym",
                startedAt: calendar.date(byAdding: .minute, value: 605, to: todayStart)!,
                endedAt: calendar.date(byAdding: .minute, value: 635, to: todayStart)!,
                durationSeconds: 1800,
                categoryIDs: [sportID],
                notes: "remember the HR belt and gym lockers"
            ),
            TimeEntry(
                id: "uitest-hs-b",
                activityText: "Evening Stretch",
                startedAt: calendar.date(byAdding: .minute, value: 1085, to: todayStart)!,
                endedAt: calendar.date(byAdding: .minute, value: 1130, to: todayStart)!,
                durationSeconds: 2700,
                categoryIDs: [sportID],
                notes: "gym bag checklist with squats guide and plenty of extra padding words to fill the note"
            ),
            TimeEntry(
                id: "uitest-hs-c",
                activityText: "Gym Induction",
                startedAt: calendar.date(byAdding: .minute, value: 545, to: yesterdayStart)!,
                endedAt: nil,
                durationSeconds: nil
            ),
        ]
        for entry in fixtures {
            do {
                let result = try await store.createEntry(entry)
                if case .failure = result {
                    seedLogger.error("UITest seed: historySearch entry failed id=\(entry.id, privacy: .public)")
                }
            } catch {
                seedLogger.error("UITest seed: historySearch entry threw id=\(entry.id, privacy: .public): \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    /// Resolves the History search fixture's Sport category by name: the
    /// launch gate seeds the starter set (including "Sport") before the
    /// shell reveals, racing this task — whichever side wins a contested
    /// name, the lookup lands on the same name+icon row either way, so the
    /// entries below never fail on the normalized-name unique index
    /// (same shape as `seedTrackCategories`' documented race).
    private static func resolveHistorySearchSportID(into store: LocalStore) async -> String {
        if let existingID = try? await store.category(named: "Sport")?.id {
            return existingID
        }
        let category = Category(
            id: "uitest-hs-sport", name: "Sport", icon: "figure.run"
        )
        do {
            try await store.createCategory(category)
        } catch {
            seedLogger.error("UITest seed: historySearch category failed: \(error.localizedDescription, privacy: .public)")
        }
        return (try? await store.category(named: "Sport")?.id) ?? category.id
    }

    /// Kicks off the deterministic running-track fixture for the
    /// `"trackCategories"` screen. Enqueued at init, ahead of Track's first
    /// snapshot read (best-effort ordering, same caveat as History: Track's
    /// appear reload converges a mid-seed interleave). Uses `LocalStore`
    /// APIs exclusively — no raw SQLite writes. The `+Add` chip is rendered
    /// by the UI itself, so it is not seeded as a category.
    private static func seedTrackCategoriesIfNeeded(screen: String, localStore: LocalStore) {
        guard screen == "trackCategories" else { return }
        Task { await seedTrackCategories(into: localStore) }
    }

    /// Kicks off the zh-Hans UI-fit dataset for the `"zhFit"` screen:
    /// 21 days × ~5 committed Shanghai-persona entries with categories and
    /// notes, deterministic relative to `now` (Today / Yesterday / absolute
    /// labels always read correctly). Covers the fit-critical rows: a
    /// multi-category entry (Insights double-count footnote), entries with
    /// notes (History glyph), one long name (row wrapping), and day totals
    /// in the 2–6h band. Idempotent on `id`; degrades to fewer entries on
    /// partial failure, never a crash.
    private static func seedZhFitIfNeeded(screen: String, localStore: LocalStore) {
        guard screen == "zhFit" else { return }
        Task { await seedZhFit(into: localStore) }
    }

    /// One zhFit day row: text, start hour/minute, duration, categories, notes.
    private typealias ZhFitRow = (
        text: String,
        hour: Int,
        minute: Int,
        duration: Int,
        categories: [String],
        notes: String
    )

    private static func seedZhFit(into store: LocalStore) async {
        let catID = await seedZhFitCategories(into: store)
        await seedZhFitEntries(into: store, catID: catID)
    }

    /// Resolves the gate-seeded starter categories (device language) by
    /// position and keys them by zh fixture token: the fixture entry texts
    /// stay zh (layout check only — real per-locale decks are a follow-up),
    /// but entries attach to the gate-seeded rows instead of spawning a
    /// parallel zh-named set with duplicate icons. Starter seeding races
    /// this task, so a missed lookup creates the gate-named starter with
    /// the canonical icon (the gate skips present names). Returns
    /// zh-token → id.
    private static func seedZhFitCategories(into store: LocalStore) async -> [String: String] {
        var catID: [String: String] = [:]
        let tokens = ["工作", "爱好", "运动", "学习", "休闲", "睡眠", "娱乐", "美食"]
        let starterNames = String.starterCategoryNames
        assert(tokens.count == starterNames.count)
        assert(starterNames.count == LocalStore.starterCategoryIcons.count)
        let starters = zip(zip(tokens, starterNames), LocalStore.starterCategoryIcons)
        for ((token, starterName), icon) in starters {
            if let found = try? await store.category(named: starterName)?.id {
                catID[token] = found
                continue
            }
            do {
                let category = Category(
                    id: "zhfit-starter-\(icon.rawValue)",
                    name: starterName,
                    icon: icon.rawValue
                )
                try await store.createCategory(category)
                catID[token] = category.id
            } catch {
                seedLogger.error("UITest seed: zhFit starter failed name=\(starterName, privacy: .public): \(error.localizedDescription, privacy: .public)")
            }
            if let found = try? await store.category(named: starterName)?.id {
                catID[token] = found
            }
        }
        let extras: [(id: String, name: String, icon: String)] = [
            ("zhfit-cat-commute", "通勤", "car.fill"),
            ("zhfit-cat-social", "社交", "person.2"),
        ]
        for fixture in extras {
            do {
                try await store.createCategory(Category(
                    id: fixture.id,
                    name: fixture.name,
                    icon: fixture.icon
                ))
                catID[fixture.name] = fixture.id
            } catch {
                seedLogger.error("UITest seed: zhFit category failed")
            }
            if let found = try? await store.category(named: fixture.name)?.id {
                catID[fixture.name] = found
            }
        }
        return catID
    }

    private static func seedZhFitEntries(into store: LocalStore, catID: [String: String]) async {
        let calendar = Calendar(identifier: .gregorian)
        let todayStart = calendar.startOfDay(for: Date())
        for dayIndex in 0..<21 {
            let dayStart = calendar.date(byAdding: .day, value: -dayIndex, to: todayStart)!
            let plan = dayIndex == 0 ? zhFitDayPlan : zhFitVariations[dayIndex % zhFitVariations.count]
            for (slot, row) in plan.enumerated() {
                let start = calendar.date(
                    byAdding: .minute,
                    value: row.hour * 60 + row.minute,
                    to: dayStart
                )!
                let end = calendar.date(byAdding: .minute, value: row.duration, to: start)!
                let entry = TimeEntry(
                    id: "zhfit-\(dayIndex)-\(slot)",
                    activityText: row.text,
                    startedAt: start,
                    endedAt: end,
                    durationSeconds: row.duration * 60,
                    categoryIDs: row.categories.compactMap { catID[$0] },
                    notes: row.notes
                )
                do {
                    let result = try await store.createEntry(entry)
                    if case .failure = result {
                        seedLogger.error("UITest seed: zhFit entry failed id=\(entry.id, privacy: .public)")
                    }
                } catch {
                    seedLogger.error("UITest seed: zhFit entry threw id=\(entry.id, privacy: .public): \(error.localizedDescription, privacy: .public)")
                }
            }
        }
    }

    /// (text, startHour, startMinute, durationMinutes, categories, notes)
    private static let zhFitDayPlan: [ZhFitRow] = [
        ("地铁通勤", 8, 10, 50, ["通勤"], ""),
        ("晨会", 9, 30, 15, ["工作"], ""),
        ("深度工作", 10, 0, 120, ["工作"], "今天状态不错，完成了核心模块"),
        ("午饭", 12, 30, 40, [], ""),
        ("午睡", 13, 20, 25, ["休闲"], ""),
        ("健身房", 18, 30, 70, ["运动"], "力量训练，加了5公斤"),
    ]

    private static let zhFitVariations: [[ZhFitRow]] = [
        [
            ("回复邮件", 9, 0, 30, ["工作"], ""),
            ("项目例会", 14, 0, 60, ["工作"], ""),
            ("买菜做饭", 18, 0, 55, [], "买了三文鱼"),
            ("睡前阅读", 22, 30, 35, ["学习"], ""),
        ],
        [
            ("加班赶项目", 19, 30, 110, ["工作"], "上线前最后的检查"),
            ("和平台团队的季度规划研讨会", 15, 0, 90, ["工作"], ""),
            ("足球之夜", 21, 0, 105, ["运动", "娱乐"], "和朋友们一起看球"),
        ],
        [
            ("傍晚散步", 18, 0, 40, ["休闲"], ""),
            ("喝咖啡休息", 15, 30, 25, ["社交"], ""),
            ("晚饭", 19, 0, 45, [], ""),
            ("阅读", 22, 0, 30, ["学习"], ""),
        ],
    ]

    /// Seeds the eleven fixture categories plus the running draft
    /// `Работа над приложением` with ordered selection Work-then-Sport.
    /// Idempotent: `createCategory(_:)` is a no-op replay on `id`, so the
    /// categories converge to the same set on relaunch. The draft upserts
    /// the singleton row, but a replay preserves the existing `startedAt`
    /// (the first seed pins it) so the running timer does not drift.
    private static func seedTrackCategories(into store: LocalStore) async {
        let fixtures: [(id: String, name: String, icon: String)] = [
            ("uitest-cat-work", "Work", "briefcase"),
            ("uitest-cat-sport", "Sport", "figure.run"),
            ("uitest-cat-education", "Education", "book"),
            ("uitest-cat-entertainment", "Entertainment", "tv"),
            ("uitest-cat-hobby", "Hobby", "paintbrush"),
            ("uitest-cat-relax", "Relax", "cup.and.saucer"),
            ("uitest-cat-sleep", "Sleep", "bed.double"),
            ("uitest-cat-home", "Домашние дела", "house"),
            ("uitest-cat-food", "Еда и готовка", "fork.knife"),
            ("uitest-cat-selfcare", "Забота о себе", "brain.head.profile"),
            ("uitest-cat-zoo", "Зоопарк", "pawprint"),
        ]
        for fixture in fixtures {
            do {
                try await store.createCategory(Category(
                    id: fixture.id,
                    name: fixture.name,
                    icon: fixture.icon
                ))
            } catch {
                seedLogger.error("UITest seed: createCategory failed id=\(fixture.id, privacy: .public): \(error.localizedDescription, privacy: .public)")
            }
        }
        let existingStartedAt: Date?
        do {
            existingStartedAt = try await store.timerDraft()?.startedAt ?? nil
        } catch {
            seedLogger.error("UITest seed: timerDraft read failed: \(error.localizedDescription, privacy: .public)")
            existingStartedAt = nil
        }
        do {
            try await store.saveTimerDraft(
                activityText: "Работа над приложением",
                categoryIDs: [workID(into: store), sportID(into: store)],
                startedAt: existingStartedAt ?? Date(),
                notes: ""
            )
        } catch {
            seedLogger.error("UITest seed: saveTimerDraft failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Resolves the fixture's selected ids by name: the launch gate seeds
    /// the 7 starter categories before the shell reveals, racing this task
    /// — whichever side wins a contested name, the lookup lands on the same
    /// name+icon row either way, so the draft selection always resolves.
    private static func workID(into store: LocalStore) async -> String {
        (try? await store.category(named: "Work")?.id) ?? "uitest-cat-work"
    }

    private static func sportID(into store: LocalStore) async -> String {
        (try? await store.category(named: "Sport")?.id) ?? "uitest-cat-sport"
    }

    /// Seeds committed entries across twelve calendar days (today back
    /// eleven days) for the History repro/spike/scroll harness: 22 entries
    /// per day, 264 total. Deterministic relative to `now` so day labels
    /// always read Today / Yesterday / absolute. A couple of long activity
    /// texts exercise row wrapping. Failures are ignored: the harness
    /// degrades to an empty History rather than crashing the loop.
    /// Re-running against an already-seeded store is a no-op in effect
    /// (`createEntry` is idempotent on `id`: a replay returns the existing
    /// record and adds no outbox row). Silently ignored here are its
    /// non-throwing `.invalid`/`.failure` results, matching the degrade-to-
    /// empty policy above.
    private static func seedHistoryEntries(into store: LocalStore) async {
        let calendar = Calendar(identifier: .gregorian)
        let now = Date()
        let todayStart = calendar.startOfDay(for: now)
        let texts = [
            "Morning run", "Deep work", "Code review", "Lunch break",
            "Design sync", "Inbox zero", "Gym session", "Reading",
            "Side project", "Evening walk",
            "Quarterly planning workshop with the platform team",
            "Dentist appointment and pharmacy pickup afterwards",
        ]
        let days = 12
        let perDay = 22
        for dayIndex in 0..<days {
            let dayStart = calendar.date(
                byAdding: .day, value: -dayIndex, to: todayStart
            )!
            for i in 0..<perDay {
                // 00:05 + hourly slots: the last start (21:05) plus the
                // longest duration (89m) still ends before midnight.
                let start = calendar.date(
                    byAdding: .minute,
                    value: 5 + i * 60,
                    to: dayStart
                )!
                let minutes = 20 + (i * 17 + dayIndex * 7) % 70
                let entry = TimeEntry(
                    id: "uitest-h-\(dayIndex)-\(i)",
                    activityText: texts[(i + dayIndex * 5) % texts.count],
                    startedAt: start,
                    endedAt: calendar.date(byAdding: .minute, value: minutes, to: start),
                    durationSeconds: minutes * 60
                )
                _ = try? await store.createEntry(entry)
            }
        }
    }
}

/// Stub `AuthRepository` for the UI-feedback loop. Returns deterministic,
/// canned sessions so the agent can drive the flow (request OTP → enter code
/// → verify) without a network or real email. DEBUG-only; never ships.
///
/// Deletion-aware: `fetchAccountStatus` reports `.active` until
/// `deleteAccount` is called, then flips to `.deleted` for the stub account
/// — so the harness can exercise Account → Cancel (no call, still active)
/// and the confirmed-delete path without real network/OTP/prod. No
/// production bypass: everything lives in this DEBUG graph's in-memory
/// Keychain and throwaway database file.
///
/// Locked for thread safety (the stub is held across actor boundaries).
final class UITestingAuthRepository: AuthRepository, @unchecked Sendable {
    private static let user = UserDTO(
        id: "ui-test", email: "user@example.com", emailVerified: true
    )
    /// Test status-capability value, matching the seeded Keychain entry in
    /// `uiTesting(screen:)`. Far-future expiry so harness checks stay valid.
    static let testStatusCredential = "status-test-ui-test"
    private static let testStatusExpiresAt = "2099-01-01T00:00:00Z"

    private let lock = NSLock()
    private var deleted = false

    private static func session(for email: String) -> AuthSession {
        AuthSession(
            accessToken: "at-ui",
            refreshToken: "rt-ui",
            user: UserDTO(id: "ui-test", email: email, emailVerified: true),
            accountStatusCredential: testStatusCredential,
            accountStatusExpiresAt: testStatusExpiresAt
        )
    }

    /// Test observability: whether the stub account has been deleted.
    var isDeleted: Bool {
        lock.lock(); defer { lock.unlock() }
        return deleted
    }

    func requestOtp(email: String) async throws {}

    func verifyOtp(email: String, code: String) async throws -> AuthSession {
        Self.session(for: email)
    }

    func appleSignIn(identityToken: String, authorizationCode: String? = nil) async throws -> AuthSession {
        Self.session(for: "apple@privaterelay.appleid.com")
    }

    func refresh(refreshToken: String, attemptId: String) async throws -> AuthSession {
        Self.session(for: "user@example.com")
    }

    func logout() async throws {}

    func me() async throws -> MeResponse {
        MeResponse(
            user: Self.user,
            accountStatusCredential: Self.testStatusCredential,
            accountStatusExpiresAt: Self.testStatusExpiresAt
        )
    }

    func deleteAccount() async throws -> AccountDeletionOutcome {
        markDeleted()
        return .completed
    }

    func fetchAccountStatus(statusCredential: String) async throws -> AccountStatusResponse {
        AccountStatusResponse(accountID: "ui-test", state: isDeleted ? .deleted : .active)
    }

    func acquireAppleDeletionCredential(identityToken: String, authorizationCode: String?) async throws {}

    /// Synchronous lock dance (Swift 6 mode forbids direct `NSLock` use
    /// from async contexts — callers never touch the lock directly).
    private func markDeleted() {
        lock.lock(); deleted = true; lock.unlock()
    }
}
#endif
