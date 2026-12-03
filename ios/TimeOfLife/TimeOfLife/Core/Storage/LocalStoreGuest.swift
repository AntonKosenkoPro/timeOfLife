// swiftlint:disable file_length
import Foundation
import GRDB

// MARK: - Guest datasets and one-way adoption (optional-account-sync)

/// The seed identity of one starter category: what it was named and
/// iconed when the file seeded it. An untouched starter (current name +
/// icon still equal the fingerprint) may reuse a same-name destination
/// category at adoption; anything else is preserved as its own row.
struct SeedFingerprint: Codable, Sendable, Equatable {
    var id: String
    var name: String
    var icon: String
}

/// The live guest state captured for adoption: current records only, never
/// a replay of guest mutations, cursors, tombstones, or undo buffers.
/// Buffered deletions are finalized (committed) by the claim, so deleted
/// records stay deleted and emit no account deletes.
struct GuestHandoffSnapshot: Sendable {
    var transferID: String
    var guestDatasetID: String
    var categories: [Category]
    /// Seed fingerprints by category id (only for seeded files).
    var fingerprints: [String: SeedFingerprint]
    var entries: [TimeEntry]
    var tasks: [PlannerTask]
    var draft: RunningTimerDraft?
}

/// The resolved adoption: the snapshot plus the ordered category mapping
/// (guest category id → destination category id) for entries, tasks, and
/// the running draft. Computed by the coordinator from the snapshot and
/// the prepared destination catalog before the import transaction.
struct GuestAdoptionImport: Sendable {
    var snapshot: GuestHandoffSnapshot
    var categoryMapping: [String: String]
    var transferID: String { snapshot.transferID }
    var guestDatasetID: String { snapshot.guestDatasetID }
}

extension LocalStore {
    // MARK: - Adoption metadata keys

    /// Guest-side claim marker: the transfer id whose snapshot was taken.
    /// Set in the same transaction as the snapshot; cleared on cancel.
    static let guestHandoffClaimKey = "guest_handoff_claim"
    /// Destination-side durable receipt: the transfer id whose import
    /// committed. Written in the same transaction as the imported rows —
    /// recovery after a crash resumes from this instead of re-importing.
    static let guestAdoptionReceiptKey = "guest_adoption_receipt"
    /// Destination-side source marker: the guest dataset id this account
    /// adopted (lets post-adoption Stop reviews attribute a retired guest
    /// identity to the current account file).
    static let guestAdoptionSourceKey = "guest_adoption_source"
    /// Destination-side category map JSON (guest id → account id) for the
    /// committed adoption: lets a Stop that raced the handoff remap its
    /// stale guest category snapshot to the destination catalog.
    static let guestAdoptionCategoryMapKey = "guest_adoption_category_map"
    /// Starter fingerprints JSON (see `SeedFingerprint`).
    static let seededCategoryFingerprintsKey = "seeded_category_fingerprints"
    /// Stashed account draft JSON (see `dormantTimerDraft`).
    static let dormantTimerDraftKey = "dormant_timer_draft"

    // MARK: - Fingerprints

    /// The seed fingerprints recorded when this file seeded its starter
    /// set, by category id. Empty for files seeded before fingerprints or
    /// for files that never seeded (adoption-initialized destinations).
    func seedFingerprints() throws -> [String: SeedFingerprint] {
        try queue.read { db in
            try Self.seedFingerprints(db)
        }
    }

    static func seedFingerprints(_ db: Database) throws -> [String: SeedFingerprint] {
        guard let json = try metadataValue(db: db, key: seededCategoryFingerprintsKey),
              let data = json.data(using: .utf8),
              let prints = try? JSONDecoder().decode([SeedFingerprint].self, from: data)
        else { return [:] }
        return Dictionary(uniqueKeysWithValues: prints.map { ($0.id, $0) })
    }

    // MARK: - Guest claim

