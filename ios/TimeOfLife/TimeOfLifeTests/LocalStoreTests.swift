// swiftlint:disable file_length
import Testing
import Foundation
import GRDB
@testable import TimeOfLife

@Suite("LocalStore")
struct LocalStoreTests {

    // MARK: - Helpers

    private func temporaryStoreURL(userID: String, base: URL? = nil) -> URL {
        (base ?? URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString))
            .appendingPathComponent(LocalStore.databaseFileName(userID: userID))
    }

    /// A throwaway base directory so per-account-file tests can assert on
    /// real file presence/absence without touching other tests' files.
    private func temporaryBaseDirectory() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
    }

    private func makeStore(userID: String? = "u1", base: URL? = nil) throws -> LocalStore {
        try LocalStore(
            url: temporaryStoreURL(userID: userID ?? "u1", base: base),
            userID: userID
        )
    }

    /// Drops the notes column to simulate a pre-notes install.
    /// Fixture-only: app mutation paths stay behind LocalStore.
    private func regressTimerStateToPreNotesShape(at url: URL) throws {
        let queue = try DatabaseQueue(path: url.path)
        try queue.write { db in
            try db.execute(sql: "ALTER TABLE timer_state DROP COLUMN notes")
        }
    }

    /// Restores the retired provenance residue to simulate a pre-removal
    /// install (edited-in-place v1/v2 creations): upgraded files keep
    /// `source`/`source_ref` plus their unique index while fresh installs
    /// never get them.
    /// Fixture-only: app mutation paths stay behind LocalStore.
    private func regressEntriesToLegacyProvenanceShape(at url: URL) throws {
        let queue = try DatabaseQueue(path: url.path)
        try queue.write { db in
            try db.execute(sql: "ALTER TABLE entries ADD COLUMN source TEXT NOT NULL DEFAULT 'manual'")
            try db.execute(sql: "ALTER TABLE entries ADD COLUMN source_ref TEXT")
            try db.execute(sql: "CREATE UNIQUE INDEX index_entries_on_source_source_ref ON entries (source, source_ref)")
        }
    }

    /// Non-async readers so GRDB resolves the synchronous `fetchAll`/`read`
    /// overloads (an async context would infer the async variants, which
    /// `DatabaseQueue.read` cannot take). Fixture-only.
    private func entryColumnNames(at url: URL) throws -> [String] {
        let queue = try DatabaseQueue(path: url.path)
        return try queue.read { db in
            try String.fetchAll(db, sql: "SELECT name FROM pragma_table_info('entries')")
        }
    }

    private func entrySourceIndexNames(at url: URL) throws -> [String] {
        let queue = try DatabaseQueue(path: url.path)
        return try queue.read { db in
            try String.fetchAll(db, sql: """
                SELECT name FROM sqlite_master
                WHERE type = 'index' AND tbl_name = 'entries'
                  AND name = 'index_entries_on_source_source_ref'
                """)
        }
    }

    private func temporaryStoreURL() -> URL {
        temporaryStoreURL(userID: "u1")
    }

    private func makeCategory(
        id: String = "cat-1",
        name: String = "Work",
        updatedAt: Date = Date(timeIntervalSinceReferenceDate: 2_000)
    ) -> Category {
        Category(
            id: id,
            name: name,
            icon: "briefcase",
            createdAt: Date(timeIntervalSinceReferenceDate: 1_000),
            updatedAt: updatedAt
        )
    }

    private func makeEntry(
        id: String = "entry-1",
        activityText: String = "Coding",
        startedAt: Date = Date(timeIntervalSinceReferenceDate: 2_500),
        notes: String = "",
        categoryIDs: [String] = [],
        updatedAt: Date = Date(timeIntervalSinceReferenceDate: 3_000)
    ) -> TimeEntry {
        TimeEntry(
            id: id,
            activityText: activityText,
            startedAt: startedAt,
            endedAt: startedAt.addingTimeInterval(600),
            durationSeconds: 600,
            categoryIDs: categoryIDs,
            notes: notes,
            createdAt: Date(timeIntervalSinceReferenceDate: 2_000),
            updatedAt: updatedAt
        )
    }

    // MARK: - Entry creation (owned fields + single outbox row)

    @Test("createEntry writes text, categories, notes, and one outbox row")
    func createEntryEnqueuesOutbox() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory())
        let entry = makeEntry(notes: "note", categoryIDs: ["cat-1"])
        let outcome = try await store.createEntry(entry)

        guard case let .created(stored) = outcome else {
            Issue.record("expected created outcome, got \(outcome)")
            return
        }
        #expect(stored == entry)

        let fetched = try await store.entry(id: entry.id)
        #expect(fetched == entry)

        let rows = try await store.outboxRows()
        // Seeded category create + entry create.
        #expect(rows.count == 2)
        let row = try #require(rows.first { $0.resource == "entry" })
        #expect(row.recordID == entry.id)
        #expect(row.op == "create")
        let payload = try #require(row.payload)
        let decoded = try JSONDecoder().decode(TimeEntry.self, from: Data(payload.utf8))
        #expect(decoded == entry)
    }

    @Test("createEntry trims the text before persisting")
    func createEntryTrimsText() async throws {
        let store = try makeStore()
        let outcome = try await store.createEntry(makeEntry(activityText: "  Coding  "))
        guard case let .created(entry) = outcome else {
            Issue.record("expected created outcome, got \(outcome)")
            return
        }
        #expect(entry.activityText == "Coding")
        #expect(try await store.entry(id: entry.id)?.activityText == "Coding")
    }

    @Test("createEntry is case-sensitive: Gym and GYM are distinct entries")
    func createEntryIsCaseSensitive() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry(id: "entry-1", activityText: "Gym"))
        _ = try await store.createEntry(makeEntry(id: "entry-2", activityText: "GYM"))
        let entries = try await store.entries()
        #expect(Set(entries.map(\.activityText)) == ["Gym", "GYM"])
    }

    @Test("createEntry rejects empty and overlong text without persisting")
    func createEntryValidatesText() async throws {
        let store = try makeStore()
        let empty = try await store.createEntry(makeEntry(id: "entry-1", activityText: "   "))
        #expect(empty == .invalid(.empty))
        let long = try await store.createEntry(
            makeEntry(id: "entry-2", activityText: String(repeating: "a", count: 61))
        )
        #expect(long == .invalid(.tooLong))
        #expect(try await store.entries().isEmpty)
        #expect(try await store.outboxRows().isEmpty)
    }

    @Test("createEntry is idempotent on id")
    func createEntryIsIdempotent() async throws {
        let store = try makeStore()
        let entry = makeEntry()
        _ = try await store.createEntry(entry)
        let replay = try await store.createEntry(entry)
        guard case .created = replay else {
            Issue.record("expected created outcome on replay")
            return
        }
        let rows = try await store.outboxRows()
        #expect(rows.count == 1)
        #expect(try await store.entries().count == 1)
    }

    @Test("createEntry rolls back everything when a category is unknown")
    func createEntryInvalidAssociationRollsBack() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory())
        do {
            _ = try await store.createEntry(makeEntry(categoryIDs: ["cat-1", "ghost"]))
            Issue.record("expected invalidCategory throw")
        } catch let error as AssociationError {
            #expect(error == .invalidCategory("ghost"))
        }
        #expect(try await store.entry(id: "entry-1") == nil)
        // The seeded category's own outbox row survives; only the entry's
        // write must roll back.
        #expect(!(try await store.outboxRows()).contains { $0.recordID == "entry-1" })
    }

    @Test("createEntry stores an empty default notes value")
    func createEntryDefaultsNotes() async throws {
        let store = try makeStore()
        let outcome = try await store.createEntry(makeEntry())
        guard case let .created(entry) = outcome else {
            Issue.record("expected created outcome")
            return
        }
        #expect(entry.notes.isEmpty)
        #expect(try await store.entry(id: entry.id)?.notes.isEmpty == true)
    }

    // MARK: - Entry update (LWW)

    @Test("stale updateEntry returns false and changes nothing")
    func staleEntryUpdateIsRejected() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry(updatedAt: Date(timeIntervalSinceReferenceDate: 4_000)))

        let stale = makeEntry(activityText: "Stale", updatedAt: Date(timeIntervalSinceReferenceDate: 3_000))
        let applied = try await store.updateEntry(stale)
        #expect(!applied)

        let stored = try await store.entry(id: "entry-1")
        #expect(stored?.activityText == "Coding")
        let rows = try await store.outboxRows()
        #expect(rows.count == 1)
        #expect(rows.first?.op == "create")
    }

    @Test("same-stamp updateEntry is an idempotent no-op, never a duplicate outbox row")
    func sameStampEntryUpdateIsNoOp() async throws {
        // Relay parity: the relay's PATCH guard is strictly newer
        // (`updated_at < ?`, pinned by SameSecondConflictsWithoutHang), so a
        // tie must not report success locally only to 409 on push — it is
        // rejected here and enqueues nothing.
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry(updatedAt: Date(timeIntervalSinceReferenceDate: 4_000)))

        let replay = makeEntry(activityText: "Replay", updatedAt: Date(timeIntervalSinceReferenceDate: 4_000))
        let applied = try await store.updateEntry(replay)
        #expect(!applied)

        let stored = try await store.entry(id: "entry-1")
        #expect(stored?.activityText == "Coding")
        let rows = try await store.outboxRows()
        #expect(rows.count == 1)
        #expect(rows.first?.op == "create")
    }

    @Test("newer updateEntry updates text, notes, categories, and enqueues an update row")
    func newerEntryUpdateApplies() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory())
        try await store.createCategory(makeCategory(id: "cat-2", name: "Health"))
        _ = try await store.createEntry(makeEntry(updatedAt: Date(timeIntervalSinceReferenceDate: 4_000)))
        try? await Task.sleep(nanoseconds: 20_000_000)

        let newer = TimeEntry(
            id: "entry-1",
            activityText: "Deep work",
            startedAt: Date(timeIntervalSinceReferenceDate: 2_500),
            endedAt: Date(timeIntervalSinceReferenceDate: 3_100),
            durationSeconds: 600,
            categoryIDs: ["cat-2"],
            notes: "updated",
            updatedAt: Date(timeIntervalSinceReferenceDate: 5_000)
        )
        let applied = try await store.updateEntry(newer)
        #expect(applied)

        let stored = try await store.entry(id: "entry-1")
        #expect(stored?.activityText == "Deep work")
        #expect(stored?.notes == "updated")
        #expect(stored?.categoryIDs == ["cat-2"])

        let rows = try await store.outboxRows()
        // Two category creates + entry create + entry update.
        #expect(rows.filter { $0.resource == "entry" }.count == 2)
        let updateRow = try #require(rows.last)
        #expect(updateRow.op == "update")
        #expect(updateRow.resource == "entry")
        #expect(updateRow.recordID == "entry-1")
    }

    @Test("editing one entry never changes another entry (per-entry isolation)")
    func entryEditIsIsolated() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory())
        _ = try await store.createEntry(makeEntry(id: "entry-1", activityText: "Gym", categoryIDs: ["cat-1"]))
        _ = try await store.createEntry(makeEntry(id: "entry-2", activityText: "Gym", categoryIDs: ["cat-1"], updatedAt: Date(timeIntervalSinceReferenceDate: 3_500)))

        var edited = try #require(try await store.entry(id: "entry-1"))
        edited.activityText = "GYM"
        edited.categoryIDs = []
        edited.notes = "changed"
        edited.updatedAt = Date(timeIntervalSinceReferenceDate: 9_000)
        _ = try await store.updateEntry(edited)

        let other = try await store.entry(id: "entry-2")
        #expect(other?.activityText == "Gym")
        #expect(other?.categoryIDs == ["cat-1"])
        #expect(other?.notes.isEmpty == true)
    }

    @Test("updateEntry on a missing entry returns false")
    func updateMissingEntry() async throws {
        let store = try makeStore()
        let applied = try await store.updateEntry(makeEntry())
        #expect(!applied)
    }

    // MARK: - Entry deletion

    @Test("deleteEntry removes the row and enqueues a delete outbox row")
    func deleteEntryEnqueuesDeleteOutbox() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry())
        try? await Task.sleep(nanoseconds: 20_000_000)
        try await store.deleteEntry(id: "entry-1")

        #expect(try await store.entry(id: "entry-1") == nil)
        let rows = try await store.outboxRows()
        // Entry create + entry delete.
        #expect(rows.count == 2)
        let deleteRow = try #require(rows.first { $0.op == "delete" })
        #expect(deleteRow.resource == "entry")
        #expect(deleteRow.recordID == "entry-1")
        #expect(deleteRow.op == "delete")
        #expect(deleteRow.payload == nil)
    }

    // MARK: - Source-free entries

    @Test("entries round-trip all supported values through entry(id:)")
    func entriesRoundTripSupportedValues() async throws {
        let store = try makeStore()
        let entry = makeEntry(notes: "evening session", categoryIDs: [])
        _ = try await store.createEntry(entry)

        let fetched = try await store.entry(id: entry.id)
        #expect(fetched == entry)
        #expect(fetched?.activityText == "Coding")
        #expect(fetched?.notes == "evening session")
        #expect(fetched?.durationSeconds == 600)
    }

    @Test("entries with distinct ids are independent (no external-reference dedup)")
    func distinctIDsAreIndependent() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry(id: "entry-1"))
        _ = try await store.createEntry(makeEntry(id: "entry-2"))

        #expect(try await store.entries().count == 2)
        // Independence means two distinct decodable entries — not the
        // absence of a key substring (entry text itself may contain it).
        let decoded = try await store.outboxRows()
            .filter { $0.resource == "entry" }
            .map { try JSONDecoder().decode(TimeEntry.self, from: Data(try #require($0.payload).utf8)) }
        #expect(Set(decoded.map(\.id)) == ["entry-1", "entry-2"])
    }

    @Test("same-id replay returns the existing entry without duplicating")
    func sameIDReplayIsIdempotent() async throws {
        let store = try makeStore()
        let entry = makeEntry()
        _ = try await store.createEntry(entry)
        let outcome = try await store.createEntry(entry)

        guard case .created = outcome else {
            Issue.record("expected created outcome, got \(outcome)")
            return
        }
        #expect(try await store.entries().count == 1)
        // A replay enqueues no second create row: no duplicate push.
        // (Entry-scoped, so stricter than the global one-row check in
        // createEntryIsIdempotent.)
        #expect(try await store.outboxRows().filter { $0.resource == "entry" && $0.op == "create" }.count == 1)
    }

    // MARK: - Recents (timer-capture-experience D5)

    @Test("recents groups by exact text, newest started_at wins per group")
    func recentsGroupNewestWins() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory())
        _ = try await store.createEntry(makeEntry(id: "e1", activityText: "Gym", categoryIDs: ["cat-1"]))
        _ = try await store.createEntry(makeEntry(id: "e2", activityText: "Gym", startedAt: Date(timeIntervalSinceReferenceDate: 2_400), updatedAt: Date(timeIntervalSinceReferenceDate: 3_100)))

        let recents = try await store.recents()
        #expect(recents.count == 1)
        #expect(recents.first?.activityText == "Gym")
        #expect(recents.first?.startedAt == Date(timeIntervalSinceReferenceDate: 2_500))
        #expect(recents.first?.categoryIDs == ["cat-1"])
    }

    @Test("recents identity is case-sensitive (Gym and GYM are distinct chips)")
    func recentsAreCaseSensitive() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry(id: "e1", activityText: "Gym"))
        _ = try await store.createEntry(makeEntry(id: "e2", activityText: "GYM", updatedAt: Date(timeIntervalSinceReferenceDate: 3_100)))

        let recents = try await store.recents()
        #expect(recents.map(\.activityText) == ["GYM", "Gym"])
    }

    @Test("recents orders groups by their newest entry DESC and caps at limit")
    func recentsOrderAndCap() async throws {
        let store = try makeStore()
        let base = Date(timeIntervalSinceReferenceDate: 1_000)
        for index in 0..<8 {
            _ = try await store.createEntry(makeEntry(
                id: "e\(index)",
                activityText: "Text\(index)",
                startedAt: base.addingTimeInterval(Double(index))
            ))
        }

        let recents = try await store.recents(limit: 6)
        #expect(recents.count == 6)
        #expect(recents.map(\.activityText) == (2...7).reversed().map { "Text\($0)" })
        #expect(recents.first?.activityText == "Text7")
        #expect(recents.last?.activityText == "Text2")
    }

    @Test("recents is empty with no committed entries")
    func recentsEmpty() async throws {
        let store = try makeStore()
        #expect(try await store.recents().isEmpty)
    }

    @Test("allActivityNames returns every name newest-first, uncapped")
    func allActivityNamesUncapped() async throws {
        let store = try makeStore()
        let base = Date(timeIntervalSinceReferenceDate: 1_000)
        for index in 0..<8 {
            _ = try await store.createEntry(makeEntry(
                id: "e\(index)",
                activityText: "Text\(index)",
                startedAt: base.addingTimeInterval(Double(index))
            ))
        }

        let names = try await store.allActivityNames()
        #expect(names.count == 8)
        #expect(names.map(\.activityText) == (0...7).reversed().map { "Text\($0)" })

        // Dedupe: repeated exact texts collapse to one row carrying the
        // newest occurrence's startedAt and categoryIDs; case variants stay
        // distinct (mirroring the recents contract).
        _ = try await store.createCategory(makeCategory())
        _ = try await store.createEntry(makeEntry(
            id: "old-gym", activityText: "Gym",
            startedAt: base.addingTimeInterval(-100),
            categoryIDs: ["cat-1"]
        ))
        _ = try await store.createEntry(makeEntry(
            id: "new-gym", activityText: "Gym",
            startedAt: base.addingTimeInterval(1_100)
        ))
        _ = try await store.createEntry(makeEntry(
            id: "case-gym", activityText: "GYM",
            startedAt: base.addingTimeInterval(1_200)
        ))
        let deduped = try await store.allActivityNames()
        #expect(deduped.map(\.activityText).prefix(3) == ["GYM", "Gym", "Text7"])
        #expect(deduped.count == 10)
        let gym = try #require(deduped.first { $0.activityText == "Gym" })
        #expect(gym.startedAt == base.addingTimeInterval(1_100))
        #expect(gym.categoryIDs.isEmpty)
    }

    // MARK: - Timer draft (remove-activities-layer D3/D4)

    @Test("saveTimerDraft persists trimmed text and ordered categories")
    func saveTimerDraftPersists() async throws {
        let store = try makeStore()
        try await store.saveTimerDraft(
            activityText: "  Gym  ",
            categoryIDs: ["b", "a", "b"],
            startedAt: Date(timeIntervalSinceReferenceDate: 5_000)
        )
        let draft = try await store.timerDraft()
        #expect(draft?.activityText == "Gym")
        #expect(draft?.categoryIDs == ["b", "a"])
        #expect(draft?.startedAt == Date(timeIntervalSinceReferenceDate: 5_000))
        #expect(draft?.status == "running")
    }

    @Test("timer draft survives a simulated relaunch at the same database URL")
    func timerDraftSurvivesRelaunch() async throws {
        let url = temporaryStoreURL()
        let startedAt = Date(timeIntervalSinceReferenceDate: 5_000)

        let store1 = try LocalStore(url: url)
        try await store1.saveTimerDraft(activityText: "Coding", categoryIDs: ["cat-1"], startedAt: startedAt)

        let store2 = try LocalStore(url: url)
        let draft = try await store2.timerDraft()
        #expect(draft?.activityText == "Coding")
        #expect(draft?.categoryIDs == ["cat-1"])
        #expect(draft?.startedAt == startedAt)
        #expect(draft?.status == "running")

        try await store2.clearTimerDraft()

        let store3 = try LocalStore(url: url)
        #expect(try await store3.timerDraft() == nil)
    }

    @Test("updateTimerDraftCategoryIDs rewrites only the snapshot")
    func updateTimerDraftCategoryIDsIsSnapshotOnly() async throws {
        let store = try makeStore()
        try await store.saveTimerDraft(activityText: "Gym", categoryIDs: ["a"], startedAt: Date())
        try await store.updateTimerDraftCategoryIDs(["b", "a"])
        let draft = try await store.timerDraft()
        #expect(draft?.categoryIDs == ["b", "a"])
        #expect(draft?.activityText == "Gym")
    }

    @Test("updateTimerDraftCategoryIDs is a no-op with no draft")
    func updateDraftWithoutDraftIsNoOp() async throws {
        let store = try makeStore()
        try await store.updateTimerDraftCategoryIDs(["a"])
        #expect(try await store.timerDraft() == nil)
    }

    @Test("saveTimerDraft persists the notes snapshot")
    func saveTimerDraftPersistsNotes() async throws {
        let store = try makeStore()
        try await store.saveTimerDraft(
            activityText: "Gym",
            categoryIDs: ["a"],
            startedAt: Date(timeIntervalSinceReferenceDate: 5_000),
            notes: "sore legs\nstretch"
        )
        let draft = try await store.timerDraft()
        #expect(draft?.notes == "sore legs\nstretch")
        #expect(draft?.activityText == "Gym")
    }

    @Test("updateTimerDraftNotes rewrites only the snapshot")
    func updateTimerDraftNotesIsSnapshotOnly() async throws {
        let store = try makeStore()
        let startedAt = Date(timeIntervalSinceReferenceDate: 5_000)
        try await store.saveTimerDraft(activityText: "Gym", categoryIDs: ["a"], startedAt: startedAt, notes: "old")
        try await store.updateTimerDraftNotes("new\nnotes")
        let draft = try await store.timerDraft()
        #expect(draft?.notes == "new\nnotes")
        #expect(draft?.activityText == "Gym")
        #expect(draft?.categoryIDs == ["a"])
        #expect(draft?.startedAt == startedAt)
    }

    @Test("updateTimerDraftNotes is a no-op with no draft")
    func updateNotesWithoutDraftIsNoOp() async throws {
        let store = try makeStore()
        try await store.updateTimerDraftNotes("x")
        #expect(try await store.timerDraft() == nil)
    }

    @Test("updateTimerDraftStartedAt rewrites only the start field")
    func updateTimerDraftStartedAtIsSnapshotOnly() async throws {
        let store = try makeStore()
        let startedAt = Date(timeIntervalSinceReferenceDate: 5_000)
        try await store.saveTimerDraft(activityText: "Gym", categoryIDs: ["a"], startedAt: startedAt, notes: "keep")
        let backdated = Date(timeIntervalSinceReferenceDate: 4_000)
        try await store.updateTimerDraftStartedAt(backdated)
        let draft = try await store.timerDraft()
        #expect(draft?.startedAt == backdated)
        #expect(draft?.activityText == "Gym")
        #expect(draft?.categoryIDs == ["a"])
        #expect(draft?.notes == "keep")
        // The draft is never synced — Stop enqueues the single entry create.
        #expect(try await store.outboxRows().isEmpty)
    }

    @Test("updateTimerDraftStartedAt is a no-op with no draft")
    func updateStartedAtWithoutDraftIsNoOp() async throws {
        let store = try makeStore()
        try await store.updateTimerDraftStartedAt(Date())
        #expect(try await store.timerDraft() == nil)
    }

    @Test("open forward-heals a pre-notes timer_state table")
    func openHealsPreNotesTimerState() async throws {
        // Simulate an install migrated before the notes column shipped:
        // regress the table to the old shape inside the store's own file
        // (raw GRDB here is a legacy-schema fixture only — app mutation
        // paths stay behind the LocalStore chokepoint), reopen, and verify
        // the heal converges it to the new shape. Without the heal every
        // timer write throws "no such column" and Start never persists.
        let url = temporaryStoreURL()
        _ = try LocalStore(url: url, userID: "u1")
        try regressTimerStateToPreNotesShape(at: url)
        let store = try LocalStore(url: url, userID: "u1")
        try await store.saveTimerDraft(
            activityText: "Gym",
            categoryIDs: [],
            startedAt: Date(timeIntervalSinceReferenceDate: 5_000),
            notes: "healed"
        )
        let draft = try await store.timerDraft()
        #expect(draft?.notes == "healed")
        #expect(draft?.activityText == "Gym")
    }

    @Test("open drops the retired provenance residue and keeps entries working")
    func openHealsLegacyProvenanceResidue() async throws {
        // Simulate an install migrated before the provenance removal:
        // regress the table to the old shape inside the store's own file
        // (raw GRDB here is a legacy-schema fixture only — app mutation
        // paths stay behind the LocalStore chokepoint), reopen, and verify
        // the heal converges it to the fresh-install shape. Without the
        // heal, upgraded and fresh installs diverge permanently.
        let url = temporaryStoreURL()
        let seeded = try LocalStore(url: url, userID: "u1")
        try await seeded.createCategory(makeCategory())
        _ = try await seeded.createEntry(makeEntry(categoryIDs: ["cat-1"]))
        try regressEntriesToLegacyProvenanceShape(at: url)
        _ = try LocalStore(url: url, userID: "u1")

        let columns = try entryColumnNames(at: url)
        #expect(!columns.contains("source"))
        #expect(!columns.contains("source_ref"))
        let indexes = try entrySourceIndexNames(at: url)
        #expect(indexes.isEmpty)

        // Entries (and their category links) written before and after the
        // heal keep working: dropping a parent column must not shred the
        // cascading join rows.
        let reopened = try LocalStore(url: url, userID: "u1")
        let entries = try await reopened.entries()
        #expect(entries.count == 1)
        #expect(entries.first?.activityText == "Coding")
        #expect(entries.first?.categoryIDs == ["cat-1"])
        _ = try await reopened.createEntry(makeEntry(id: "entry-2"))
        #expect(try await reopened.entries().count == 2)
    }

    @Test("clearTimerDraft clears the singleton")
    func clearTimerDraft() async throws {
        let store = try makeStore()
        try await store.saveTimerDraft(activityText: "Gym", categoryIDs: [], startedAt: Date())
        try await store.clearTimerDraft()
        #expect(try await store.timerDraft() == nil)
    }

    // MARK: - Erase

    @Test("eraseAll deletes the account file and unbinds the store")
    func eraseAllWipesEverything() async throws {
        let base = temporaryBaseDirectory()
        let store = try makeStore(userID: "u1", base: base)
        try await store.createCategory(makeCategory())
        _ = try await store.createEntry(makeEntry())
        try await store.saveTimerDraft(activityText: "Coding", categoryIDs: [], startedAt: Date())
        try await store.setLastSyncedAt(resource: "entry", date: Date())
        try await store.undoBufferEnter(payload: Data("snapshot".utf8), deletedAt: Date())

        try await store.eraseAll()

        // The file is gone and the store is unbound: every operation is
        // refused until the next sign-in (account-bound-store spec).
        #expect(!FileManager.default.fileExists(atPath: temporaryStoreURL(userID: "u1", base: base).path))
        await #expect(throws: LocalStore.LocalStoreError.notBound) {
            try await store.categories()
        }
        await #expect(throws: LocalStore.LocalStoreError.notBound) {
            try await store.outboxRows()
        }
    }

    // MARK: - Sync state

    @Test("lastSyncedAt stores and advances per resource")
    func syncStateAdvancesCursor() async throws {
        let store = try makeStore()
        let initial = try await store.lastSyncedAt(resource: "entry")
        #expect(initial == nil)

        let first = Date(timeIntervalSinceReferenceDate: 10_000)
        let second = Date(timeIntervalSinceReferenceDate: 20_000)
        try await store.setLastSyncedAt(resource: "entry", date: first)
        let readBack = try await store.lastSyncedAt(resource: "entry")
        #expect(readBack == first)

        try await store.setLastSyncedAt(resource: "entry", date: secondOf(first, second))
        let advanced = try await store.lastSyncedAt(resource: "entry")
        #expect(advanced == second)

        let otherResource = try await store.lastSyncedAt(resource: "category")
        #expect(otherResource == nil)
    }

    @Test("rebaselineEntryCursorIfNeeded clears the entry cursor once and flags")
    func rebaselineEntryCursorRunsOnce() async throws {
        let store = try makeStore()
        let cursor = Date(timeIntervalSinceReferenceDate: 10_000)
        try await store.setLastSyncedAt(resource: "entry", date: cursor)
        try await store.setLastSyncedAt(resource: "deletions", date: cursor)

        #expect(try await store.rebaselineEntryCursorIfNeeded() == true)
        #expect(try await store.lastSyncedAt(resource: "entry") == nil)
        #expect(try await store.lastSyncedAt(resource: "deletions") == cursor)

        #expect(try await store.rebaselineEntryCursorIfNeeded() == false)
        #expect(try await store.lastSyncedAt(resource: "entry") == nil)
    }

    @Test("rebaselineEntryCursorIfNeeded flags a cursor-less file without error")
    func rebaselineWithoutCursorStillFlags() async throws {
        let store = try makeStore()

        #expect(try await store.rebaselineEntryCursorIfNeeded() == true)
        #expect(try await store.rebaselineEntryCursorIfNeeded() == false)
    }

    private func secondOf(_ first: Date, _ second: Date) -> Date { second }

    // MARK: - Outbox ordering

    @Test("outboxRows returns oldest first")
    func outboxRowsAreOldestFirst() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry(id: "e-a", activityText: "Alpha"))
        try? await Task.sleep(nanoseconds: 20_000_000)
        _ = try await store.createEntry(makeEntry(id: "e-b", activityText: "Beta"))
        try? await Task.sleep(nanoseconds: 20_000_000)
        _ = try await store.createEntry(makeEntry(id: "e-c", activityText: "Gamma"))

        let rows = try await store.outboxRows()
        #expect(rows.map(\.recordID) == ["e-a", "e-b", "e-c"])
        #expect(rows[0].createdAt <= rows[1].createdAt)
        #expect(rows[1].createdAt <= rows[2].createdAt)
    }

    // MARK: - Deletion tombstones (cross-device-delete-propagation)

    @Test("entry tombstone removes the row (joins cascade) and drops its pending create/update rows")
    func entryTombstoneDropsPendingRows() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory())
        _ = try await store.createEntry(makeEntry(categoryIDs: ["cat-1"]))
        try? await Task.sleep(nanoseconds: 20_000_000)
        var bumped = makeEntry(categoryIDs: ["cat-1"])
        bumped.updatedAt = Date(timeIntervalSinceReferenceDate: 5_000)
        _ = try await store.updateEntry(bumped)

        try await store.applyDeletionTombstone(
            Deletion(resource: "entry", recordID: "entry-1", deletedAt: Date(timeIntervalSinceReferenceDate: 9_000))
        )

        #expect(try await store.entry(id: "entry-1") == nil)
        // The category's create row survives; only the entry's rows were dropped.
        let rows = try await store.outboxRows()
        #expect(rows.count == 1)
        #expect(rows.first?.resource == "category")
    }

    @Test("category tombstone removes joins and the row while entries survive untagged")
    func categoryTombstoneRemovesJoinsOnly() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory())
        _ = try await store.createEntry(makeEntry(categoryIDs: ["cat-1"]))

        try await store.applyDeletionTombstone(
            Deletion(resource: "category", recordID: "cat-1", deletedAt: Date(timeIntervalSinceReferenceDate: 9_000))
        )

        #expect(try await store.category(id: "cat-1") == nil)
        let stored = try await store.entry(id: "entry-1")
        #expect(stored != nil)
        #expect(stored?.activityText == "Coding")
        #expect(stored?.categoryIDs.isEmpty == true)
        // The entry's create row is untouched.
        let rows = try await store.outboxRows()
        #expect(rows.count == 1)
        #expect(rows.first?.resource == "entry")
        #expect(rows.first?.recordID == "entry-1")
    }

    @Test("a pending DELETE outbox row survives tombstone application")
    func tombstoneKeepsPendingDeleteRow() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry())
        try? await Task.sleep(nanoseconds: 20_000_000)
        try await store.deleteEntry(id: "entry-1")
        try await store.applyDeletionTombstone(
            Deletion(resource: "entry", recordID: "entry-1", deletedAt: Date(timeIntervalSinceReferenceDate: 9_000))
        )

        let rows = try await store.outboxRows()
        #expect(rows.contains { $0.resource == "entry" && $0.recordID == "entry-1" && $0.op == "delete" })
        #expect(rows.count == 1)
        #expect(rows.first?.op == "delete")
    }

    @Test("a clean local row newer than the tombstone is kept (R1)")
    func staleTombstoneKeepsCleanNewerRow() async throws {
        let store = try makeStore()
        let recreated = makeEntry(updatedAt: Date(timeIntervalSinceReferenceDate: 8_000))
        try await store.mergeEntry(recreated)

        try await store.applyDeletionTombstone(
            Deletion(resource: "entry", recordID: "entry-1", deletedAt: Date(timeIntervalSinceReferenceDate: 5_000))
        )

        #expect(try await store.entry(id: "entry-1") == recreated)
        #expect(try await store.outboxRows().isEmpty)
    }

    @Test("a dirty row older than the tombstone is still deleted and its pending rows dropped")
    func tombstoneDeletesDirtyRow() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry(updatedAt: Date(timeIntervalSinceReferenceDate: 8_000)))
        try? await Task.sleep(nanoseconds: 20_000_000)
        var bumped = makeEntry()
        bumped.updatedAt = Date(timeIntervalSinceReferenceDate: 9_000)
        _ = try await store.updateEntry(bumped)

        try await store.applyDeletionTombstone(
            Deletion(resource: "entry", recordID: "entry-1", deletedAt: Date(timeIntervalSinceReferenceDate: 7_000))
        )

        #expect(try await store.entry(id: "entry-1") == nil)
        #expect(try await store.outboxRows().isEmpty)
    }

    @Test("an activity tombstone is a no-op (the resource no longer exists)")
    func activityTombstoneIsNoOp() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry())

        try await store.applyDeletionTombstone(
            Deletion(resource: "activity", recordID: "ghost", deletedAt: Date(timeIntervalSinceReferenceDate: 9_000))
        )

        #expect(try await store.entry(id: "entry-1") != nil)
        let rows = try await store.outboxRows()
        #expect(rows.count == 1)
    }

    @Test("a tombstone for an unknown id is a no-op")
    func unknownIDTombstoneIsNoOp() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry())

        try await store.applyDeletionTombstone(
            Deletion(resource: "category", recordID: "unknown", deletedAt: Date(timeIntervalSinceReferenceDate: 9_000))
        )

        #expect(try await store.entry(id: "entry-1") != nil)
        let rows = try await store.outboxRows()
        #expect(rows.count == 1)
    }

    // MARK: - Merge (prune-unknown-category, D7)

    @Test("mergeEntry prunes unknown category ids and keeps the remainder")
    func mergeEntryPrunesUnknownCategories() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory())
        let serverEntry = makeEntry(categoryIDs: ["cat-1", "server-only"])
        try await store.mergeEntry(serverEntry)

        let stored = try await store.entry(id: "entry-1")
        #expect(stored?.activityText == "Coding")
        #expect(stored?.categoryIDs == ["cat-1"])
        // mergeEntry enqueues nothing; only the seeded category create remains.
        #expect(!(try await store.outboxRows()).contains { $0.resource == "entry" })
    }
}

