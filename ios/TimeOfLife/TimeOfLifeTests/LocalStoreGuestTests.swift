// swiftlint:disable file_length
import Testing
import Foundation
@testable import TimeOfLife

/// Guest datasets and one-way adoption (optional-account-sync): binding,
/// relay isolation, claim fencing, the transactional import, and the
/// dormant draft.
@MainActor
@Suite("LocalStore Guest")
struct LocalStoreGuestTests {

    // MARK: - Helpers

    private func temporaryBaseDirectory() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
    }

    private func makeGuest(base: URL? = nil, datasetID: String = UUID().uuidString.lowercased()) async throws -> LocalStore {
        let store = LocalStore()
        try await store.openGuest(datasetID: datasetID, in: base ?? temporaryBaseDirectory())
        return store
    }

    private func makeAccount(userID: String = "u1", base: URL? = nil) async throws -> LocalStore {
        let store = LocalStore()
        try await store.openAccount(userID: userID, in: base ?? temporaryBaseDirectory())
        return store
    }

    private func seedGuest(_ store: LocalStore) async throws -> [Category] {
        let result = try await store.seedStarterCategoriesIfNeeded(names: String.starterCategoryNames)
        guard case .seeded(let categories) = result else {
            Issue.record("expected guest seeding to insert starters")
            return []
        }
        return categories
    }

    private func makeCategory(name: String, id: String = UUID().uuidString, icon: String = "tag") -> Category {
        Category(
            id: id,
            name: name,
            icon: icon,
            createdAt: Date(timeIntervalSinceReferenceDate: 1_000),
            updatedAt: Date(timeIntervalSinceReferenceDate: 1_000)
        )
    }

    private func makeEntry(id: String = UUID().uuidString, text: String = "Gym", categoryIDs: [String] = []) -> TimeEntry {
        TimeEntry(
            id: id,
            activityText: text,
            startedAt: Date(timeIntervalSinceReferenceDate: 2_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 2_600),
            durationSeconds: 600,
            categoryIDs: categoryIDs,
            notes: "",
            createdAt: Date(timeIntervalSinceReferenceDate: 2_600),
            updatedAt: Date(timeIntervalSinceReferenceDate: 2_600)
        )
    }

    // MARK: - Binding

    @Test("guest binds its own file with a local-only identity")
    func guestBindingIdentity() async throws {
        let id = UUID().uuidString.lowercased()
        let store = try await makeGuest(base: temporaryBaseDirectory(), datasetID: id)
        let guestBound = await store.isGuestBound
        #expect(guestBound)
        let boundID = await store.boundUserID
        #expect(boundID == "guest_\(id)")
        let boundFile = await store.boundURL?.lastPathComponent
        #expect(boundFile == "lifio_guest_\(id).db")
        #expect(boundFile != LocalStore.databaseFileName(userID: id))
    }

    @Test("guest binding reopens the same file across launches")
    func guestBindingIntegrity() async throws {
        let id = UUID().uuidString.lowercased()
        let base = temporaryBaseDirectory()
        let first = try await makeGuest(base: base, datasetID: id)
        _ = try await seedGuest(first)
        await first.closeAccount()

        let second = try await makeGuest(base: base, datasetID: id)
        let secondBound = await second.isGuestBound
        #expect(secondBound)
        #expect(try await second.categories().count == 8)
        let secondFile = await second.boundURL?.lastPathComponent
        #expect(secondFile?.hasPrefix("lifio_guest_") == true)
    }

    @Test("same guest bind is a no-op")
    func guestSameBindNoop() async throws {
        let id = UUID().uuidString.lowercased()
        let base = temporaryBaseDirectory()
        let store = try await makeGuest(base: base, datasetID: id)
        try await store.openGuest(datasetID: id, in: base)
        let rebound = await store.isGuestBound
        #expect(rebound)
        let reboundID = await store.boundUserID
        #expect(reboundID == "guest_\(id)")
    }

    // MARK: - Relay isolation

    @Test("guest mutations enqueue no relay work")
    func guestMutationsEnqueueNothing() async throws {
        let store = try await makeGuest()
        _ = try await seedGuest(store)
        let custom = makeCategory(name: "Band practice")
        _ = try await store.createCategory(custom)
        let entry = makeEntry(categoryIDs: [custom.id])
        let mutation = try await store.createEntry(entry)
        guard case .created = mutation else {
            Issue.record("expected entry creation, got \(mutation)")
            return
        }
        try await store.saveTimerDraft(activityText: "Jam", categoryIDs: [custom.id], startedAt: Date())
        #expect(try await store.outboxRows().isEmpty)
        #expect(try await store.outboxRowCount() == 0)
    }

    @Test("guest planner writes enqueue no relay work")
    func guestPlannerWritesEnqueueNothing() async throws {
        let store = try await makeGuest()
        _ = try await seedGuest(store)
        let created = try await store.createPlannerTask(
            id: "task-1", name: "Buy milk", positionKey: PlannerPositionKey.initial,
            operationID: "op-1", categoryIDs: []
        )
        guard case .saved = created else {
            Issue.record("expected task creation, got \(created)")
            return
        }
        _ = try await store.completePlannerTask(id: "task-1", completedOn: "2026-11-01", operationID: "op-2")
        #expect(try await store.outboxRows().isEmpty)
    }

    @Test("guest undo finalization stays local")
    func guestUndoCommitEnqueuesNothing() async throws {
        let store = try await makeGuest()
        _ = try await seedGuest(store)
        let doomed = makeCategory(name: "Doomed")
        _ = try await store.createCategory(doomed)
        let entry = makeEntry(categoryIDs: [doomed.id])
        _ = try await store.createEntry(entry)
        _ = try await store.deleteEntryUndoable(id: entry.id)
        try await store.undoBufferCommitAll()
        #expect(try await store.outboxRows().isEmpty)
        #expect(try await store.entry(id: entry.id) == nil)
    }

    @Test("account mutations still enqueue relay work")
    func accountMutationsEnqueue() async throws {
        let store = try await makeAccount()
        _ = try await store.seedStarterCategoriesIfNeeded(names: ["W1", "W2", "W3", "W4", "W5", "W6", "W7", "W8"])
        let custom = makeCategory(name: "Band practice")
        _ = try await store.createCategory(custom)
        #expect(try await store.outboxRows().count == 9)
    }

    // MARK: - Seeding + fingerprints

    @Test("guest seeds once and records fingerprints")
    func guestSeedFingerprints() async throws {
        let store = try await makeGuest()
        let seeded = try await seedGuest(store)
        #expect(seeded.count == 8)
        let prints = try await store.seedFingerprints()
        #expect(prints.count == 8)
        #expect(prints[seeded[0].id]?.name == seeded[0].name)
        #expect(prints[seeded[0].id]?.icon == seeded[0].icon)
        let again = try await store.seedStarterCategoriesIfNeeded(names: String.starterCategoryNames)
        guard case .alreadySeeded = again else {
            Issue.record("expected alreadySeeded, got \(again)")
            return
        }
    }

    // MARK: - Claim fencing

    @Test("claim captures the live snapshot and retires the dataset")
    func claimSnapshotAndFence() async throws {
        let store = try await makeGuest()
        let seeded = try await seedGuest(store)
        let custom = makeCategory(name: "Band practice")
        _ = try await store.createCategory(custom)
        _ = try await store.createEntry(makeEntry(categoryIDs: [custom.id, seeded[0].id]))
        _ = try await store.createPlannerTask(
            id: "task-1", name: "Buy milk", positionKey: PlannerPositionKey.initial,
            operationID: "op-1", categoryIDs: [custom.id]
        )
        try await store.saveTimerDraft(activityText: "Jam", categoryIDs: [custom.id], startedAt: Date(), notes: "n")

        let snapshot = try await store.claimGuestForHandoff(transferID: "t-1")
        #expect(snapshot.categories.count == 9)
        #expect(snapshot.entries.count == 1)
        #expect(snapshot.tasks.count == 1)
        #expect(snapshot.draft?.activityText == "Jam")
        #expect(snapshot.fingerprints.count == 8)

        // The claim itself retired the dataset: every subsequent access —
        // including this marker read — refuses until the store rebinds.
        do {
            _ = try await store.guestHandoffClaim()
            Issue.record("expected datasetRetired on marker read")
        } catch let error as LocalStore.LocalStoreError {
            #expect(error == .datasetRetired)
        }
        do {
            _ = try await store.categories()
            Issue.record("expected datasetRetired")
        } catch let error as LocalStore.LocalStoreError {
            #expect(error == .datasetRetired)
        }
        do {
            _ = try await store.createCategory(makeCategory(name: "Late"))
            Issue.record("expected datasetRetired on write")
        } catch let error as LocalStore.LocalStoreError {
            #expect(error == .datasetRetired)
        }
    }

    @Test("cancel lifts the claim fence")
    func cancelClaimReopens() async throws {
        let store = try await makeGuest()
        _ = try await seedGuest(store)
        _ = try await store.claimGuestForHandoff(transferID: "t-1")
        try await store.cancelGuestHandoffClaim()
        #expect(try await store.guestHandoffClaim() == nil)
        #expect(try await store.categories().count == 8)
        _ = try await store.createCategory(makeCategory(name: "After cancel"))
        #expect(try await store.categories().count == 9)
    }

    // MARK: - Distinct names

    @Test("distinct adoption names respect uniqueness and the length cap")
    func distinctAdoptionNames() {
        #expect(LocalStore.distinctAdoptionName(base: "Work", takenLowercased: ["play"]) == "Work")
        #expect(LocalStore.distinctAdoptionName(base: "Work", takenLowercased: ["work"]) == "Work (2)")
        #expect(LocalStore.distinctAdoptionName(base: "Work", takenLowercased: ["work", "work (2)"]) == "Work (3)")
        #expect(LocalStore.distinctAdoptionName(base: "WORK", takenLowercased: ["work"]) == "WORK (2)")
        let long = String(repeating: "w", count: 60)
        let distinct = LocalStore.distinctAdoptionName(base: long, takenLowercased: [long])
        #expect(distinct.count <= CategoryName.maxLength)
        #expect(distinct.hasSuffix(" (2)"))
    }

    // MARK: - Import

    /// A guest with an untouched starter (Work), an edited starter
    /// (Sport → Jogging!), a custom colliding with a relay-winner name
    /// (Band Practice vs the account's band practice), an unused custom,
    /// an entry, a completed task, an open task, and a linked draft.
    private func makeRichGuest(base: URL) async throws -> (LocalStore, Category, Category) {
        let store = try await makeGuest(base: base)
        let seeded = try await seedGuest(store)
        guard let work = seeded.first(where: { $0.icon == CatalogIcon.briefcase.rawValue }),
              let sport = seeded.first(where: { $0.icon == CatalogIcon.figureRun.rawValue }) else {
            Issue.record("missing seeded starters")
            throw LocalStore.LocalStoreError.notBound
        }
        // A user edit bumps updatedAt past the seed stamp (LWW rule).
        var edited = sport
        edited.name = "Jogging!"
        edited.updatedAt = Date(timeIntervalSinceReferenceDate: 2_000_000_000)
        guard try await store.updateCategory(edited) else {
            Issue.record("expected edited starter to save")
            throw LocalStore.LocalStoreError.notBound
        }
        let colliding = makeCategory(name: "Band Practice")
        _ = try await store.createCategory(colliding)
        let unused = makeCategory(name: "Stargazing")
        _ = try await store.createCategory(unused)
        _ = try await store.createEntry(makeEntry(text: "Run", categoryIDs: [work.id, edited.id, unused.id]))
        let taskCreated = try await store.createPlannerTask(
            id: "guest-task-1", name: "Plan trip", positionKey: PlannerPositionKey.initial,
            operationID: "op-1", categoryIDs: [colliding.id], notes: "pack"
        )
        guard case .saved = taskCreated else {
            Issue.record("expected saved task")
            throw LocalStore.LocalStoreError.notBound
        }
        _ = try await store.completePlannerTask(id: "guest-task-1", completedOn: "2026-11-30", operationID: "op-2")
        _ = try await store.createPlannerTask(
            id: "guest-task-2", name: "Someday", positionKey: "500001",
            operationID: "op-3", categoryIDs: []
        )
        try await store.saveTimerDraft(
            activityText: "Jam", categoryIDs: [colliding.id], startedAt: Date(timeIntervalSinceReferenceDate: 3_000),
            notes: "loud", plannerTaskID: "guest-task-2"
        )
        return (store, work, colliding)
    }

    private func makeRichDestination(base: URL) async throws -> (LocalStore, Category) {
        let store = try await makeAccount(userID: "dest-1", base: base)
        // The relay winner for the guest's untouched Work (same name,
        // different icon and identity) plus an independently created
        // same-name rival for the guest custom.
        let accountWork = makeCategory(name: "work", id: "dest-work", icon: "moonStars")
        _ = try await store.createCategory(accountWork)
        let rival = makeCategory(name: "band practice", id: "dest-band")
        _ = try await store.createCategory(rival)
        _ = try await store.createEntry(makeEntry(id: "dest-entry-1", text: "Deep work", categoryIDs: ["dest-work"]))
        let taskCreated = try await store.createPlannerTask(
            id: "dest-task-1", name: "Existing", positionKey: PlannerPositionKey.initial,
            operationID: "op-dest", categoryIDs: ["dest-work"]
        )
        guard case .saved = taskCreated else {
            Issue.record("expected saved dest task")
            throw LocalStore.LocalStoreError.notBound
        }
        return (store, accountWork)
    }

    @Test("import appends rows with mapping and distinct names")
    func importAppendsRows() async throws {
        let pair = try await makeClaimedPair()
        let dest = pair.dest
        try await dest.importGuestAdoption(GuestAdoptionImport(snapshot: pair.snapshot, categoryMapping: pair.mapping))

        let destCats = try await dest.categories()
        #expect(destCats.count == 11)
        let reused = try await dest.category(id: pair.accountWork.id)
        #expect(reused?.icon == pair.accountWork.icon)
        #expect(try await dest.category(id: pair.work.id) == nil)
        let renamedColliding = try await dest.category(id: pair.colliding.id)
        #expect(renamedColliding?.name == "Band Practice (2)")

        let imported = try await dest.entry(id: pair.snapshot.entries[0].id)
        let joggingID = pair.snapshot.categories.first { $0.name == "Jogging!" }?.id
        let stargazingID = pair.snapshot.categories.first { $0.name == "Stargazing" }?.id
        #expect(imported?.categoryIDs == [pair.accountWork.id, joggingID, stargazingID].compactMap { $0 })
        #expect(imported?.categoryIDs.contains(pair.work.id) == false)

        let tasks = try await dest.plannerTasks()
        #expect(tasks.map(\.id) == ["dest-task-1", "guest-task-1", "guest-task-2"])
        #expect(tasks[1].completedOn == "2026-11-30")
        #expect(tasks[1].notes == "pack")
        #expect(tasks[1].categoryIDs == [pair.colliding.id])

        let outbox = try await dest.outboxRows()
        let taskOps = outbox.filter { $0.resource == "planner_task" }
        #expect(taskOps.count == 4)
        let opIDs = Set(taskOps.compactMap { row -> String? in
            guard let payload = row.payload,
                  let data = payload.data(using: .utf8),
                  let op = try? JSONDecoder().decode(PlannerOperationPayload.self, from: data)
            else { return nil }
            return op.operationID
        })
        #expect(opIDs == ["op-dest", "t-1:guest-task-1:create", "t-1:guest-task-1:complete", "t-1:guest-task-2:create"])

        let draft = try await dest.timerDraft()
        #expect(draft?.activityText == "Jam")
        #expect(draft?.notes == "loud")
        #expect(draft?.categoryIDs == [pair.colliding.id])
        #expect(draft?.plannerTaskID == "guest-task-2")
    }

    private struct AdoptedPair {
        var dest: LocalStore
        var snapshot: GuestHandoffSnapshot
        var mapping: [String: String]
        var work: Category
        var colliding: Category
        var accountWork: Category
    }

    private func makeClaimedPair() async throws -> AdoptedPair {
        let (guest, work, colliding) = try await makeRichGuest(base: temporaryBaseDirectory())
        let (dest, accountWork) = try await makeRichDestination(base: temporaryBaseDirectory())
        let snapshot = try await guest.claimGuestForHandoff(transferID: "t-1")
        let mapping = GuestAdoptionCoordinator.resolveCategoryMapping(
            snapshot: snapshot,
            destinationCategories: try await dest.categories()
        )
        #expect(mapping[work.id] == accountWork.id)
        #expect(mapping[colliding.id] == nil)
        return AdoptedPair(
            dest: dest, snapshot: snapshot, mapping: mapping,
            work: work, colliding: colliding, accountWork: accountWork
        )
    }

    @Test("import writes receipt and seal, then ignores re-imports")
    func importWritesReceiptAndIsIdempotent() async throws {
        let pair = try await makeClaimedPair()
        let dest = pair.dest
        let adoption = GuestAdoptionImport(snapshot: pair.snapshot, categoryMapping: pair.mapping)
        try await dest.importGuestAdoption(adoption)

        #expect(try await dest.adoptionReceipt() == "t-1")
        #expect(try await dest.categoryStartersSeeded())
        #expect(try await dest.adoptedSourceDataset() == "guest_\(pair.snapshot.guestDatasetID)")
        #expect(try await dest.adoptedCategoryMapping()[pair.work.id] == pair.accountWork.id)

        let catCount = try await dest.categories().count
        let taskCount = try await dest.plannerTasks().count
        let outboxCount = try await dest.outboxRows().count
        try await dest.importGuestAdoption(adoption)
        #expect(try await dest.categories().count == catCount)
        #expect(try await dest.plannerTasks().count == taskCount)
        #expect(try await dest.outboxRows().count == outboxCount)
    }

    @Test("re-import with a changed snapshot converges new rows instead of skipping")
    func importReimportsChangedSnapshot() async throws {
        // Crash recovery: the import committed, the guest grew post-crash
        // writes, and the re-enroll presents the same transfer id with a new
        // snapshot. The receipt alone would skip it and lose the new rows;
        // the snapshot-bound receipt re-imports and the upserts converge.
        let pair = try await makeClaimedPair()
        let dest = pair.dest
        try await dest.importGuestAdoption(GuestAdoptionImport(snapshot: pair.snapshot, categoryMapping: pair.mapping))
        let catCount = try await dest.categories().count
        let entryCount = try await dest.entries().count

        var grown = pair.snapshot
        grown.entries.append(makeEntry(id: "post-crash-entry", text: "Late set"))
        try await dest.importGuestAdoption(GuestAdoptionImport(snapshot: grown, categoryMapping: pair.mapping))

        #expect(try await dest.entries().count == entryCount + 1)
        #expect(try await dest.entry(id: "post-crash-entry")?.activityText == "Late set")
        // Upserts converge: previously imported rows are updated in place,
        // never duplicated.
        #expect(try await dest.categories().count == catCount)
        let entryIDs = try await dest.entries().map(\.id)
        #expect(Set(entryIDs).count == entryIDs.count)
        #expect(try await dest.adoptionReceipt() == "t-1")
    }

    @Test("import refuses a guest-bound store")
    func importRefusesGuestBinding() async throws {
        let guest = try await makeGuest()
        _ = try await seedGuest(guest)
        let snapshot = try await guest.claimGuestForHandoff(transferID: "t-guest-import")
        // A failed commit lifts the fence so the guest stays usable — the
        // store is guest-bound again, and importing INTO it must refuse:
        // guest rows must never be staged for relay.
        await guest.reopenAfterFailedCommit()
        await #expect(throws: LocalStore.LocalStoreError.notBound) {
            try await guest.importGuestAdoption(
                GuestAdoptionImport(snapshot: snapshot, categoryMapping: [:]))
        }
    }

    @Test("import stashes a conflicting destination draft as dormant")
    func importStashesConflictingDraft() async throws {
        let (guest, _, _) = try await makeRichGuest(base: temporaryBaseDirectory())
        let (dest, _) = try await makeRichDestination(base: temporaryBaseDirectory())
        try await dest.saveTimerDraft(activityText: "Account run", categoryIDs: [], startedAt: Date(), notes: "keep")

        let snapshot = try await guest.claimGuestForHandoff(transferID: "t-1")
        let mapping = GuestAdoptionCoordinator.resolveCategoryMapping(
            snapshot: snapshot, destinationCategories: try await dest.categories())
        try await dest.importGuestAdoption(GuestAdoptionImport(snapshot: snapshot, categoryMapping: mapping))

        #expect(try await dest.timerDraft()?.activityText == "Jam")
        let dormant = try await dest.dormantTimerDraft()
        #expect(dormant?.activityText == "Account run")
        #expect(dormant?.notes == "keep")

        #expect(try await dest.resumeDormantTimerDraft() == false)
        try await dest.clearTimerDraft()
        #expect(try await dest.resumeDormantTimerDraft() == true)
        #expect(try await dest.timerDraft()?.activityText == "Account run")
        #expect(try await dest.dormantTimerDraft() == nil)
    }

    @Test("ownsDataset attributes the retired guest to the account")
    func ownsDatasetAfterAdoption() async throws {
        let (guest, _, _) = try await makeRichGuest(base: temporaryBaseDirectory())
        let (dest, _) = try await makeRichDestination(base: temporaryBaseDirectory())
        let snapshot = try await guest.claimGuestForHandoff(transferID: "t-1")
        let mapping = GuestAdoptionCoordinator.resolveCategoryMapping(
            snapshot: snapshot, destinationCategories: try await dest.categories())
        let guestIdentity = "guest_\(snapshot.guestDatasetID)"
        #expect(try await dest.ownsDataset(guestIdentity) == false)
        try await dest.importGuestAdoption(GuestAdoptionImport(snapshot: snapshot, categoryMapping: mapping))
        #expect(try await dest.ownsDataset(guestIdentity) == true)
        #expect(try await dest.ownsDataset("dest-1") == true)
        #expect(try await dest.ownsDataset("other") == false)
        #expect(try await dest.ownsDataset(nil) == false)
    }

    @Test("guest file erases by dataset without touching accounts")
    func eraseGuestFile() async throws {
        let base = temporaryBaseDirectory()
        let guestID = UUID().uuidString.lowercased()
        let guest = try await makeGuest(base: base, datasetID: guestID)
        _ = try await seedGuest(guest)
        let account = try await makeAccount(userID: "u1", base: base)
        _ = try await seedGuest(account)
        try LocalStore.eraseGuest(datasetID: guestID, in: base)
        let guestPath = await guest.boundURL?.path
        let accountPath = await account.boundURL?.path
        #expect(guestPath.map { FileManager.default.fileExists(atPath: $0) } == false)
        #expect(accountPath.map { FileManager.default.fileExists(atPath: $0) } == true)
        try LocalStore.eraseGuest(datasetID: guestID, in: base)
    }
}
