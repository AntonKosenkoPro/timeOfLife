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

    /// Stable content hash binding the adoption to the exact imported
    /// snapshot (optional-account-sync): crash recovery re-uses the transfer
    /// id, so the receipt alone cannot distinguish "same snapshot, skip"
    /// from "new post-crash writes, re-import". Order-stable over record
    /// identities, update timestamps, and the draft — equality only, never
    /// secrecy.
    var contentHash: String {
        var parts: [String] = ["v1"]
        parts.append("categories:\(categories.count)")
        for category in categories.sorted(by: { $0.id < $1.id }) {
            parts.append("\(category.id)|\(category.name)|\(category.icon)|\(category.updatedAt.timeIntervalSinceReferenceDate)")
        }
        parts.append("entries:\(entries.count)")
        for entry in entries.sorted(by: { $0.id < $1.id }) {
            let cats = entry.categoryIDs.joined(separator: ",")
            parts.append("\(entry.id)|\(entry.activityText)|\(entry.updatedAt.timeIntervalSinceReferenceDate)|\(entry.startedAt.timeIntervalSinceReferenceDate)|\(entry.endedAt?.timeIntervalSinceReferenceDate ?? 0)|\(cats)")
        }
        parts.append("tasks:\(tasks.count)")
        for task in tasks.sorted(by: { $0.id < $1.id }) {
            let cats = task.categoryIDs.joined(separator: ",")
            parts.append("\(task.id)|\(task.name)|\(task.updatedAt.timeIntervalSinceReferenceDate)|\(task.positionKey)|\(task.completedOn ?? "")|\(cats)")
        }
        if let draft {
            let cats = draft.categoryIDs.joined(separator: ",")
            parts.append("draft|\(draft.activityText)|\(draft.notes)|\(draft.startedAt?.timeIntervalSinceReferenceDate ?? 0)|\(draft.status)|\(draft.plannerTaskID ?? "")|\(cats)")
        } else {
            parts.append("draft|-")
        }
        return parts.joined(separator: "\n")
    }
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
    /// Destination-side snapshot hash (see `GuestHandoffSnapshot.contentHash`):
    /// the exact snapshot the receipt covers. Crash recovery re-uses the
    /// transfer id; a receipt whose hash differs from the presented snapshot
    /// means post-crash guest writes exist, and the import re-runs (upserts
    /// converge) instead of skipping them. A receipt with a matching hash is
    /// a no-op re-entry.
    static let guestAdoptionReceiptHashKey = "guest_adoption_receipt_hash"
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
        // Crash recovery: `bind()` keeps a stale retire fence up when the
        // claim marker survived a crash — that fence would refuse this very
        // write. Lift it first: no suspension point follows before the
        // transaction below, so no tracker mutation can slip between the
        // lift and the re-claim, and the transaction re-arms the fence.
        setDatasetRetired(false)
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

    /// The claim marker on this file, if any. Refused while the retire
    /// fence is up (use `peekGuestHandoffClaim()` for crash recovery, which
    /// must read the marker that caused the fence).
    func guestHandoffClaim() throws -> String? {
        try queue.read { db in
            try Self.metadataValue(db: db, key: Self.guestHandoffClaimKey)
        }
    }

    /// Reads the claim marker bypassing the retire fence (crash recovery
    /// only): `bind()` keeps the fence up exactly when the marker survived
    /// a crash, so the fenced `queue` accessor would refuse the read that
    /// decides whether to release the claim. Read-only — never a tracker
    /// mutation — and nil when unbound. A parked (suspended) queue reads as
    /// nil; the caller then fails closed through its normal path.
    func peekGuestHandoffClaim() -> String? {
        peekMetadataValueIgnoringRetire(key: Self.guestHandoffClaimKey)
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
    /// transaction. A present receipt for the same transfer id AND the same
    /// snapshot hash makes this a no-op (crash recovery), so the import
    /// never runs twice for the same snapshot. A receipt with a DIFFERENT
    /// hash means post-crash guest writes exist (the claim snapshot grew
    /// after the first import committed): the import re-runs and the upserts
    /// converge the new rows — changed rows are never skipped and the guest
    /// file is never deleted under them.
    ///
    /// Termination caveat (documented, fail-safe direction): rows deleted in
    /// the guest AFTER the first import committed stay deleted in the guest
    /// but are NOT removed from the destination on re-import (the import
    /// only upserts the presented snapshot and must never delete
    /// destination rows by id — ids are shared with genuine account data).
    /// A post-crash guest deletion of an already-imported row can therefore
    /// resurrect that row in the account. New and edited rows always
    /// converge; nothing written post-crash is ever lost.
    ///
    /// Outbox staging (existing relay contracts, no new endpoints): each
    /// imported category/entry queues its `create`; each imported task
    /// queues `create` with the imported fields plus a subsequent
    /// `complete` when already completed. Stable retry ids: operation ids
    /// derive from the transfer id + record id, so a lost-response replay
    /// converges instead of duplicating.
    ///
    /// Destination-only: throws `notBound` on a guest-bound store, so this
    /// can never stage guest rows for relay.
    func importGuestAdoption(_ adoption: GuestAdoptionImport) throws {
        // Destination-binding guard (chokepoint): a guest-bound store must
        // never stage relay work. Captured for the staging helpers below —
        // every outbox row they write passes the syncable gate.
        guard !isGuestBound else { throw LocalStoreError.notBound }
        let guestBound = isGuestBound
        let snapshotHash = adoption.snapshot.contentHash
        try queue.write { db in
            let receiptMatches = try Self.metadataValue(db: db, key: Self.guestAdoptionReceiptKey) == adoption.transferID
            let hashMatches = try Self.metadataValue(db: db, key: Self.guestAdoptionReceiptHashKey) == snapshotHash
            if receiptMatches, hashMatches {
                return
            }
            // First import for this transfer only while no receipt names it:
            // a re-import (receipt present, hash differs) converges without
            // re-stashing, so the previously imported run never overwrites
            // the real dormant draft.
            let isFirstImport = !receiptMatches
            let mapping = try Self.importCategories(db, adoption: adoption, guestBound: guestBound)
            try Self.importEntries(db, adoption: adoption, mapping: mapping, guestBound: guestBound)
            try Self.importTasks(db, adoption: adoption, mapping: mapping, guestBound: guestBound)
            try Self.importDraft(db, adoption: adoption, mapping: mapping, isFirstImport: isFirstImport)
            try Self.writeAdoptionSeal(db, adoption: adoption, snapshotHash: snapshotHash, mapping: mapping)
        }
    }

    /// Writes the durable adoption seal in the import transaction: the
    /// category map, the receipt (re-entry with the same transfer id AND
    /// snapshot hash is a no-op), the receipt's snapshot hash (a receipt
    /// with a different hash re-imports instead of skipping), the source
    /// dataset identity (post-adoption Stop review scoping), and the
    /// initialized seed marker (no second starter set is ever layered onto
    /// an adopted catalog).
    private static func writeAdoptionSeal(
        _ db: Database,
        adoption: GuestAdoptionImport,
        snapshotHash: String,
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
            arguments: [Self.guestAdoptionReceiptHashKey, snapshotHash]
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

    /// Single-transaction staging gate for adoption imports
    /// (optional-account-sync): the chokepoint equivalent of
    /// `enqueueSyncableOutbox` for these static single-transaction helpers,
    /// which cannot call the instance gate from a `queue.write` closure.
    /// `importGuestAdoption` guarantees the destination binding at entry
    /// (guest bindings throw `notBound` before any write); the flag is
    /// threaded so every staged row still passes an explicit binding check.
    private static func enqueueAdoptionOutbox(
        db: Database,
        guestBound: Bool,
        resource: String,
        recordID: String,
        op: String,
        payload: (any Encodable)?
    ) throws {
        guard !guestBound else { throw LocalStoreError.notBound }
        try Self.enqueueOutbox(db: db, resource: resource, recordID: recordID, op: op, payload: payload)
    }

    /// Inserts imported categories, returning the effective mapping
    /// (guest id → row id). Pre-resolved ids win; same-id rows converge
    /// in place on re-import (never skipped); name collisions resolve to
    /// a deterministic distinct name under the catalog's uniqueness
    /// rules — a custom category is never silently merged onto a relay
    /// winner.
    private static func importCategories(
        _ db: Database,
        adoption: GuestAdoptionImport,
        guestBound: Bool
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
            if let existing = byID[guest.id] {
                // Re-import convergence: a post-crash edit to an
                // already-imported row must converge instead of being
                // skipped (the receipt hash covers name/icon/updated_at,
                // so any edit re-presents the row). The row's own current
                // name is excluded from the taken set so an unchanged
                // name never reads as a collision.
                mapping[guest.id] = existing.id
                var takenWithoutSelf = taken
                takenWithoutSelf.remove(existing.name.lowercased())
                let converged = try Self.convergedImportRow(
                    db, guest: guest, existing: existing,
                    taken: takenWithoutSelf, guestBound: guestBound
                )
                taken.insert(converged.name.lowercased())
                byID[existing.id] = converged
                byLower[converged.name.lowercased()] = converged
                continue
            }
            let row = try Self.insertedImportRow(
                db, guest: guest, taken: taken, guestBound: guestBound
            )
            taken.insert(row.name.lowercased())
            byID[row.id] = row
            byLower[row.name.lowercased()] = row
            mapping[guest.id] = row.id
        }
        return mapping
    }

    /// Inserts one new imported category with its relay `create` outbox row,
    /// resolving name collisions to a deterministic distinct name. Extracted
    /// so `importCategories` stays within the function-body limit.
    private static func insertedImportRow(
        _ db: Database,
        guest: Category,
        taken: Set<String>,
        guestBound: Bool
    ) throws -> Category {
        var row = guest
        if taken.contains(guest.name.lowercased()) {
            row.name = distinctAdoptionName(base: guest.name, takenLowercased: taken)
        }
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
        try Self.enqueueAdoptionOutbox(
            db: db,
            guestBound: guestBound,
            resource: "category",
            recordID: row.id,
            op: "create",
            payload: row
        )
        return row
    }

    /// Converges one already-imported category on re-import: upserts the
    /// guest's post-crash name/icon/updated_at onto the existing row and
    /// stages a relay `update` (the first import already staged the
    /// `create`, so the operations stay ordered). The row keeps its
    /// previously resolved name when the guest's edited name collides with
    /// another destination row — it is never re-renamed or merged.
    /// `taken` must exclude the row's own current name (the caller does
    /// that), so an unchanged name never reads as a collision.
    private static func convergedImportRow(
        _ db: Database,
        guest: Category,
        existing: Category,
        taken: Set<String>,
        guestBound: Bool
    ) throws -> Category {
        var converged = guest
        if taken.contains(guest.name.lowercased()) {
            converged.name = existing.name
        }
        try db.execute(
            sql: """
                UPDATE categories SET name = ?, icon = ?, updated_at = ?
                WHERE id = ?
                """,
            arguments: [converged.name, converged.icon, converged.updatedAt, existing.id]
        )
        try Self.enqueueAdoptionOutbox(
            db: db,
            guestBound: guestBound,
            resource: "category",
            recordID: existing.id,
            op: "update",
            payload: converged
        )
        return converged
    }

    /// Inserts imported entries with mapped category joins plus one
    /// `create` outbox row each. Stable identities: ids and timestamps are
    /// preserved, so normal sync converges them exactly once.
    private static func importEntries(
        _ db: Database,
        adoption: GuestAdoptionImport,
        mapping: [String: String],
        guestBound: Bool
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
            try Self.enqueueAdoptionOutbox(
                db: db,
                guestBound: guestBound,
                resource: "entry",
                recordID: row.id,
                op: "create",
                payload: row
            )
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
        mapping: [String: String],
        guestBound: Bool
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
            try Self.insertAdoptedTask(db, row: row, transferID: adoption.transferID, guestBound: guestBound)
        }
    }

    /// Inserts one adopted task with its outbox work: `create` with the
    /// imported fields, plus a subsequent `complete` when already completed
    /// (the same client create + separate complete the planner uses, with
    /// transfer-derived stable retry ids). Extracted so `importTasks` stays
    /// within the function-body limit.
    private static func insertAdoptedTask(
        _ db: Database,
        row: PlannerTask,
        transferID: String,
        guestBound: Bool
    ) throws {
        try Self.upsertPlannerTask(db, row)
        try Self.enqueueAdoptionOutbox(
            db: db,
            guestBound: guestBound,
            resource: Self.plannerResource,
            recordID: row.id,
            op: "create",
            payload: PlannerOperationPayload(
                operationID: "\(transferID):\(row.id):create",
                taskID: row.id, intent: PlannerIntent.create.rawValue,
                name: row.name, positionKey: row.positionKey,
                categoryIDs: row.categoryIDs.isEmpty ? nil : row.categoryIDs,
                notes: row.notes.isEmpty ? nil : row.notes
            )
        )
        if let completedOn = row.completedOn {
            try db.execute(
                sql: """
                    UPDATE planner_tasks SET completed_on = ?, updated_at = ?
                    WHERE id = ? AND completed_on IS NULL
                    """,
                arguments: [completedOn, row.updatedAt, row.id]
            )
            try Self.enqueueAdoptionOutbox(
                db: db,
                guestBound: guestBound,
                resource: Self.plannerResource,
                recordID: row.id,
                op: "update",
                payload: PlannerOperationPayload(
                    operationID: "\(transferID):\(row.id):complete",
                    taskID: row.id, intent: PlannerIntent.complete.rawValue,
                    completedOn: completedOn
                )
            )
        }
    }
    /// Transfers the running draft with mapped categories and its planner
    /// link (task ids are preserved, so the link survives). A conflicting
    /// destination draft is stashed as the dormant draft — retained
    /// privately for explicit account-only resume after the continued run
    /// ends, never auto-started or exposed to the guest. The stash runs on
    /// the first import only: a re-import's active row is the previously
    /// imported guest run, and re-stashing would overwrite the real dormant
    /// run. When a re-imported snapshot carries no draft, the imported
    /// active run is cleared instead of lingering as a phantom timer.
    private static func importDraft(
        _ db: Database,
        adoption: GuestAdoptionImport,
        mapping: [String: String],
        isFirstImport: Bool
    ) throws {
        guard let draft = adoption.snapshot.draft, draft.startedAt != nil else {
            if !isFirstImport { try Self.clearTimerDraftRow(db) }
            return
        }
        var mapped = draft
        mapped.categoryIDs = deduplicate(draft.categoryIDs.compactMap { mapping[$0] })
        if isFirstImport { try Self.stashDestinationDraft(db) }
        try Self.writeTimerDraftRow(db, draft: mapped)
    }

    /// Deletes the singleton timer row (re-import convergence only): the
    /// guest stopped the run after the first import committed, so the
    /// imported active run must not linger as a phantom timer.
    private static func clearTimerDraftRow(_ db: Database) throws {
        try db.execute(sql: "DELETE FROM timer_state WHERE id = 'singleton'")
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