    /// Claims the guest dataset for adoption: finalizes buffered deletions
    /// (local-only — the gated enqueue drops the rows), captures the live
    /// snapshot (categories, entries, planner tasks, running draft), writes
    /// the claim marker, and retires the dataset — all in ONE transaction.
    /// After this returns, every store access throws
    /// `LocalStoreError.datasetRetired` until the store rebinds: no tracker
    /// mutation can slip in after the snapshot or land in the wrong
    /// dataset. Stop callers catch the error, await adoption settle, and
    /// retry against the rebound store.
    ///
    /// Crash recovery: a guest file carrying a claim marker whose transfer
    /// id matches a destination receipt resumes retirement (no re-import);
    /// a claim with no matching receipt is cleared and the guest continues.
    func claimGuestForHandoff(transferID: String) throws -> GuestHandoffSnapshot {
        guard isGuestBound, let bound = boundUserID else {
            throw LocalStoreError.notBound
        }
        let guestDatasetID = String(bound.dropFirst(Self.guestIDPrefix.count))
        let snapshot = try queue.write { db -> GuestHandoffSnapshot in
            try Self.commitBufferedDeletions(db, enqueueDeletes: false)
            var snapshot = try Self.readHandoffSnapshot(db, transferID: transferID, guestDatasetID: guestDatasetID)
            snapshot.fingerprints = try Self.seedFingerprints(db)
            try db.execute(
                sql: """
                    INSERT INTO local_metadata (key, value) VALUES (?, ?)
                    ON CONFLICT(key) DO UPDATE SET value = excluded.value
                    """,
                arguments: [Self.guestHandoffClaimKey, transferID]
            )
            return snapshot
        }
        setDatasetRetired(true)
        return snapshot
    }

    /// Reads the claim snapshot inside the claim transaction: current
    /// categories, entries, planner tasks, and the running draft.
    private static func readHandoffSnapshot(
        _ db: Database,
        transferID: String,
        guestDatasetID: String
    ) throws -> GuestHandoffSnapshot {
        let categories = try Category.fetchAll(db, sql: """
            SELECT * FROM categories ORDER BY lower(name)
            """)
        let entryRows = try Row.fetchAll(db, sql: """
            SELECT * FROM entries ORDER BY started_at DESC
            """)
        let entries = try entryRows.map { try Self.entry(from: $0, db: db) }
        let taskRows = try Row.fetchAll(db, sql: """
            SELECT * FROM planner_tasks ORDER BY position_key, id
            """)
        let tasks = taskRows.map { Self.plannerTask(from: $0) }
        let draft: RunningTimerDraft? = try Self.readTimerDraftRow(db)
        return GuestHandoffSnapshot(
            transferID: transferID,
            guestDatasetID: guestDatasetID,
            categories: categories,
            fingerprints: [:],
            entries: entries,
            tasks: tasks,
            draft: draft
        )
    }

    /// The singleton timer draft row, if any.
    private static func readTimerDraftRow(_ db: Database) throws -> RunningTimerDraft? {
        guard let row = try Row.fetchOne(db, sql: """
            SELECT * FROM timer_state WHERE id = 'singleton'
            """) else { return nil }
        let text: String? = row["activity_text"]
        let joined: String? = row["category_ids"]
        let notes: String? = row["notes"]
        let startedAt: Date? = row["started_at"]
        let status: String = row["status"]
        let plannerTaskID: String? = row["planner_task_id"]
        return RunningTimerDraft(
            activityText: text ?? "",
            categoryIDs: Self.categoryIDs(from: joined),
            notes: notes ?? "",
            startedAt: startedAt,
            status: status,
            plannerTaskID: plannerTaskID
        )
    }

    /// Releases a handoff claim before the destination commit (safe
    /// cancellation): clears the marker and lifts the retire fence so the
    /// guest dataset stays usable. Valid only while this store is still
    /// bound to the claimed guest file. The fence lifts before the marker
    /// delete (the fenced `queue` accessor would refuse the write
    /// otherwise); a failed delete re-arms the fence.
    func cancelGuestHandoffClaim() throws {
        setDatasetRetired(false)
        do {
            try queue.write { db in
                try db.execute(
                    sql: "DELETE FROM local_metadata WHERE key = ?",
                    arguments: [Self.guestHandoffClaimKey]
                )
            }
        } catch {
            setDatasetRetired(true)
            throw error
        }
    }

    /// Lifts the retire fence after a failed destination commit so the
    /// guest stays usable and enrollment is retryable. The failed import
    /// rolled back atomically (no receipt), so a retry re-claims cleanly;
    /// a retry that finds a receipt (commit landed but a later step
    /// failed) resumes retirement instead of re-importing.
    func reopenAfterFailedCommit() {
        setDatasetRetired(false)
    }

