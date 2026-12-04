import Testing
import Foundation
import GRDB
@testable import TimeOfLife

/// Dormant-draft resume affordance (optional-account-sync): after adoption
/// stashes a conflicting destination run, Track offers an explicit resume
/// that revives it as the active run. The affordance is consumed
/// unconditionally on resume — a skipped follow-up reload (suspension,
/// failure) must never leave a phantom resume button over a consumed
/// draft.
@MainActor
@Suite("Dormant resume affordance", .serialized)
struct DormantResumeTests {

    /// Builds an account store holding a stashed dormant draft and no
    /// active run (adoption overwrote a destination run, then the guest
    /// run was cleared): exactly what `TrackViewModel.load()` surfaces
    /// as the resume affordance.
    private func makeStoreWithDormant() async throws -> LocalStore {
        let base = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
        let guest = LocalStore()
        let guestID = UUID().uuidString.lowercased()
        try await guest.openGuest(datasetID: guestID, in: base)
        _ = try await guest.seedStarterCategoriesIfNeeded(names: String.starterCategoryNames)
        try await guest.saveTimerDraft(
            activityText: "Guest run", categoryIDs: [],
            startedAt: Date(timeIntervalSinceReferenceDate: 3_000), notes: ""
        )
        let dest = LocalStore()
        try await dest.openAccount(userID: "dorm-" + UUID().uuidString.lowercased(), in: base)
        _ = try await dest.seedStarterCategoriesIfNeeded(names: String.starterCategoryNames)
        try await dest.saveTimerDraft(
            activityText: "Account run", categoryIDs: [],
            startedAt: Date(timeIntervalSinceReferenceDate: 4_000), notes: ""
        )
        let snapshot = try await guest.claimGuestForHandoff(transferID: "t-dorm")
        let mapping = GuestAdoptionCoordinator.resolveCategoryMapping(
            snapshot: snapshot, destinationCategories: try await dest.categories())
        try await dest.importGuestAdoption(GuestAdoptionImport(snapshot: snapshot, categoryMapping: mapping))
        // Clear the imported guest run: the dormant account run is now
        // the only draft behind the affordance.
        try await dest.clearTimerDraft()
        try #require(try await dest.dormantTimerDraft()?.activityText == "Account run")
        return dest
    }

    private func makeViewModel(store: LocalStore) -> TrackViewModel {
        TrackViewModel(
            service: TimerService(store: store),
            connectivity: MockConnectivity(connected: true)
        )
    }

    @Test("load surfaces the dormant draft, resume revives it and clears the affordance")
    func resumeRevivesDormantAndClearsAffordance() async throws {
        let store = try await makeStoreWithDormant()
        let vm = makeViewModel(store: store)

        await vm.loadIfNeeded()
        #expect(vm.dormantResumeTitle != nil)

        await vm.resumeDormantDraft()

        #expect(vm.dormantResumeTitle == nil)
        #expect(vm.state.isRunning)
        #expect(try await store.timerDraft()?.activityText == "Account run")
        #expect(try await store.dormantTimerDraft() == nil)
    }

    @Test("resume consumes the affordance even when the reload is suspended")
    func resumeClearsAffordanceWhileSuspended() async throws {
        let store = try await makeStoreWithDormant()
        let vm = makeViewModel(store: store)
        await vm.loadIfNeeded()
        try #require(vm.dormantResumeTitle != nil)

        // Park the queues with the GRDB suspension post directly — WITHOUT
        // flipping the process-global `DatabaseSuspension` flag. The flag is
        // what makes foreign suites fail with `.suspended` refusals (the
        // `isSuspended` pre-check); parking alone only affects queues, the
        // same blast radius as a genuine suspension, and this suite's own
        // store is the only queue under test. The write below then fails
        // with a suspension-classified GRDB abort — the same classification
        // the flag path produces — and the affordance is still consumed.
        NotificationCenter.default.post(name: Database.suspendNotification, object: nil)
        defer {
            NotificationCenter.default.post(name: Database.resumeNotification, object: nil)
        }
        await vm.resumeDormantDraft()

        #expect(vm.dormantResumeTitle == nil)
        // Deterministic now that no global flag can flip mid-test: the
        // suspended write always refuses (no banner — a suspension refusal
        // is a transient lifecycle transition, not a data failure) and never
        // revives the run.
        #expect(vm.errorMessage == nil)
        #expect(!vm.state.isRunning)
    }
}