@Suite("LocalStore Starter Seeding")
struct LocalStoreSeedingTests {

    private let enNames = [
        "Work", "Hobby", "Sport", "Education", "Relax", "Sleep", "Entertainment", "Food",
    ]
    private let ruNames = [
        "Работа", "Хобби", "Спорт", "Образование", "Отдых", "Сон", "Развлечения", "Еда",
    ]
    private let deNames = [
        "Arbeit", "Hobby", "Sport", "Bildung", "Entspannung", "Schlaf", "Unterhaltung", "Essen",
    ]
    private let elNames = [
        "Εργασία", "Χόμπι", "Αθλητισμός", "Εκπαίδευση", "Χαλάρωση", "Ύπνος", "Ψυχαγωγία", "Φαγητό",
    ]
    private let frNames = [
        "Travail", "Loisirs", "Sport", "Études", "Détente", "Sommeil", "Divertissement", "Alimentation",
    ]
    private let koNames = [
        "업무", "취미", "운동", "학습", "휴식", "수면", "여가", "음식",
    ]
    private let nlNames = [
        "Werk", "Hobby", "Sport", "Opleiding", "Ontspanning", "Slaap", "Amusement", "Eten",
    ]
    private let seedIcons = [
        "briefcase", "paintbrush", "figure.run", "book",
        "cup.and.saucer", "bed.double", "tv", "fork.knife",
    ]

