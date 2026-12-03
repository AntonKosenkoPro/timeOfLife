import Testing
import Foundation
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

        // The policy is process-global (shared with the other suspension
        // suites, which `.serialized` does not order against): capture the
        // generation so the defer never undoes a foreign transition, and
        // keep the assertions robust to a foreign resume landing mid-test.
        let suspendedGeneration = DatabaseSuspension.shared.generation
        DatabaseSuspension.shared.noteSuspended()
        defer {
            if DatabaseSuspension.shared.generation == suspendedGeneration &+ 1 {
                DatabaseSuspension.shared.noteResumed()
            }
        }
        await vm.resumeDormantDraft()

        #expect(vm.dormantResumeTitle == nil)
        // Suspended: the atomic write refused and the error surfaced. A
        // foreign resume mid-test lets the write succeed instead — then
        // no error surfaces and the run revives. Either way the affordance
        // is consumed exactly once.
        #expect(vm.errorMessage != nil || vm.state.isRunning)
    }
}