    /// The claim marker on this file, if any.
    func guestHandoffClaim() throws -> String? {
        try queue.read { db in
            try Self.metadataValue(db: db, key: Self.guestHandoffClaimKey)
        }
    }

    // MARK: - Destination import

    /// The durable adoption receipt on this (destination) file, if any.
    func adoptionReceipt() throws -> String? {
        try queue.read { db in
            try Self.metadataValue(db: db, key: Self.guestAdoptionReceiptKey)
        }
    }

    /// The guest dataset id this file adopted, if any.
    func adoptedSourceDataset() throws -> String? {
        try queue.read { db in
            try Self.metadataValue(db: db, key: Self.guestAdoptionSourceKey)
        }
    }

    /// The committed category map (guest id → destination id), or empty
    /// when this file adopted nothing.
    func adoptedCategoryMapping() throws -> [String: String] {
        try queue.read { db in
            guard let json = try Self.metadataValue(db: db, key: Self.guestAdoptionCategoryMapKey),
                  let data = json.data(using: .utf8),
                  let map = try? JSONDecoder().decode([String: String].self, from: data)
            else { return [:] }
            return map
        }
    }

    /// Appends the guest snapshot to this (destination account) file:
    /// categories (with the resolved mapping), live entries, planner tasks
    /// (appended in guest order after existing tasks), the running draft,
    /// destination outbox work, and the durable receipt — all in ONE
    /// transaction. A present receipt for the same transfer id makes this
    /// a no-op (crash recovery), so the import never runs twice.
    ///
    /// Outbox staging (existing relay contracts, no new endpoints): each
    /// imported category/entry queues its `create`; each imported task
    /// queues `create` with the imported fields plus a subsequent
    /// `complete` when already completed. Stable retry ids: operation ids
    /// derive from the transfer id + record id, so a lost-response replay
    /// converges instead of duplicating.
    func importGuestAdoption(_ adoption: GuestAdoptionImport) throws {
        try queue.write { db in
            if try Self.metadataValue(db: db, key: Self.guestAdoptionReceiptKey) == adoption.transferID {
                return
            }
            let mapping = try Self.importCategories(db, adoption: adoption)
            try Self.importEntries(db, adoption: adoption, mapping: mapping)
            try Self.importTasks(db, adoption: adoption, mapping: mapping)
            try Self.importDraft(db, adoption: adoption, mapping: mapping)
            try Self.writeAdoptionSeal(db, adoption: adoption, mapping: mapping)
        }
    }

    /// Writes the durable adoption seal in the import transaction: the
    /// category map, the receipt (re-entry with the same transfer id is a
    /// no-op), the source dataset identity (post-adoption Stop review
    /// scoping), and the initialized seed marker (no second starter set
    /// is ever layered onto an adopted catalog).
    private static func writeAdoptionSeal(
        _ db: Database,
        adoption: GuestAdoptionImport,
        mapping: [String: String]
    ) throws {
        if let data = try? JSONEncoder().encode(mapping),
           let json = String(data: data, encoding: .utf8) {
            try db.execute(
                sql: """
                    INSERT INTO local_metadata (key, value) VALUES (?, ?)
                    ON CONFLICT(key) DO UPDATE SET value = excluded.value
                    """,
                arguments: [Self.guestAdoptionCategoryMapKey, json]
            )
        }
        try db.execute(
            sql: """
                INSERT INTO local_metadata (key, value) VALUES (?, ?)
                ON CONFLICT(key) DO UPDATE SET value = excluded.value
                """,
            arguments: [Self.guestAdoptionReceiptKey, adoption.transferID]
        )
        try db.execute(
            sql: """
                INSERT INTO local_metadata (key, value) VALUES (?, ?)
                ON CONFLICT(key) DO UPDATE SET value = excluded.value
                """,
            arguments: [Self.guestAdoptionSourceKey, Self.guestIdentity(datasetID: adoption.guestDatasetID)]
        )
        if try Self.metadataValue(db: db, key: Self.categoryStartersSeededKey) == nil {
            try db.execute(
                sql: "INSERT INTO local_metadata (key, value) VALUES (?, ?)",
                arguments: [Self.categoryStartersSeededKey, "true"]
            )
        }
    }