    private func temporaryStoreURL() -> URL {
        temporaryStoreURL(userID: "u1")
    }

    /// A throwaway base directory so per-account-file tests can assert on
    /// real file presence/absence without touching other tests' files.
    private func temporaryBaseDirectory() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
    }

    private func temporaryStoreURL(userID: String, base: URL? = nil) -> URL {
        (base ?? URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString))
            .appendingPathComponent(LocalStore.databaseFileName(userID: userID))
    }

    private func makeStore(
        userID: String? = "u1",
        base: URL? = nil
    ) throws -> LocalStore {
        try LocalStore(url: temporaryStoreURL(userID: userID ?? "u1", base: base), userID: userID)
    }

    @Test("seeding creates exactly eight localized categories with their icons and outbox rows")
    func seedsEightCategories() async throws {
        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: enNames, now: Date(timeIntervalSinceReferenceDate: 5_000))

        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome")
            return
        }
        #expect(seeded.count == 8)
        #expect(seeded.map(\.name) == enNames)
        #expect(seeded.map(\.icon) == seedIcons)
        #expect(seeded.allSatisfy { $0.createdAt == Date(timeIntervalSinceReferenceDate: 5_000) })

        let stored = try await store.categories()
        #expect(stored.count == 8)
        #expect(stored.map(\.name).sorted() == enNames.sorted())

        let rows = try await store.outboxRows()
        #expect(rows.count == 8)
        #expect(rows.allSatisfy { $0.resource == "category" && $0.op == "create" })
        #expect(try await store.categoryStartersSeeded())
    }

    @Test("seeding in Russian materializes Russian names")
    func seedsLocalizedRussian() async throws {
        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: ruNames)

        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == ruNames)
        #expect(seeded.map(\.icon) == seedIcons)
    }

    @Test("seeding in German materializes German names")
    func seedsLocalizedGerman() async throws {
        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: deNames)

        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == deNames)
        #expect(seeded.map(\.icon) == seedIcons)
    }

    @Test("seeding in German resolves the de bundle seed keys")
    func seedsGermanBundleKeys() async throws {
        let path = try #require(
            Bundle.main.path(forResource: "de", ofType: "lproj"),
            "Missing de.lproj in main bundle"
        )
        let bundle = try #require(Bundle(path: path))
        let seedKeys = [
            L10n.categorySeedWork,
            .categorySeedHobby,
            .categorySeedSport,
            .categorySeedEducation,
            .categorySeedRelax,
            .categorySeedSleep,
            .categorySeedEntertainment,
            .categorySeedFood,
        ].map(\.rawValue)
        let resolved = seedKeys.map { NSLocalizedString($0, bundle: bundle, comment: "") }
        #expect(resolved == deNames)

        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: resolved)
        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == deNames)
    }

    @Test("a second seed attempt after German seeding keeps German names (language change renames nothing)")
    func germanSeedThenEnglishIsNoop() async throws {
        let store = try makeStore()
        _ = try await store.seedStarterCategoriesIfNeeded(names: deNames)
        let second = try await store.seedStarterCategoriesIfNeeded(names: enNames)

        #expect(second == .alreadySeeded)
        let stored = try await store.categories()
        #expect(stored.map(\.name).sorted() == deNames.sorted())
    }

    @Test("seeding in French materializes French names")
    func seedsLocalizedFrench() async throws {
        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: frNames)

        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == frNames)
        #expect(seeded.map(\.icon) == seedIcons)
    }

    @Test("seeding in Korean materializes Korean names")
    func seedsLocalizedKorean() async throws {
        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: koNames)

        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == koNames)
        #expect(seeded.map(\.icon) == seedIcons)
    }

    @Test("seeding in French resolves the fr bundle seed keys")
    func seedsFrenchBundleKeys() async throws {
        let path = try #require(
            Bundle.main.path(forResource: "fr", ofType: "lproj"),
            "Missing fr.lproj in main bundle"
        )
        let bundle = try #require(Bundle(path: path))
        let seedKeys = [
            L10n.categorySeedWork,
            .categorySeedHobby,
            .categorySeedSport,
            .categorySeedEducation,
            .categorySeedRelax,
            .categorySeedSleep,
            .categorySeedEntertainment,
            .categorySeedFood,
        ].map(\.rawValue)
        let resolved = seedKeys.map { NSLocalizedString($0, bundle: bundle, comment: "") }
        #expect(resolved == frNames)

        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: resolved)
        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == frNames)
    }

    @Test("seeding in Korean resolves the ko bundle seed keys")
    func seedsKoreanBundleKeys() async throws {
        let path = try #require(
            Bundle.main.path(forResource: "ko", ofType: "lproj"),
            "Missing ko.lproj in main bundle"
        )
        let bundle = try #require(Bundle(path: path))
        let seedKeys = [
            L10n.categorySeedWork,
            .categorySeedHobby,
            .categorySeedSport,
            .categorySeedEducation,
            .categorySeedRelax,
            .categorySeedSleep,
            .categorySeedEntertainment,
            .categorySeedFood,
        ].map(\.rawValue)
        let resolved = seedKeys.map { NSLocalizedString($0, bundle: bundle, comment: "") }
        #expect(resolved == koNames)

        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: resolved)
        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == koNames)
    }

    @Test("a second seed attempt after French seeding keeps French names (language change renames nothing)")
    func frenchSeedThenEnglishIsNoop() async throws {
        let store = try makeStore()
        _ = try await store.seedStarterCategoriesIfNeeded(names: frNames)
        let second = try await store.seedStarterCategoriesIfNeeded(names: enNames)

        #expect(second == .alreadySeeded)
        let stored = try await store.categories()
        #expect(stored.map(\.name).sorted() == frNames.sorted())
    }

    @Test("a second seed attempt after Korean seeding keeps Korean names (language change renames nothing)")
    func koreanSeedThenEnglishIsNoop() async throws {
        let store = try makeStore()
        _ = try await store.seedStarterCategoriesIfNeeded(names: koNames)
        let second = try await store.seedStarterCategoriesIfNeeded(names: enNames)

        #expect(second == .alreadySeeded)
        let stored = try await store.categories()
        #expect(stored.map(\.name).sorted() == koNames.sorted())
    }

    @Test("seeding in Dutch materializes Dutch names")
    func seedsLocalizedDutch() async throws {
        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: nlNames)

        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == nlNames)
        #expect(seeded.map(\.icon) == seedIcons)
    }

    @Test("seeding in Dutch resolves the nl bundle seed keys")
    func seedsDutchBundleKeys() async throws {
        let path = try #require(
            Bundle.main.path(forResource: "nl", ofType: "lproj"),
            "Missing nl.lproj in main bundle"
        )
        let bundle = try #require(Bundle(path: path))
        let seedKeys = [
            L10n.categorySeedWork,
            .categorySeedHobby,
            .categorySeedSport,
            .categorySeedEducation,
            .categorySeedRelax,
            .categorySeedSleep,
            .categorySeedEntertainment,
            .categorySeedFood,
        ].map(\.rawValue)
        let resolved = seedKeys.map { NSLocalizedString($0, bundle: bundle, comment: "") }
        #expect(resolved == nlNames)

        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: resolved)
        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == nlNames)
    }

    @Test("a second seed attempt after Dutch seeding keeps Dutch names (language change renames nothing)")
    func dutchSeedThenEnglishIsNoop() async throws {
        let store = try makeStore()
        _ = try await store.seedStarterCategoriesIfNeeded(names: nlNames)
        let second = try await store.seedStarterCategoriesIfNeeded(names: enNames)

        #expect(second == .alreadySeeded)
        let stored = try await store.categories()
        #expect(stored.map(\.name).sorted() == nlNames.sorted())
    }

    @Test("seeding in Greek materializes Greek names")
    func seedsLocalizedGreek() async throws {
        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: elNames)

        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == elNames)
        #expect(seeded.map(\.icon) == seedIcons)
    }

    @Test("seeding in Greek resolves the el bundle seed keys")
    func seedsGreekBundleKeys() async throws {
        let path = try #require(
            Bundle.main.path(forResource: "el", ofType: "lproj"),
            "Missing el.lproj in main bundle"
        )
        let bundle = try #require(Bundle(path: path))
        let seedKeys = [
            L10n.categorySeedWork,
            .categorySeedHobby,
            .categorySeedSport,
            .categorySeedEducation,
            .categorySeedRelax,
            .categorySeedSleep,
            .categorySeedEntertainment,
            .categorySeedFood,
        ].map(\.rawValue)
        let resolved = seedKeys.map { NSLocalizedString($0, bundle: bundle, comment: "") }
        #expect(resolved == elNames)

        let store = try makeStore()
        let result = try await store.seedStarterCategoriesIfNeeded(names: resolved)
        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == elNames)
    }

    @Test("a second seed attempt after Greek seeding keeps Greek names (language change renames nothing)")
    func greekSeedThenEnglishIsNoop() async throws {
        let store = try makeStore()
        _ = try await store.seedStarterCategoriesIfNeeded(names: elNames)
        let second = try await store.seedStarterCategoriesIfNeeded(names: enNames)

        #expect(second == .alreadySeeded)
        let stored = try await store.categories()
        #expect(stored.map(\.name).sorted() == elNames.sorted())
    }

    @Test("a second seed attempt is a no-op (retry idempotency)")
    func retryDoesNotDuplicate() async throws {
        let store = try makeStore()
        _ = try await store.seedStarterCategoriesIfNeeded(names: enNames)
        let second = try await store.seedStarterCategoriesIfNeeded(names: enNames)

        #expect(second == .alreadySeeded)
        let stored = try await store.categories()
        #expect(stored.count == 8)
        let rows = try await store.outboxRows()
        #expect(rows.count == 8)
    }

    @Test("deleting every starter category does not re-seed")
    func noReseedAfterDeletion() async throws {
        let store = try makeStore()
        _ = try await store.seedStarterCategoriesIfNeeded(names: enNames)
        let seeded = try await store.categories()

        for category in seeded {
            try await store.deleteCategory(id: category.id)
        }
        #expect(try await store.categories().isEmpty)

        let retry = try await store.seedStarterCategoriesIfNeeded(names: enNames)
        #expect(retry == .alreadySeeded)
        #expect(try await store.categories().isEmpty)
    }

    @Test("eraseAll clears the seed marker so a new dataset seeds again")
    func reseedsAfterErase() async throws {
        let base = temporaryBaseDirectory()
        let userID = "u1"
        var store = try makeStore(userID: userID, base: base)
        _ = try await store.seedStarterCategoriesIfNeeded(names: enNames)
        try await store.eraseAll()

        // The file is deleted, not row-wiped, and the store is unbound:
        // re-signing in creates a fresh file that seeds again
        // (account-bound-store spec).
        await #expect(throws: LocalStore.LocalStoreError.notBound) {
            try await store.categories()
        }

        store = try makeStore(userID: userID, base: base)
        let result = try await store.seedStarterCategoriesIfNeeded(names: ruNames)
        guard case let .seeded(seeded) = result else {
            Issue.record("expected reseed after erase")
            return
        }
        #expect(seeded.map(\.name) == ruNames)
    }

    @Test("seeding skips names already present instead of failing the whole set")
    func seedsSkipExistingNames() async throws {
        let store = try makeStore()
        // Relay-merged rows present without the marker (erase-then-sync shape).
        try await store.createCategory(
            Category(id: "server-sport", name: "Sport", icon: "figure.run")
        )

        let result = try await store.seedStarterCategoriesIfNeeded(names: enNames)

        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome")
            return
        }
        // Seven inserted; the present name kept its identity and got no new row.
        #expect(seeded.count == 7)
        #expect(seeded.allSatisfy { $0.name != "Sport" })
        #expect(try await store.category(id: "server-sport")?.name == "Sport")
        let stored = try await store.categories()
        #expect(stored.count == 8)
        let rows = try await store.outboxRows()
        #expect(rows.count == 8)
        #expect(try await store.categoryStartersSeeded())
    }

    @Test("seeded names persist as ordinary records and do not auto-rename")
    func seededNamesAreOrdinaryRecords() async throws {
        let store = try makeStore()
        let seededAt = Date(timeIntervalSinceReferenceDate: 10_000)
        _ = try await store.seedStarterCategoriesIfNeeded(names: enNames, now: seededAt)

        let stored = try await store.categories()
        #expect(stored.map(\.name).sorted() == enNames.sorted())
        // The records are editable ordinary categories.
        let first = try #require(stored.first)
        let outcome = try await store.updateCategory(
            id: first.id,
            draft: CategoryDraft(name: "Renamed", icon: .briefcase),
            now: seededAt.addingTimeInterval(1_000)
        )
        guard case let .saved(updated) = outcome else {
            Issue.record("expected saved, got \(outcome)")
            return
        }
        #expect(updated.name == "Renamed")
    }

    @Test("seeding requires exactly eight names")
    func seedingRequiresEightNames() async throws {
        let store = try makeStore()
        await #expect(throws: Error.self) {
            try await store.seedStarterCategoriesIfNeeded(names: ["Work"])
        }
        await #expect(throws: Error.self) {
            try await store.seedStarterCategoriesIfNeeded(names: enNames.dropLast())
        }
        #expect(try await store.categories().isEmpty)
        #expect(!(try await store.categoryStartersSeeded()))
    }

    // MARK: - Pre-Food seven-starter upgrade boundary
    // (improve-category-defaults: no backfill into already-seeded files)

    /// The pre-Food starter names/icons, exactly as the previous seven-name
    /// seeding wrote them.
    private let legacyEnNames = [
        "Work", "Hobby", "Sport", "Education", "Relax", "Sleep", "Entertainment",
    ]
    private let legacyIcons = [
        "briefcase", "paintbrush", "figure.run", "book",
        "cup.and.saucer", "bed.double", "tv",
    ]
    private let legacyRuNames = [
        "Работа", "Хобби", "Спорт", "Образование", "Отдых", "Сон", "Развлечения",
    ]

    /// Writes the pre-Food seed marker directly, exactly as the previous
    /// seven-name seeding did — so reopen tests exercise the real upgrade
    /// boundary instead of the current eight-name seed path.
    /// Fixture-only: app mutation paths stay behind LocalStore.
    private func writeLegacySeedMarker(url: URL) throws {
        try DatabaseQueue(path: url.path).write { db in
            try db.execute(
                sql: "INSERT INTO local_metadata (key, value) VALUES (?, ?)",
                arguments: [LocalStore.categoryStartersSeededKey, "true"]
            )
        }
    }

    /// A pre-Food dataset: seven old starters plus the old marker.
    private func makeLegacyStore(
        names: [String]? = nil,
        icons: [String]? = nil,
        userID: String = "u1",
        base: URL? = nil
    ) async throws -> (LocalStore, URL) {
        let resolvedBase = base ?? temporaryBaseDirectory()
        let url = temporaryStoreURL(userID: userID, base: resolvedBase)
        let store = try LocalStore(url: url, userID: userID)
        for (index, name) in (names ?? legacyEnNames).enumerated() {
            // The struct overload inserts directly (as the old seed did);
            // `try` only surfaces file errors, never validation.
            try await store.createCategory(Category(
                id: "legacy-\(index)", name: name, icon: (icons ?? legacyIcons)[index]
            ))
        }
        try writeLegacySeedMarker(url: url)
        return (store, url)
    }

    @Test("a pre-Food seven-starter file with its old marker gains no Food on reopen")
    func legacySevenStarterFileGainsNoFood() async throws {
        let (_, url) = try await makeLegacyStore()

        let reopened = try LocalStore(url: url, userID: "u1")
        let result = try await reopened.seedStarterCategoriesIfNeeded(names: enNames)
        #expect(result == .alreadySeeded)

        let stored = try await reopened.categories()
        #expect(stored.count == 7)
        #expect(stored.map(\.name).sorted() == legacyEnNames.sorted())
        #expect(stored.map(\.icon).sorted() == legacyIcons.sorted())
        #expect(!stored.map(\.name).contains("Food"))
        #expect(try await reopened.outboxRows().count == 7)
    }

    @Test("a pre-Food file with an edited and a deleted starter keeps those edits on reopen")
    func legacySevenStarterFileKeepsEdits() async throws {
        let (store, url) = try await makeLegacyStore()
        // Rename Sport and delete Sleep before the upgrade reopen.
        let stored = try await store.categories()
        let sport = try #require(stored.first { $0.name == "Sport" })
        let sleep = try #require(stored.first { $0.name == "Sleep" })
        let renamed = try await store.updateCategory(
            id: sport.id,
            draft: CategoryDraft(name: "Gym", icon: .figureRun),
            now: Date()
        )
        guard case .saved = renamed else {
            Issue.record("expected rename to save")
            return
        }
        try await store.deleteCategory(id: sleep.id)

        let reopened = try LocalStore(url: url, userID: "u1")
        let result = try await reopened.seedStarterCategoriesIfNeeded(names: enNames)
        #expect(result == .alreadySeeded)
        let names = try await reopened.categories().map(\.name)
        #expect(names.sorted() == (legacyEnNames.filter { $0 != "Sport" && $0 != "Sleep" } + ["Gym"]).sorted())
        #expect(!names.contains("Food"))
    }

    @Test("a marker-less pre-Food file seeds only the missing Food by name-skip")
    func legacyMarkerlessFileSeedsOnlyMissingFood() async throws {
        // Marker lost (erase-then-sync shape): seven old rows, no marker.
        let base = temporaryBaseDirectory()
        let url = temporaryStoreURL(userID: "u1", base: base)
        let store = try LocalStore(url: url, userID: "u1")
        for (index, name) in legacyEnNames.enumerated() {
            try await store.createCategory(Category(
                id: "legacy-\(index)", name: name, icon: legacyIcons[index]
            ))
        }

        let reopened = try LocalStore(url: url, userID: "u1")
        let result = try await reopened.seedStarterCategoriesIfNeeded(names: enNames)
        guard case let .seeded(seeded) = result else {
            Issue.record("expected seeded outcome, got \(result)")
            return
        }
        // Collision skipping: only Food is new.
        #expect(seeded.map(\.name) == ["Food"])
        #expect(seeded.map(\.icon) == ["fork.knife"])
        #expect(try await reopened.categories().count == 8)
        #expect(try await reopened.categoryStartersSeeded())
    }

    @Test("a pre-Food file in another locale is not renamed or reseeded")
    func legacySevenStarterFileIgnoresLocaleSwitch() async throws {
        let (_, url) = try await makeLegacyStore(names: legacyRuNames)

        let reopened = try LocalStore(url: url, userID: "u1")
        let result = try await reopened.seedStarterCategoriesIfNeeded(names: enNames)
        #expect(result == .alreadySeeded)
        let stored = try await reopened.categories()
        #expect(stored.count == 7)
        #expect(stored.map(\.name).sorted() == legacyRuNames.sorted())
    }

    @Test("erasing a pre-Food file reseeds the eight-starter set")
    func legacyFileEraseReseedsToEight() async throws {
        let base = temporaryBaseDirectory()
        let (store, _) = try await makeLegacyStore(base: base)
        try await store.eraseAll()

        let fresh = try LocalStore(
            url: temporaryStoreURL(userID: "u1", base: base), userID: "u1"
        )
        let result = try await fresh.seedStarterCategoriesIfNeeded(names: enNames)
        guard case let .seeded(seeded) = result else {
            Issue.record("expected reseed after erase, got \(result)")
            return
        }
        #expect(seeded.map(\.name) == enNames)
        #expect(seeded.map(\.icon) == seedIcons)
    }

    @Test("a pre-Food file is isolated from a fresh account seeding eight")
    func legacyFileIsolatedFromFreshAccount() async throws {
        let base = temporaryBaseDirectory()
        let (_, legacyURL) = try await makeLegacyStore(userID: "user-a", base: base)
        let freshB = try LocalStore(
            url: temporaryStoreURL(userID: "user-b", base: base), userID: "user-b"
        )
        let result = try await freshB.seedStarterCategoriesIfNeeded(names: enNames)
        guard case .seeded = result else {
            Issue.record("expected fresh account to seed")
            return
        }
        #expect(try await freshB.categories().count == 8)

        let legacyA = try LocalStore(url: legacyURL, userID: "user-a")
        #expect(try await legacyA.categories().count == 7)
        #expect(!(try await legacyA.categories().map(\.name).contains("Food")))
    }
}

