import Testing
import Foundation
@testable import TimeOfLife

/// My Day suggestion correction: chips read the full uncapped name history
/// (empty shows the 5 newest; typed ranks exact case-insensitive first,
/// then prefix newest-first, capped at 5). No fuzzy or substring matching.
@MainActor
@Suite("Planner chips suggestions (my-day correction)")
struct PlannerChipsSuggestionsTests {
    @Test("a match older than ten surfaces when typing")
    func olderThanTenMatchSurfaces() async throws {
        let (vm, store) = await makeContext()
        // One old matching entry plus eleven newer non-matching entries:
        // a capped pool of ten would lose the old match entirely.
        _ = try await store.createEntry(TimeEntry(
            id: "old", activityText: "Gym ancient",
            startedAt: Date(timeIntervalSinceReferenceDate: 1_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 1_600), durationSeconds: 600,
            categoryIDs: []
        ))
        for index in 0..<11 {
            _ = try await store.createEntry(TimeEntry(
                id: "n\(index)", activityText: "Task \(index)",
                startedAt: Date(timeIntervalSinceReferenceDate: Double(2_000 + index * 100)),
                endedAt: Date(timeIntervalSinceReferenceDate: Double(2_600 + index * 100)),
                durationSeconds: 600
            ))
        }
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.draft = "gym"
        #expect(vm.chips.map(\.activityText) == ["Gym ancient"])
    }

    @Test("empty draft shows the five newest names")
    func emptyShowsFiveNewest() async throws {
        let (vm, store) = await makeContext()
        for index in 0..<7 {
            _ = try await store.createEntry(TimeEntry(
                id: "e\(index)", activityText: "Entry \(index)",
                startedAt: Date(timeIntervalSinceReferenceDate: Double(1_000 + index * 100)),
                endedAt: Date(timeIntervalSinceReferenceDate: Double(1_600 + index * 100)),
                durationSeconds: 600
            ))
        }
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.draft = ""
        #expect(vm.chips.map(\.activityText) == (2...6).reversed().map { "Entry \($0)" })
        #expect(vm.chips.count == PlannerViewModel.chipDisplayCap)
    }

    @Test("an exact match ranks before newer prefix matches")
    func exactBeforeNewerPrefixes() async throws {
        let (vm, store) = await makeContext()
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Gym",
            startedAt: Date(timeIntervalSinceReferenceDate: 1_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 1_600), durationSeconds: 600
        ))
        _ = try await store.createEntry(TimeEntry(
            id: "e2", activityText: "Gymnastics",
            startedAt: Date(timeIntervalSinceReferenceDate: 2_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 2_600), durationSeconds: 600
        ))
        _ = try await store.createEntry(TimeEntry(
            id: "e3", activityText: "Gymbag",
            startedAt: Date(timeIntervalSinceReferenceDate: 3_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 3_600), durationSeconds: 600
        ))
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.draft = "gym"
        #expect(vm.chips.map(\.activityText) == ["Gym", "Gymbag", "Gymnastics"])
    }

    @Test("no match empties the strip and raises the placeholder")
    func noMatchShowsPlaceholder() async throws {
        let (vm, store) = await makeContext()
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Reading",
            startedAt: Date(timeIntervalSinceReferenceDate: 1_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 1_600), durationSeconds: 600
        ))
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.draft = "zzz"
        #expect(vm.chips.isEmpty)
        #expect(vm.showsChipsNoMatch)
    }

    @Test("a full-pool chip stages its ordered set for the created task")
    func stagedSetFromFullPool() async throws {
        let (vm, store) = await makeContext(categories: [("c1", "Work"), ("c2", "Gym")])
        _ = try await store.createEntry(TimeEntry(
            id: "old", activityText: "Gym ancient",
            startedAt: Date(timeIntervalSinceReferenceDate: 1_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 1_600), durationSeconds: 600,
            categoryIDs: ["c1", "c2"]
        ))
        for index in 0..<11 {
            _ = try await store.createEntry(TimeEntry(
                id: "n\(index)", activityText: "Task \(index)",
                startedAt: Date(timeIntervalSinceReferenceDate: Double(2_000 + index * 100)),
                endedAt: Date(timeIntervalSinceReferenceDate: Double(2_600 + index * 100)),
                durationSeconds: 600
            ))
        }
        vm.invalidate()
        await vm.loadIfNeeded()
        vm.draft = "gym"
        let chip = try #require(vm.chips.first { $0.activityText == "Gym ancient" })
        #expect(vm.chipIconSymbol(for: chip) == CatalogIcon.tag.displaySymbol)
        vm.fillFromChip(chip)
        #expect(vm.stagedChip == StagedChip(text: "Gym ancient", categoryIDs: ["c1", "c2"]))
        await vm.submit()
        #expect(vm.snapshot.tasks.first?.categoryIDs == ["c1", "c2"])
    }

    // MARK: - Helpers

    private func makeContext(
        categories: [(id: String, name: String)] = []
    ) async -> (vm: PlannerViewModel, store: LocalStore) {
        // swiftlint:disable:next force_try
        let store = try! LocalStore(url: temporaryStoreURL())
        for (id, name) in categories {
            _ = try? await store.createCategory(Category(id: id, name: name, icon: CatalogIcon.tag.rawValue))
        }
        let vm = PlannerViewModel(
            store: store,
            undoBuffer: UndoBufferStore(store: store),
            timer: TimerService(store: store)
        )
        return (vm, store)
    }

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "planner-suggest"))
    }
}