    // MARK: - Import stages (single-transaction helpers)

    private static let guestIDPrefix = "guest_"

    /// Inserts imported categories, returning the effective mapping
    /// (guest id → row id). Pre-resolved ids win; same-id rows are kept;
    /// name collisions resolve to a deterministic distinct name under the
    /// catalog's uniqueness rules — a custom category is never silently
    /// merged onto a relay winner.
    private static func importCategories(
        _ db: Database,
        adoption: GuestAdoptionImport
    ) throws -> [String: String] {
        var byLower: [String: Category] = [:]
        var byID: [String: Category] = [:]
        for category in try Category.fetchAll(db, sql: "SELECT * FROM categories") {
            byID[category.id] = category
            byLower[category.name.lowercased()] = category
        }
        var mapping = adoption.categoryMapping
        var taken = Set(byLower.keys)
        for guest in adoption.snapshot.categories {
            if mapping[guest.id] != nil { continue }
            if byID[guest.id] != nil {
                mapping[guest.id] = guest.id
                continue
            }
            var row = guest
            let lowered = guest.name.lowercased()
            if byLower[lowered] != nil {
                row.name = distinctAdoptionName(base: guest.name, takenLowercased: taken)
            }
            taken.insert(row.name.lowercased())
            try db.execute(
                sql: """
                    INSERT INTO categories (id, name, icon, created_at, updated_at)
                    VALUES (?, ?, ?, ?, ?)
                    ON CONFLICT(id) DO UPDATE SET
                        name = excluded.name,
                        icon = excluded.icon,
                        updated_at = excluded.updated_at
                    """,
                arguments: [row.id, row.name, row.icon, row.createdAt, row.updatedAt]
            )
            try Self.enqueueOutbox(db: db, resource: "category", recordID: row.id,
                                   op: "create", payload: row)
            byID[row.id] = row
            byLower[row.name.lowercased()] = row
            mapping[guest.id] = row.id
        }
        return mapping
    }

    /// Inserts imported entries with mapped category joins plus one
    /// `create` outbox row each. Stable identities: ids and timestamps are
    /// preserved, so normal sync converges them exactly once.
    private static func importEntries(
        _ db: Database,
        adoption: GuestAdoptionImport,
        mapping: [String: String]
    ) throws {
        for entry in adoption.snapshot.entries {
            let mappedIDs = deduplicate(entry.categoryIDs.compactMap { mapping[$0] })
            var row = entry
            row.categoryIDs = mappedIDs
            try db.execute(
                sql: """
                    INSERT INTO entries (id, activity_text, notes, started_at, ended_at, duration_seconds,
                                         created_at, updated_at)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                    ON CONFLICT(id) DO UPDATE SET
                        activity_text = excluded.activity_text,
                        notes = excluded.notes,
                        started_at = excluded.started_at,
                        ended_at = excluded.ended_at,
                        duration_seconds = excluded.duration_seconds,
                        updated_at = excluded.updated_at
                    """,
                arguments: [
                    row.id, row.activityText, row.notes, row.startedAt,
                    row.endedAt, row.durationSeconds, row.createdAt, row.updatedAt,
                ]
            )
            try Self.replaceEntryCategories(db: db, entryID: row.id, categoryIDs: mappedIDs)
            try Self.enqueueOutbox(db: db, resource: "entry", recordID: row.id,
                                   op: "create", payload: row)
        }
    }