@Suite("LocalStore Category CRUD (category-management D1)")
struct LocalStoreCategoryMutationTests {

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "u1"))
    }

    private func makeStore() throws -> LocalStore {
        try LocalStore(url: temporaryStoreURL())
    }

    @Test("createCategory with a valid draft persists state plus outbox atomically")
    func createPersistsWithOutbox() async throws {
        let store = try makeStore()
        let now = Date(timeIntervalSinceReferenceDate: 5_000)
        let outcome = try await store.createCategory(
            draft: CategoryDraft(name: "  Sport  ", icon: .figureRun),
            id: "cat-1",
            now: now
        )

        guard case let .saved(category) = outcome else {
            Issue.record("expected saved, got \(outcome)")
            return
        }
        #expect(category.name == "Sport")
        #expect(category.icon == "figure.run")
        #expect(category.id == "cat-1")
        #expect(category.createdAt == now)

        let stored = try await store.category(id: "cat-1")
        #expect(stored?.name == "Sport")

        let rows = try await store.outboxRows()
        #expect(rows.count == 1)
        let row = try #require(rows.first)
        #expect(row.resource == "category")
        #expect(row.op == "create")
        #expect(row.recordID == "cat-1")
        let payload = try #require(row.payload)
        let decoded = try JSONDecoder().decode(Category.self, from: Data(payload.utf8))
        #expect(decoded.name == "Sport")
        #expect(decoded.icon == "figure.run")
    }

    @Test("createCategory with a duplicate normalized name returns duplicate with the winner")
    func createDuplicateNormalized() async throws {
        let store = try makeStore()
        _ = try await store.createCategory(draft: CategoryDraft(name: "Work", icon: .briefcase), id: "cat-1")
        let outcome = try await store.createCategory(draft: CategoryDraft(name: "  work  ", icon: .briefcase), id: "cat-2")

        guard case let .duplicate(winner) = outcome else {
            Issue.record("expected duplicate, got \(outcome)")
            return
        }
        #expect(winner.id == "cat-1")
        #expect(winner.name == "Work")
        #expect(try await store.categories().count == 1)
        let rows = try await store.outboxRows()
        #expect(rows.count == 1)
    }

    @Test("createCategory rejects empty and overlong names without persisting")
    func createInvalidName() async throws {
        let store = try makeStore()
        let empty = try await store.createCategory(draft: CategoryDraft(name: "   "), id: "cat-1")
        #expect(empty == .invalid(.empty))
        let long = try await store.createCategory(
            draft: CategoryDraft(name: String(repeating: "a", count: 61)), id: "cat-2")
        #expect(long == .invalid(.tooLong))
        #expect(try await store.categories().isEmpty)
        #expect(try await store.outboxRows().isEmpty)
    }

    @Test("updateCategory renames, keeps identity, and enqueues an update outbox row")
    func updateRenames() async throws {
        let store = try makeStore()
        _ = try await store.createCategory(
            draft: CategoryDraft(name: "Work", icon: .briefcase),
            id: "cat-1",
            now: Date(timeIntervalSinceReferenceDate: 4_000)
        )
        let now = Date(timeIntervalSinceReferenceDate: 5_000)
        let outcome = try await store.updateCategory(
            id: "cat-1",
            draft: CategoryDraft(name: "Deep Work", icon: .laptopcomputer),
            now: now
        )

        guard case let .saved(updated) = outcome else {
            Issue.record("expected saved, got \(outcome)")
            return
        }
        #expect(updated.id == "cat-1")
        #expect(updated.name == "Deep Work")
        #expect(updated.icon == "laptopcomputer")
        #expect(updated.updatedAt == now)
        #expect(updated.createdAt == Date(timeIntervalSinceReferenceDate: 4_000))

        let stored = try await store.category(id: "cat-1")
        #expect(stored?.name == "Deep Work")
        #expect(stored?.icon == "laptopcomputer")

        let rows = try await store.outboxRows()
        #expect(rows.count == 2)
        // Same-tick rows drain in insertion order (created_at, rowid):
        // the create came first, the update last.
        #expect(rows.first?.op == "create")
        #expect(rows.last?.op == "update")
        let payload = try #require(rows.last?.payload)
        let decoded = try JSONDecoder().decode(Category.self, from: Data(payload.utf8))
        #expect(decoded.name == "Deep Work")
        #expect(decoded.icon == "laptopcomputer")
    }

    @Test("updateCategory to a case-insensitive collision returns duplicate without partial writes")
    func updateCollisionNoPartialWrite() async throws {
        let store = try makeStore()
        _ = try await store.createCategory(draft: CategoryDraft(name: "Work"), id: "cat-1")
        _ = try await store.createCategory(draft: CategoryDraft(name: "Health"), id: "cat-2")

        let outcome = try await store.updateCategory(
            id: "cat-2",
            draft: CategoryDraft(name: "  WORK  ", icon: .heart),
            now: Date(timeIntervalSinceReferenceDate: 5_000)
        )
        guard case let .duplicate(winner) = outcome else {
            Issue.record("expected duplicate, got \(outcome)")
            return
        }
        #expect(winner.id == "cat-1")
        let stored = try await store.category(id: "cat-2")
        #expect(stored?.name == "Health")
        #expect(stored?.icon == "tag")
    }

    @Test("updateCategory to the same normalized name is allowed")
    func updateSameNormalizedAllowed() async throws {
        let store = try makeStore()
        let created = Date(timeIntervalSinceReferenceDate: 1_000)
        _ = try await store.createCategory(
            draft: CategoryDraft(name: "Work"), id: "cat-1", now: created
        )

        let outcome = try await store.updateCategory(
            id: "cat-1",
            draft: CategoryDraft(name: "WORK", icon: .briefcase),
            now: created.addingTimeInterval(1_000)
        )
        guard case .saved = outcome else {
            Issue.record("expected saved, got \(outcome)")
            return
        }
        let stored = try await store.category(id: "cat-1")
        #expect(stored?.name == "WORK")
    }

    @Test("same-instant rename bumps one storage quantum and the next genuine edit still saves")
    func tieBumpIsOneQuantum() async throws {
        // Regression: the tie bump was a full second, so any genuine edit
        // landing inside that window took the `candidate < stored` branch
        // and returned `.stale` — CategoryEditorViewModel then discarded
        // the typed rename via adoptLatestCategory + errorConflict, and a
        // peer edit in the window 409'd on the relay's strict guard.
        let store = try makeStore()
        let instant = Date(timeIntervalSinceReferenceDate: 5_000)
        _ = try await store.createCategory(
            draft: CategoryDraft(name: "Work", icon: .briefcase),
            id: "cat-1",
            now: instant
        )
        let tied = try await store.updateCategory(
            id: "cat-1",
            draft: CategoryDraft(name: "Deep Work", icon: .briefcase),
            now: instant
        )
        guard case let .saved(bumped) = tied else {
            Issue.record("expected saved on the tie, got \(tied)")
            return
        }
        #expect(bumped.updatedAt == instant.addingTimeInterval(0.001))

        // A genuine edit half a second later: saved under the 1ms bump,
        // stale under the old 1s bump.
        let next = try await store.updateCategory(
            id: "cat-1",
            draft: CategoryDraft(name: "Deeper Work", icon: .briefcase),
            now: instant.addingTimeInterval(0.5)
        )
        guard case let .saved(renamed) = next else {
            Issue.record("expected saved on the later edit, got \(next)")
            return
        }
        #expect(renamed.name == "Deeper Work")
        #expect(renamed.updatedAt == instant.addingTimeInterval(0.5))
    }

    @Test("updateCategory on a missing category returns missing")
    func updateMissing() async throws {
        let store = try makeStore()
        let outcome = try await store.updateCategory(
            id: "nonexistent",
            draft: CategoryDraft(name: "X"),
            now: Date(timeIntervalSinceReferenceDate: 5_000)
        )
        #expect(outcome == .missing)
        #expect(try await store.outboxRows().isEmpty)
    }

    @Test("a concurrent normalized duplicate insert resolves to duplicate, never failure")
    func concurrentDuplicateResolves() async throws {
        let store = try makeStore()
        _ = try await store.createCategory(draft: CategoryDraft(name: "Sport", icon: .figureRun), id: "cat-1")

        let outcome = try await store.createCategory(
            draft: CategoryDraft(name: "SPORT", icon: .figureRun),
            id: "cat-2"
        )
        guard case let .duplicate(winner) = outcome else {
            Issue.record("expected duplicate, got \(outcome)")
            return
        }
        #expect(winner.id == "cat-1")
        #expect(try await store.categories().count == 1)
    }

    @Test("the unique index on lower(name) rejects a direct duplicate insert")
    func uniqueIndexEnforcesCategoryUniqueness() async throws {
        let store = try makeStore()
        _ = try await store.createCategory(draft: CategoryDraft(name: "Work"), id: "cat-1")
        let duplicate = Category(
            id: "cat-2", name: "work", icon: "tag",
            createdAt: Date(), updatedAt: Date()
        )
        await #expect(throws: Error.self) {
            try await store.createCategory(duplicate)
        }
        #expect(try await store.categories().count == 1)
    }

    @Test("category(named:) finds by case-insensitive name")
    func categoryByName() async throws {
        let store = try makeStore()
        _ = try await store.createCategory(draft: CategoryDraft(name: "Deep Work"), id: "cat-1")
        let found = try await store.category(named: "  deep work  ")
        #expect(found?.id == "cat-1")
    }
}

@Suite("LocalStore Entry-Category Associations (category-management D5)")
struct LocalStoreAssociationTests {

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "u1"))
    }

    private func makeStore() throws -> LocalStore {
        try LocalStore(url: temporaryStoreURL())
    }

    private func makeCategory(id: String, name: String) -> Category {
        Category(
            id: id, name: name, icon: "tag",
            createdAt: Date(timeIntervalSinceReferenceDate: 1_000),
            updatedAt: Date(timeIntervalSinceReferenceDate: 2_000)
        )
    }

    @Test("assigning multiple categories preserves selection order")
    func multipleCategoriesPreserveOrder() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory(id: "cat-1", name: "Work"))
        try await store.createCategory(makeCategory(id: "cat-2", name: "Health"))
        try await store.createCategory(makeCategory(id: "cat-3", name: "Travel"))

        let outcome = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Gym", startedAt: Date(),
            categoryIDs: ["cat-2", "cat-1", "cat-3"]
        ))
        guard case let .created(entry) = outcome else {
            Issue.record("expected created")
            return
        }
        #expect(entry.categoryIDs == ["cat-2", "cat-1", "cat-3"])

        let stored = try await store.entry(id: "e1")
        #expect(stored?.categoryIDs == ["cat-2", "cat-1", "cat-3"])
    }

    @Test("de-duplicated ids preserve first-seen order")
    func duplicateIDsPreserveFirstSeenOrder() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory(id: "cat-1", name: "Work"))
        try await store.createCategory(makeCategory(id: "cat-2", name: "Health"))

        let outcome = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Gym", startedAt: Date(),
            categoryIDs: ["cat-2", "cat-2", "cat-1", "cat-2"]
        ))
        guard case let .created(entry) = outcome else {
            Issue.record("expected created")
            return
        }
        #expect(entry.categoryIDs == ["cat-2", "cat-1"])
        let stored = try await store.entry(id: "e1")
        #expect(stored?.categoryIDs == ["cat-2", "cat-1"])
    }

    @Test("removing one assignment keeps the remaining order")
    func removingOneKeepsOrder() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory(id: "cat-1", name: "Work"))
        try await store.createCategory(makeCategory(id: "cat-2", name: "Health"))
        try await store.createCategory(makeCategory(id: "cat-3", name: "Travel"))
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Gym", startedAt: Date(),
            categoryIDs: ["cat-1", "cat-2", "cat-3"]
        ))

        var updated = try #require(try await store.entry(id: "e1"))
        updated.categoryIDs = ["cat-1", "cat-3"]
        updated.updatedAt = Date().addingTimeInterval(60)
        let applied = try await store.updateEntry(updated)
        #expect(applied)
        let stored = try await store.entry(id: "e1")
        #expect(stored?.categoryIDs == ["cat-1", "cat-3"])
    }

    @Test("clearing all assignments leaves the entry valid")
    func clearingAllKeepsEntry() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory(id: "cat-1", name: "Work"))
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Gym", startedAt: Date(), categoryIDs: ["cat-1"]
        ))

        var updated = try #require(try await store.entry(id: "e1"))
        updated.categoryIDs = []
        updated.updatedAt = Date().addingTimeInterval(60)
        let applied = try await store.updateEntry(updated)
        #expect(applied)
        let stored = try await store.entry(id: "e1")
        #expect(stored?.categoryIDs.isEmpty == true)
        #expect(stored != nil)
    }

    @Test("the entry outbox payload carries the complete ordered category set")
    func outboxPayloadCarriesOrderedCategories() async throws {
        let store = try makeStore()
        try await store.createCategory(makeCategory(id: "cat-2", name: "Health"))
        try await store.createCategory(makeCategory(id: "cat-1", name: "Work"))
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Gym", startedAt: Date(),
            categoryIDs: ["cat-2", "cat-1"]
        ))

        let rows = try await store.outboxRows()
        let createRow = try #require(rows.first { $0.resource == "entry" && $0.op == "create" })
        let payload = try #require(createRow.payload)
        let decoded = try JSONDecoder().decode(TimeEntry.self, from: Data(payload.utf8))
        #expect(decoded.categoryIDs == ["cat-2", "cat-1"])
    }
}