    /// Appends imported tasks in guest order after existing destination
    /// tasks (existing order untouched), preserving status, civil
    /// completion dates, notes, and mapped category sets. Each task queues
    /// `create` with the imported fields; an already-completed task queues
    /// a subsequent `complete` — the same client create + separate
    /// complete the planner uses, with transfer-derived stable retry ids.
    private static func importTasks(
        _ db: Database,
        adoption: GuestAdoptionImport,
        mapping: [String: String]
    ) throws {
        var maxKey: String? = try String.fetchOne(db, sql: """
            SELECT MAX(position_key) FROM planner_tasks
            """)
        for task in adoption.snapshot.tasks {
            if let current = maxKey {
                guard let next = PlannerPositionKey.allocate(before: current, after: nil) else {
                    throw AdoptionImportError.positionSpaceExhausted
                }
                maxKey = next
            } else {
                maxKey = PlannerPositionKey.initial
            }
            guard let key = maxKey else {
                throw AdoptionImportError.positionSpaceExhausted
            }
            var row = task
            row.positionKey = key
            row.categoryIDs = deduplicate(task.categoryIDs.compactMap { mapping[$0] })
            try Self.upsertPlannerTask(db, row)
            try Self.enqueueOutbox(db: db, resource: Self.plannerResource, recordID: row.id,
                                   op: "create", payload: PlannerOperationPayload(
                                       operationID: "\(adoption.transferID):\(row.id):create",
                                       taskID: row.id, intent: PlannerIntent.create.rawValue,
                                       name: row.name, positionKey: row.positionKey,
                                       categoryIDs: row.categoryIDs.isEmpty ? nil : row.categoryIDs,
                                       notes: row.notes.isEmpty ? nil : row.notes
                                   ))
            if let completedOn = row.completedOn {
                try db.execute(
                    sql: """
                        UPDATE planner_tasks SET completed_on = ?, updated_at = ?
                        WHERE id = ? AND completed_on IS NULL
                        """,
                    arguments: [completedOn, row.updatedAt, row.id]
                )
                try Self.enqueueOutbox(db: db, resource: Self.plannerResource, recordID: row.id,
                                       op: "update", payload: PlannerOperationPayload(
                                           operationID: "\(adoption.transferID):\(row.id):complete",
                                           taskID: row.id, intent: PlannerIntent.complete.rawValue,
                                           completedOn: completedOn
                                       ))
            }
        }
    }

    /// Transfers the running draft with mapped categories and its planner
    /// link (task ids are preserved, so the link survives). A conflicting
    /// destination draft is stashed as the dormant draft — retained
    /// privately for explicit account-only resume after the continued run
    /// ends, never auto-started or exposed to the guest.
    private static func importDraft(
        _ db: Database,
        adoption: GuestAdoptionImport,
        mapping: [String: String]
    ) throws {
        guard var draft = adoption.snapshot.draft, draft.startedAt != nil else { return }
        draft.categoryIDs = deduplicate(draft.categoryIDs.compactMap { mapping[$0] })
        try Self.stashDestinationDraft(db)
        try Self.writeTimerDraftRow(db, draft: draft)
    }

    /// Stashes the destination's active draft as the dormant draft before
    /// the guest run overwrites it — retained privately for explicit
    /// account-only resume, never auto-started.
    private static func stashDestinationDraft(_ db: Database) throws {
        guard let existing = try Row.fetchOne(db, sql: """
            SELECT * FROM timer_state WHERE id = 'singleton'
            """) else { return }
        let text: String? = existing["activity_text"]
        let joined: String? = existing["category_ids"]
        let notes: String? = existing["notes"]
        let startedAt: Date? = existing["started_at"]
        let status: String? = existing["status"]
        let plannerTaskID: String? = existing["planner_task_id"]
        let dormant = RunningTimerDraft(
            activityText: text ?? "",
            categoryIDs: categoryIDs(from: joined),
            notes: notes ?? "",
            startedAt: startedAt,
            status: status ?? "running",
            plannerTaskID: plannerTaskID
        )
        if let data = try? JSONEncoder().encode(dormant),
           let json = String(data: data, encoding: .utf8) {
            try db.execute(
                sql: """
                    INSERT INTO local_metadata (key, value) VALUES (?, ?)
                    ON CONFLICT(key) DO UPDATE SET value = excluded.value
                    """,
                arguments: [Self.dormantTimerDraftKey, json]
            )
        }
    }

    /// Writes the transferred run as the destination's active draft,
    /// preserving the snapshot's status verbatim (never silently
    /// promoting a non-running draft to `running` across the handoff).
    private static func writeTimerDraftRow(_ db: Database, draft: RunningTimerDraft) throws {
        try db.execute(
            sql: """
                INSERT INTO timer_state (id, activity_text, category_ids, notes, started_at, status, planner_task_id)
                VALUES ('singleton', ?, ?, ?, ?, ?, ?)
                ON CONFLICT(id) DO UPDATE SET
                    activity_text = excluded.activity_text,
                    category_ids = excluded.category_ids,
                    notes = excluded.notes,
                    started_at = excluded.started_at,
                    status = excluded.status,
                    planner_task_id = excluded.planner_task_id
                """,
            arguments: [
                draft.activityText,
                deduplicate(draft.categoryIDs).joined(separator: ","),
                draft.notes,
                draft.startedAt,
                draft.status,
                draft.plannerTaskID,
            ]
        )
    }