@Suite("UndoBufferStore")
struct UndoBufferStoreTests {

    // MARK: - Helpers

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "u1"))
    }

    private func makeStore() throws -> LocalStore {
        try LocalStore(url: temporaryStoreURL())
    }

    /// A snapshot capturing a category and one of its entries.
    private func makeSnapshot() throws -> DeletionSnapshot {
        let category = Category(
            id: "cat-1",
            name: "Work",
            icon: "briefcase",
            createdAt: Date(timeIntervalSinceReferenceDate: 1_000),
            updatedAt: Date(timeIntervalSinceReferenceDate: 2_000)
        )
        let entry = TimeEntry(
            id: "entry-1",
            activityText: "Coding",
            startedAt: Date(timeIntervalSinceReferenceDate: 2_500),
            endedAt: Date(timeIntervalSinceReferenceDate: 3_100),
            durationSeconds: 600,
            categoryIDs: ["cat-1"],
            createdAt: Date(timeIntervalSinceReferenceDate: 2_000),
            updatedAt: Date(timeIntervalSinceReferenceDate: 3_000)
        )
        return DeletionSnapshot(records: [
            DeletionSnapshot.Record(
                resource: "category",
                recordID: category.id,
                data: try JSONEncoder().encode(category)
            ),
            DeletionSnapshot.Record(
                resource: "entry",
                recordID: entry.id,
                data: try JSONEncoder().encode(entry)
            ),
        ])
    }

    // MARK: - Tests

    @Test("mostRecent returns the newest buffer row")
    func mostRecentReturnsNewest() async throws {
        let store = try makeStore()
        try await store.undoBufferEnter(
            payload: Data("older".utf8),
            deletedAt: Date(timeIntervalSinceReferenceDate: 100)
        )
        try await store.undoBufferEnter(
            payload: Data("newer".utf8),
            deletedAt: Date(timeIntervalSinceReferenceDate: 200)
        )

        let undo = UndoBufferStore(store: store)
        let entry = try await undo.mostRecent()
        let payloadString = entry.map { String(data: $0.payload, encoding: .utf8) }
        #expect(payloadString == "newer")
    }
}

@Suite("LocalStore Category Deletion & Undo (category-management D7)")
struct LocalStoreCategoryUndoTests {

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "u1"))
    }

    private func makeStore() throws -> LocalStore {
        try LocalStore(url: temporaryStoreURL())
    }

    @Test("undoable deletion captures the category and its ordered entry associations and writes no outbox row")
    func deleteCapturesAssociationsWithoutOutbox() async throws {
        let store = try makeStore()
        try await store.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Gym", startedAt: Date(), categoryIDs: ["cat-1"]
        ))
        try? await Task.sleep(nanoseconds: 20_000_000)

        let outcome = try await store.deleteCategoryUndoable(
            id: "cat-1",
            deletedAt: Date(timeIntervalSinceReferenceDate: 3_000)
        )

        guard case let .deleted(snapshot) = outcome else {
            Issue.record("expected deleted, got \(outcome)")
            return
        }
        #expect(snapshot.category.id == "cat-1")
        #expect(snapshot.entryIDs == ["e1"])

        #expect(try await store.category(id: "cat-1") == nil)
        // The entry itself survives, untagged.
        let stored = try await store.entry(id: "e1")
        #expect(stored != nil)
        #expect(stored?.activityText == "Gym")
        #expect(stored?.categoryIDs.isEmpty == true)
        // No outbox row was created while the deletion is in the buffer.
        let rows = try await store.outboxRows()
        #expect(rows.allSatisfy { $0.op != "delete" })
        // The buffer holds the snapshot.
        #expect(try await store.undoBufferMostRecent() != nil)
    }

    @Test("undo restores the same category identity and entry associations without any sync")
    func undoRestoresIdentityAndAssociations() async throws {
        let store = try makeStore()
        try await store.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Gym", startedAt: Date(), categoryIDs: ["cat-1"]
        ))
        try? await Task.sleep(nanoseconds: 20_000_000)
        _ = try await store.deleteCategoryUndoable(id: "cat-1", deletedAt: Date())

        let buffer = try #require(try await store.undoBufferMostRecent())
        let restored = try await store.undoCategoryDeletion(bufferID: buffer.id)

        #expect(restored?.id == "cat-1")
        #expect(restored?.name == "Work")
        #expect(restored?.icon == "briefcase")
        let stored = try await store.category(id: "cat-1")
        #expect(stored?.name == "Work")
        // The ordered association was restored.
        let entryAfterUndo = try await store.entry(id: "e1")
        #expect(entryAfterUndo?.categoryIDs == ["cat-1"])
        // Buffer row is gone; no outbox delete was ever created.
        #expect(try await store.undoBufferMostRecent() == nil)
        let rows = try await store.outboxRows()
        #expect(rows.allSatisfy { $0.op != "delete" })
    }

    @Test("undo restores ordered entry_categories joins with original positions (fix-87 proof)")
    func undoRestoresOrderedJoins() async throws {
        let store = try makeStore()
        try await store.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        try await store.createCategory(Category(id: "cat-2", name: "Health", icon: "heart"))
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Gym", startedAt: Date(), categoryIDs: ["cat-1", "cat-2"]
        ))
        _ = try await store.deleteCategoryUndoable(id: "cat-1", deletedAt: Date())

        // The deletion stripped only the deleted category's joins.
        #expect(try await store.entry(id: "e1")?.categoryIDs == ["cat-2"])

        let buffer = try #require(try await store.undoBufferMostRecent())
        let restored = try await store.undoCategoryDeletion(bufferID: buffer.id)

        #expect(restored?.id == "cat-1")
        // Both the category and its ordered joins are back in position.
        #expect(try await store.category(id: "cat-1")?.name == "Work")
        #expect(try await store.entry(id: "e1")?.categoryIDs == ["cat-1", "cat-2"])
        #expect(try await store.undoBufferMostRecent() == nil)
    }

    @Test("commitAll commits exactly one category delete outbox row")
    func commitAllCommitsOneCategoryDelete() async throws {
        let store = try makeStore()
        try await store.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        _ = try await store.deleteCategoryUndoable(
            id: "cat-1",
            deletedAt: Date().addingTimeInterval(-60)
        )

        let undo = UndoBufferStore(store: store)
        try await undo.commitAll()

        let rows = try await store.outboxRows()
        let deletes = rows.filter { $0.op == "delete" }
        #expect(deletes.count == 1)
        #expect(deletes.first?.resource == "category")
        #expect(deletes.first?.recordID == "cat-1")
        #expect(try await store.undoBufferMostRecent() == nil)
    }

    @Test("no outbox row exists while the deletion is buffered")
    func noOutboxWhileBuffered() async throws {
        let store = try makeStore()
        try await store.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        _ = try await store.deleteCategoryUndoable(id: "cat-1", deletedAt: Date())

        let rows = try await store.outboxRows()
        #expect(rows.allSatisfy { $0.op != "delete" })
        #expect(try await store.undoBufferMostRecent() != nil)
    }

    @Test("a newer deletion supersedes for undo; both stay buffered until restart")
    func supersessionKeepsBothBufferedUntilRestart() async throws {
        let store = try makeStore()
        try await store.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        try await store.createCategory(Category(id: "cat-2", name: "Health", icon: "heart"))

        // First deletion, older timestamp.
        _ = try await store.deleteCategoryUndoable(
            id: "cat-1",
            deletedAt: Date().addingTimeInterval(-40)
        )
        // Second deletion, newer — supersedes the first for undo.
        _ = try await store.deleteCategoryUndoable(id: "cat-2", deletedAt: Date())

        let undo = UndoBufferStore(store: store)
        let mostRecent = try await undo.mostRecent()
        let payload = mostRecent.flatMap { String(data: $0.payload, encoding: .utf8) }
        #expect(payload?.contains("cat-2") == true)

        // A restart commits every buffered deletion — nothing expires early.
        try await undo.commitAll()
        let rows = try await store.outboxRows()
        let deletes = rows.filter { $0.op == "delete" }
        #expect(deletes.map(\.recordID).sorted() == ["cat-1", "cat-2"])
        #expect(try await store.category(id: "cat-2") == nil)
    }

    @Test("cold launch commits the buffered deletion instead of offering it")
    func coldLaunchCommitsBufferedDeletion() async throws {
        let url = temporaryStoreURL()
        let deletedAt = Date()
        let store1 = try LocalStore(url: url)
        try await store1.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        _ = try await store1.deleteCategoryUndoable(id: "cat-1", deletedAt: deletedAt)

        // Simulate a restart at the same URL: the launch reconciliation
        // finalizes whatever the previous process buffered.
        let store2 = try LocalStore(url: url)
        try await UndoBufferStore(store: store2).commitAll()
        #expect(try await store2.undoBufferMostRecent() == nil)
        let rows = try await store2.outboxRows()
        let deletes = rows.filter { $0.op == "delete" }
        #expect(deletes.count == 1)
        #expect(deletes.first?.recordID == "cat-1")
        #expect(try await store2.category(id: "cat-1") == nil)
    }

    @Test("deleting an unknown category returns missing")
    func deleteMissingReturnsMissing() async throws {
        let store = try makeStore()
        let outcome = try await store.deleteCategoryUndoable(id: "nonexistent")
        #expect(outcome == .missing)
        #expect(try await store.undoBufferMostRecent() == nil)
    }

    @Test("deletion leaves entries, their text/notes/timings, and the timer draft untouched")
    func deletionLeavesEntriesAndTimerUntouched() async throws {
        let store = try makeStore()
        try await store.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        _ = try await store.createEntry(TimeEntry(
            id: "e1", activityText: "Gym",
            startedAt: Date(timeIntervalSinceReferenceDate: 1_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 1_600), durationSeconds: 600,
            categoryIDs: ["cat-1"], notes: "kept"
        ))
        try await store.saveTimerDraft(activityText: "Gym", categoryIDs: ["cat-1"], startedAt: Date())

        _ = try await store.deleteCategoryUndoable(id: "cat-1")

        let entry = try await store.entry(id: "e1")
        #expect(entry?.activityText == "Gym")
        #expect(entry?.notes == "kept")
        #expect(entry?.durationSeconds == 600)
        #expect(try await store.timerDraft()?.activityText == "Gym")
    }

    @Test("entry decoder refuses a category-owned row, leaving the buffer intact (D10)")
    func foreignDecodersRefuseCategoryRow() async throws {
        let store = try makeStore()
        try await store.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        _ = try await store.deleteCategoryUndoable(id: "cat-1", deletedAt: Date())

        let buffer = try #require(try await store.undoBufferMostRecent())
        #expect(try await store.entryDeletionSnapshot(bufferID: buffer.id) == nil)
        #expect(try await store.undoEntryDeletion(bufferID: buffer.id) == nil)
        // The category row is untouched and still restorable by its owner.
        #expect(try await store.undoBufferMostRecent() != nil)
        #expect(try await store.undoCategoryDeletion(bufferID: buffer.id)?.id == "cat-1")
    }
}

@Suite("LocalStore Entry Deletion & Undo (entry-editor)")
struct LocalStoreEntryUndoTests {

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "u1"))
    }

    private func makeStore() throws -> LocalStore {
        try LocalStore(url: temporaryStoreURL())
    }

    private func makeEntry(
        id: String = "entry-1",
        categoryIDs: [String] = [],
        notes: String = ""
    ) -> TimeEntry {
        TimeEntry(
            id: id, activityText: "Running",
            startedAt: Date(timeIntervalSinceReferenceDate: 1_000),
            endedAt: Date(timeIntervalSinceReferenceDate: 1_600), durationSeconds: 600,
            categoryIDs: categoryIDs, notes: notes
        )
    }

    @Test("undoable entry deletion removes the entry and writes no outbox row")
    func deleteRemovesEntryWithoutOutbox() async throws {
        let store = try makeStore()
        try await store.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        _ = try await store.createEntry(makeEntry(categoryIDs: ["cat-1"], notes: "n"))

        let outcome = try await store.deleteEntryUndoable(
            id: "entry-1",
            deletedAt: Date(timeIntervalSinceReferenceDate: 3_000)
        )

        guard case let .deleted(snapshot) = outcome else {
            Issue.record("expected deleted, got \(outcome)")
            return
        }
        #expect(snapshot.id == "entry-1")
        #expect(snapshot.activityText == "Running")
        #expect(snapshot.durationSeconds == 600)
        #expect(try await store.entry(id: "entry-1") == nil)
        // No outbox row was created while the deletion is in the buffer.
        let rows = try await store.outboxRows()
        #expect(rows.allSatisfy { $0.op != "delete" })
        // The buffer holds the snapshot.
        let buffer = try #require(try await store.undoBufferMostRecent())
        #expect(try await store.entryDeletionSnapshot(bufferID: buffer.id)?.id == "entry-1")
    }

    @Test("undo restores the same entry identity, categories, and values without any sync")
    func undoRestoresEntryWithoutSync() async throws {
        let store = try makeStore()
        try await store.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        _ = try await store.createEntry(makeEntry(categoryIDs: ["cat-1"], notes: "kept"))
        _ = try await store.deleteEntryUndoable(id: "entry-1", deletedAt: Date())

        let buffer = try #require(try await store.undoBufferMostRecent())
        let restored = try await store.undoEntryDeletion(bufferID: buffer.id)

        #expect(restored?.id == "entry-1")
        #expect(restored?.activityText == "Running")
        #expect(restored?.durationSeconds == 600)
        #expect(restored?.startedAt == Date(timeIntervalSinceReferenceDate: 1_000))
        #expect(restored?.endedAt == Date(timeIntervalSinceReferenceDate: 1_600))
        #expect(restored?.notes == "kept")
        #expect(restored?.categoryIDs == ["cat-1"])
        let stored = try await store.entry(id: "entry-1")
        #expect(stored?.activityText == "Running")
        // Buffer row is gone; no outbox delete was ever created.
        #expect(try await store.undoBufferMostRecent() == nil)
        let rows = try await store.outboxRows()
        #expect(rows.allSatisfy { $0.op != "delete" })
    }

    @Test("commitAll commits exactly one entry delete outbox row")
    func commitAllCommitsOneEntryDelete() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry())
        _ = try await store.deleteEntryUndoable(
            id: "entry-1",
            deletedAt: Date().addingTimeInterval(-60)
        )

        let undo = UndoBufferStore(store: store)
        try await undo.commitAll()

        let rows = try await store.outboxRows()
        let deletes = rows.filter { $0.op == "delete" }
        #expect(deletes.count == 1)
        #expect(deletes.first?.resource == "entry")
        #expect(deletes.first?.recordID == "entry-1")
        #expect(try await store.undoBufferMostRecent() == nil)
    }

    @Test("deleting an unknown entry returns missing and buffers nothing")
    func deleteMissingReturnsMissing() async throws {
        let store = try makeStore()
        let outcome = try await store.deleteEntryUndoable(id: "nonexistent")
        #expect(outcome == .missing)
        #expect(try await store.undoBufferMostRecent() == nil)
    }

    @Test("a newer entry deletion supersedes an older one for undo")
    func supersessionKeepsNewestUndoable() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry(id: "entry-1"))
        _ = try await store.createEntry(makeEntry(id: "entry-2"))

        _ = try await store.deleteEntryUndoable(
            id: "entry-1",
            deletedAt: Date().addingTimeInterval(-40)
        )
        _ = try await store.deleteEntryUndoable(id: "entry-2", deletedAt: Date())

        let undo = UndoBufferStore(store: store)
        let mostRecent = try await undo.mostRecent()
        let payload = mostRecent.flatMap { String(data: $0.payload, encoding: .utf8) }
        #expect(payload?.contains("entry-2") == true)

        // A restart commits every buffered deletion — nothing expires early.
        try await undo.commitAll()
        let rows = try await store.outboxRows()
        let deletes = rows.filter { $0.op == "delete" }
        #expect(deletes.map(\.recordID).sorted() == ["entry-1", "entry-2"])
        #expect(try await store.entry(id: "entry-2") == nil)
    }

    @Test("category decoder refuses an entry-owned row, leaving the buffer intact (D10)")
    func foreignDecodersRefuseEntryRow() async throws {
        let store = try makeStore()
        _ = try await store.createEntry(makeEntry())
        _ = try await store.deleteEntryUndoable(id: "entry-1", deletedAt: Date())

        let buffer = try #require(try await store.undoBufferMostRecent())
        #expect(try await store.categoryDeletionSnapshot(bufferID: buffer.id) == nil)
        #expect(try await store.undoCategoryDeletion(bufferID: buffer.id) == nil)
        // The entry row is untouched and still restorable by its owner.
        #expect(try await store.undoBufferMostRecent() != nil)
        #expect(try await store.undoEntryDeletion(bufferID: buffer.id)?.id == "entry-1")
    }
}

// MARK: - Account-bound store (account-bound-local-data, account-bound-store spec)

@Suite("LocalStore Account-Bound Files")
struct LocalStoreAccountBoundTests {

    private let enNames = [
        "Work", "Hobby", "Sport", "Education", "Relax", "Sleep", "Entertainment", "Food",
    ]