    /// Whether `identity` names the bound dataset — directly, or as the
    /// retired guest this account adopted. A Stop that committed in the
    /// guest file just before the handoff keeps its post-stop notes review
    /// scoped to the adopted entry instead of losing the decision.
    /// A nil identity matches only an unbound store (the pre-adoption
    /// `boundUserID` equality contract, preserved verbatim).
    func ownsDataset(_ identity: String?) throws -> Bool {
        if boundUserID == identity { return true }
        guard let identity, !identity.isEmpty else { return false }
        return try adoptedSourceDataset() == identity
    }

    /// The dormant account draft stashed when adoption overwrote a
    /// destination draft, if any. Explicit resume only (see
    /// `resumeDormantTimerDraft`).
    func dormantTimerDraft() throws -> RunningTimerDraft? {
        try queue.read { db in
            guard let json = try Self.metadataValue(db: db, key: Self.dormantTimerDraftKey),
                  let data = json.data(using: .utf8)
            else { return nil }
            return try? JSONDecoder().decode(RunningTimerDraft.self, from: data)
        }
    }

    /// Restores the dormant draft as the active run. No-op when a run is
    /// already active or no dormant draft exists.
    func resumeDormantTimerDraft() throws -> Bool {
        try queue.write { db in
            let active = try Row.fetchOne(db, sql: """
                SELECT 1 FROM timer_state WHERE id = 'singleton'
                """)
            guard active == nil else { return false }
            guard let json = try Self.metadataValue(db: db, key: Self.dormantTimerDraftKey),
                  let data = json.data(using: .utf8),
                  let dormant = try? JSONDecoder().decode(RunningTimerDraft.self, from: data)
            else { return false }
            try db.execute(
                sql: """
                    INSERT INTO timer_state (id, activity_text, category_ids, notes, started_at, status, planner_task_id)
                    VALUES ('singleton', ?, ?, ?, ?, ?, ?)
                    """,
                arguments: [
                    dormant.activityText,
                    Self.deduplicate(dormant.categoryIDs).joined(separator: ","),
                    dormant.notes,
                    dormant.startedAt,
                    dormant.status,
                    dormant.plannerTaskID,
                ]
            )
            try db.execute(
                sql: "DELETE FROM local_metadata WHERE key = ?",
                arguments: [Self.dormantTimerDraftKey]
            )
            return true
        }
    }

    /// A deterministic distinct name under the catalog's uniqueness rules:
    /// `base`, else `base (2)`, `base (3)`, … truncated to the 60-character
    /// catalog limit. Comparison is case-insensitive (the normalized-name
    /// unique index).
    static func distinctAdoptionName(base: String, takenLowercased: Set<String>) -> String {
        let trimmed = CategoryName.normalized(base)
        guard !trimmed.isEmpty else { return trimmed }
        if !takenLowercased.contains(trimmed.lowercased()) { return trimmed }
        var counter = 2
        while true {
            let suffix = " (\(counter))"
            let stem = String(trimmed.prefix(CategoryName.maxLength - suffix.count))
            let candidate = stem + suffix
            if !takenLowercased.contains(candidate.lowercased()) { return candidate }
            counter += 1
        }
    }

    /// Deletes a retired guest dataset file (plus sidecars), never touching
    /// any account file. Missing files are success.
    static func eraseGuest(datasetID: String, in baseURL: URL? = nil) throws {
        let sanitized = try Self.sanitizedUserID(datasetID)
        try Self.removeDatabaseFiles(at: Self.guestDatabaseURL(datasetID: sanitized, in: baseURL))
    }
}

/// Import failures (optional-account-sync). The single transaction rolls
/// back on any of these, leaving the destination untouched for retry.
enum AdoptionImportError: Error, Equatable {
    /// The destination position-key space is exhausted (practically
    /// unreachable: ~500k appends from the initial key in either
    /// direction per the allocator contract).
    case positionSpaceExhausted
}