    private func temporaryBaseDirectory() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
    }

    private func fileURL(userID: String, base: URL) -> URL {
        base.appendingPathComponent(LocalStore.databaseFileName(userID: userID))
    }

    private func makeBoundStore(
        userID: String,
        base: URL
    ) throws -> LocalStore {
        try LocalStore(url: fileURL(userID: userID, base: base), userID: userID)
    }

    @Test("databaseFileName derives the per-user file name")
    func databaseFileNameIsPerUser() {
        #expect(LocalStore.databaseFileName(userID: "abc-123") == "lifio_abc-123.db")
    }

    @Test("first login adopts-or-creates the file and seeds it once per account")
    func firstLoginCreatesFileAndSeeds() async throws {
        let base = temporaryBaseDirectory()
        let store = try makeBoundStore(userID: "user-a", base: base)
        #expect(FileManager.default.fileExists(atPath: fileURL(userID: "user-a", base: base).path))

        let result = try await store.seedStarterCategoriesIfNeeded(names: enNames)
        guard case .seeded = result else {
            Issue.record("expected a fresh account file to seed")
            return
        }
        // Re-login reopens the same file: seeding does not run again.
        let reopened = try makeBoundStore(userID: "user-a", base: base)
        let replay = try await reopened.seedStarterCategoriesIfNeeded(names: enNames)
        #expect(replay == .alreadySeeded)
        #expect(try await reopened.categories().count == 8)
    }

    @Test("per-user isolation: two accounts never share rows or files")
    func perUserIsolation() async throws {
        let base = temporaryBaseDirectory()
        let storeA = try makeBoundStore(userID: "user-a", base: base)
        try await storeA.createCategory(Category(id: "a-cat", name: "Work A", icon: "briefcase"))
        try await storeA.saveTimerDraft(
            activityText: "Draft A", categoryIDs: [], startedAt: Date(timeIntervalSinceReferenceDate: 1_000)
        )

        let storeB = try makeBoundStore(userID: "user-b", base: base)
        try await storeB.createCategory(Category(id: "b-cat", name: "Work B", icon: "book"))
        #expect(try await storeB.categories().map(\.id) == ["b-cat"])
        #expect(try await storeB.timerDraft() == nil)
        // A never sees B's rows either.
        #expect(try await storeA.categories().map(\.id) == ["a-cat"])

        // Distinct files on disk.
        #expect(FileManager.default.fileExists(atPath: fileURL(userID: "user-a", base: base).path))
        #expect(FileManager.default.fileExists(atPath: fileURL(userID: "user-b", base: base).path))
    }

    @Test("resume after re-login: outbox, cursors, and timer draft survive logout")
    func resumeAfterRelogin() async throws {
        let base = temporaryBaseDirectory()
        let startedAt = Date(timeIntervalSinceReferenceDate: 5_000)
        let cursor = Date(timeIntervalSinceReferenceDate: 6_000)

        let signedIn = try makeBoundStore(userID: "user-a", base: base)
        try await signedIn.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        try await signedIn.saveTimerDraft(
            activityText: "Coding", categoryIDs: ["cat-1"], startedAt: startedAt
        )
        try await signedIn.setLastSyncedAt(resource: "entry", date: cursor)

        // Logout closes the store; the file (dirty outbox + draft) stays.
        await signedIn.closeAccount()
        #expect(FileManager.default.fileExists(atPath: fileURL(userID: "user-a", base: base).path))

        // Re-login as the SAME account reopens and resumes — no re-pull
        // (the cursor continues from where it stopped).
        let reopened = try makeBoundStore(userID: "user-a", base: base)
        #expect(try await reopened.timerDraft()?.activityText == "Coding")
        #expect(try await reopened.timerDraft()?.startedAt == startedAt)
        #expect(try await reopened.lastSyncedAt(resource: "entry") == cursor)
        #expect(try await reopened.categories().map(\.id) == ["cat-1"])
    }

    @Test("logout keeps all files; dormant dirty outbox stays put")
    func logoutKeepsFilesAndDirtyOutbox() async throws {
        let base = temporaryBaseDirectory()
        let storeA = try makeBoundStore(userID: "user-a", base: base)
        try await storeA.createCategory(Category(id: "cat-a", name: "Work A", icon: "briefcase"))
        await storeA.closeAccount()

        let storeB = try makeBoundStore(userID: "user-b", base: base)
        try await storeB.createCategory(Category(id: "cat-b", name: "Work B", icon: "book"))
        await storeB.closeAccount()

        // Logging out of B (closing its store) deletes nothing: both dormant
        // files remain on disk with their data.
        #expect(FileManager.default.fileExists(atPath: fileURL(userID: "user-a", base: base).path))
        #expect(FileManager.default.fileExists(atPath: fileURL(userID: "user-b", base: base).path))
        let dormantA = try makeBoundStore(userID: "user-a", base: base)
        #expect(try await dormantA.categories().map(\.id) == ["cat-a"])
    }

    @Test("erase deletes only the active file; other dormant files remain")
    func eraseDeletesOnlyActiveFile() async throws {
        let base = temporaryBaseDirectory()
        let storeA = try makeBoundStore(userID: "user-a", base: base)
        try await storeA.createCategory(Category(id: "cat-a", name: "Work A", icon: "briefcase"))

        let storeB = try makeBoundStore(userID: "user-b", base: base)
        try await storeB.createCategory(Category(id: "cat-b", name: "Work B", icon: "book"))
        await storeB.closeAccount()

        // Erase while signed in as A: only A's file goes.
        try await storeA.eraseAll()
        #expect(!FileManager.default.fileExists(atPath: fileURL(userID: "user-a", base: base).path))
        #expect(FileManager.default.fileExists(atPath: fileURL(userID: "user-b", base: base).path))

        // A's store ends unbound — every operation is refused until re-login.
        await #expect(throws: LocalStore.LocalStoreError.notBound) {
            try await storeA.categories()
        }
        // B's dormant data is intact.
        let dormantB = try makeBoundStore(userID: "user-b", base: base)
        #expect(try await dormantB.categories().map(\.id) == ["cat-b"])

        // Re-login after erase creates a fresh file that seeds again.
        let freshA = try makeBoundStore(userID: "user-a", base: base)
        guard case .seeded = try await freshA.seedStarterCategoriesIfNeeded(names: enNames) else {
            Issue.record("expected the re-created file to seed again")
            return
        }
    }

    @Test("an unbound store refuses every operation (signed-out reads nothing)")
    func unboundStoreRefusesOperations() async throws {
        let store = LocalStore()
        await #expect(throws: LocalStore.LocalStoreError.notBound) {
            try await store.categories()
        }
        await #expect(throws: LocalStore.LocalStoreError.notBound) {
            try await store.outboxRows()
        }
    }

    @Test("openAccount on a file bound to another account fails with accountMismatch")
    func crossAccountFileOpenFails() async throws {
        let base = temporaryBaseDirectory()
        let url = fileURL(userID: "user-a", base: base)
        _ = try LocalStore(url: url, userID: "user-a")

        #expect(throws: LocalStore.LocalStoreError.accountMismatch) {
            try LocalStore(url: url, userID: "user-b")
        }
    }

    @Test("the per-file account marker records the bound user id")
    func perFileAccountMarker() async throws {
        let base = temporaryBaseDirectory()
        let store = try makeBoundStore(userID: "user-a", base: base)

        // The marker lives inside the per-user file (chosen marker location).
        let reopened = try LocalStore(
            url: fileURL(userID: "user-a", base: base),
            userID: "user-a"
        )
        #expect(await reopened.boundUserID == "user-a")
        #expect(await store.boundUserID == "user-a")
        #expect(await reopened.boundURL == fileURL(userID: "user-a", base: base))

        // A marker-less file (legacy/anonymous shape) is adopted on open.
        let adoptable = try LocalStore(url: fileURL(userID: "user-c", base: base))
        try await adoptable.openAccount(userID: "user-c")
        #expect(await adoptable.boundUserID == "user-c")
    }

    @Test("closeAccount then eraseAll still removes the file")
    func eraseAfterCloseRemovesFile() async throws {
        let base = temporaryBaseDirectory()
        let store = try makeBoundStore(userID: "user-a", base: base)
        try await store.createCategory(Category(id: "cat-a", name: "Work A", icon: "briefcase"))
        await store.closeAccount()

        try await store.eraseAll()
        #expect(!FileManager.default.fileExists(atPath: fileURL(userID: "user-a", base: base).path))
    }

    @Test("invalid user ids are rejected before any file is created")
    func invalidUserIDRejected() async throws {
        let store = LocalStore()
        await #expect(throws: LocalStore.LocalStoreError.invalidUserID) {
            try await store.openAccount(userID: "../evil")
        }
        await #expect(throws: LocalStore.LocalStoreError.invalidUserID) {
            try await store.openAccount(userID: "")
        }
        #expect(await store.boundUserID == nil)
        #expect(await store.boundURL == nil)
    }

    @Test("a failed openAccount leaves the store unbound (never the wrong file)")
    func failedOpenLeavesStoreUnbound() async throws {
        let base = temporaryBaseDirectory()
        let store = try makeBoundStore(userID: "u1", base: base)
        try await store.createCategory(Category(id: "cat-1", name: "Work", icon: "briefcase"))
        await #expect(throws: LocalStore.LocalStoreError.invalidUserID) {
            try await store.openAccount(userID: "../evil")
        }
        // The failed open releases the previous binding outright: bound
        // state never points at a file the store no longer holds, and every
        // subsequent operation throws notBound (explicit, never silent
        // wrong-file access).
        #expect(await store.boundUserID == nil)
        #expect(await store.boundURL == nil)
        await #expect(throws: LocalStore.LocalStoreError.notBound) {
            try await store.categories()
        }
        // ... and eraseAll cannot retarget the previous account's file: with
        // no live binding and no retained URL it is a no-op.
        try await store.eraseAll()
        #expect(FileManager.default.fileExists(atPath: fileURL(userID: "u1", base: base).path))
    }

    @Test("a failed cross-account openAccount unbinds and keeps A's file resumable")
    func failedCrossAccountOpenUnbinds() async throws {
        let base = temporaryBaseDirectory()
        let store = try makeBoundStore(userID: "user-a", base: base)
        try await store.createCategory(Category(id: "cat-a", name: "Work A", icon: "briefcase"))

        // B's production file, pre-marked for someone else: opening it as B
        // throws accountMismatch (the late-failure class, past sanitization).
        let userB = "wave5-\(UUID().uuidString.lowercased())"
        let prodURL = LocalStore.databaseURL(userID: userB)
        _ = try LocalStore(url: prodURL, userID: "someone-else")
        defer {
            try? FileManager.default.removeItem(at: prodURL)
            for ext in ["-wal", "-shm"] {
                try? FileManager.default.removeItem(at: URL(fileURLWithPath: prodURL.path + ext))
            }
        }
        await #expect(throws: LocalStore.LocalStoreError.accountMismatch) {
            try await store.openAccount(userID: userB)
        }
        #expect(await store.boundUserID == nil)
        await #expect(throws: LocalStore.LocalStoreError.notBound) {
            try await store.categories()
        }
        // A's dormant file survives the failed switch and the erase attempt.
        try await store.eraseAll()
        #expect(FileManager.default.fileExists(atPath: fileURL(userID: "user-a", base: base).path))
        let reopened = try makeBoundStore(userID: "user-a", base: base)
        #expect(try await reopened.categories().map(\.id) == ["cat-a"])
    }
}

// MARK: - Hidden icon preservation (improve-category-defaults 3.3)

/// Every sports value hidden from new selection stays a fully ordinary stored
/// icon: name-only saves, reloads, and relay merges preserve it; only an
/// explicit icon change replaces it. Both editor hosts (Profile sheet and
/// inline push) share `CategoryEditorForm`, whose options come from
/// `CatalogIcon.pickerOptions(selected:)` (pinned in `CatalogIconTests`).
@Suite("Hidden Icon Preservation")
struct HiddenIconPreservationTests {

    private let hiddenIcons = [
        "figure.strengthtraining", "figure.soccer", "figure.basketball",
        "figure.tennis", "figure.gymnastics", "figure.mindandbody",
        "figure.core.training", "bicycle",
    ]

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "u1"))
    }

    private func makeStore() throws -> LocalStore {
        try LocalStore(url: temporaryStoreURL())
    }

    @Test("each hidden icon survives a name-only save and reload")
    func hiddenIconsSurviveNameOnlySave() async throws {
        let store = try makeStore()
        var ids: [String] = []
        for (index, icon) in hiddenIcons.enumerated() {
            let id = "hidden-\(index)"
            let outcome = try await store.createCategory(
                draft: CategoryDraft(
                    name: "Category \(index)",
                    icon: CatalogIcon(validated: icon)
                ),
                id: id
            )
            guard case let .saved(created) = outcome else {
                Issue.record("expected saved for \(icon), got \(outcome)")
                return
            }
            #expect(created.icon == icon)
            ids.append(id)
        }
        // Name-only edit: the draft carries the hidden icon through, so the
        // stored raw value must not change.
        for (index, id) in ids.enumerated() {
            let outcome = try await store.updateCategory(
                id: id,
                draft: CategoryDraft(
                    name: "Renamed \(index)",
                    icon: CatalogIcon(validated: hiddenIcons[index])
                )
            )
            guard case let .saved(updated) = outcome else {
                Issue.record("expected saved for \(hiddenIcons[index]), got \(outcome)")
                return
            }
            #expect(updated.icon == hiddenIcons[index])
        }
        // Reload: every stored raw value is intact.
        let stored = try await store.categories()
        #expect(stored.count == hiddenIcons.count)
        for category in stored {
            #expect(hiddenIcons.contains(category.icon), "\(category.icon) preserved")
            #expect(category.name.hasPrefix("Renamed "))
        }
    }

    @Test("relay merge preserves hidden icons without an outbox row")
    func hiddenIconsSurviveMerge() async throws {
        let store = try makeStore()
        let now = Date(timeIntervalSinceReferenceDate: 30_000)
        for (index, icon) in hiddenIcons.enumerated() {
            try await store.mergeCategory(Category(
                id: "merged-\(index)", name: "Merged \(index)", icon: icon,
                createdAt: now, updatedAt: now
            ))
        }
        let stored = try await store.categories()
        #expect(stored.count == hiddenIcons.count)
        #expect(Set(stored.map(\.icon)) == Set(hiddenIcons))
        #expect(try await store.outboxRows().isEmpty, "merge writes no outbox rows")
    }

    @Test("an explicit icon change replaces a hidden selection")
    func explicitReplacementChangesHiddenIcon() async throws {
        let store = try makeStore()
        let outcome = try await store.createCategory(
            draft: CategoryDraft(name: "Gym", icon: CatalogIcon(validated: "figure.soccer")),
            id: "gym"
        )
        guard case .saved = outcome else {
            Issue.record("expected saved, got \(outcome)")
            return
        }
        let replaced = try await store.updateCategory(
            id: "gym",
            draft: CategoryDraft(name: "Gym", icon: .dumbbell)
        )
        guard case let .saved(updated) = replaced else {
            Issue.record("expected saved, got \(replaced)")
            return
        }
        #expect(updated.icon == "dumbbell")
        #expect(try await store.category(id: "gym")?.icon == "dumbbell")
    }
}
