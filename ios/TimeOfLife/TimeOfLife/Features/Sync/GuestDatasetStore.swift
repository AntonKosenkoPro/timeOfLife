import Foundation

/// Persists the local-only dataset choice (optional-account-sync): the
/// guest dataset id selected via Welcome's "Continue without an account".
/// Stored in App Group UserDefaults so relaunch restores the same guest
/// dataset without showing Welcome again. Account files are untouched —
/// this key names only guest datasets, and adoption retires it.
///
/// No secrets here: dataset ids are random local UUIDs, never credentials.
@MainActor
final class GuestDatasetStore: ObservableObject {
    /// The persisted guest dataset id (`nil` = no guest chosen yet, or the
    /// guest was adopted/retired).
    @Published private(set) var currentGuestDatasetID: String?

    private let defaults: UserDefaults
    private let generateID: () -> String

    init(
        defaults: UserDefaults? = nil,
        generateID: @escaping () -> String = { UUID().uuidString.lowercased() }
    ) {
        // Nil defaults (tests, previews, ad-hoc graphs) get an ephemeral
        // suite: the guest choice must never leak into the shared App Group
        // outside the production graph, which passes its suite explicitly.
        // A nil suite creation (invalid/reserved name, sandbox limits)
        // falls back to `.standard` instead of crashing: dataset ids are
        // random local UUIDs, never credentials, so an ephemeral fallback
        // only risks re-choosing, never data loss.
        let resolved = defaults
            ?? UserDefaults(suiteName: "test-\(UUID().uuidString)")
            ?? UserDefaults.standard
        self.defaults = resolved
        self.generateID = generateID
        self.currentGuestDatasetID = resolved.string(forKey: Self.datasetIDKey)
    }

    /// Chooses a fresh guest dataset (Welcome's "Continue without an
    /// account" action only): returns the already-persisted choice when one
    /// exists (re-choosing after sign-out restores the existing guest file
    /// instead of orphaning it on disk), otherwise generates a new id,
    /// persists it, and publishes it.
    @discardableResult
    func chooseNewGuest() -> String {
        if let existing = currentGuestDatasetID { return existing }
        let id = generateID()
        defaults.set(id, forKey: Self.datasetIDKey)
        currentGuestDatasetID = id
        return id
    }

    /// Retries guest files orphaned by failed adoption cleanups
    /// (optional-account-sync): `completeAdoption` stashes the dataset id
    /// here when the post-commit guest-file removal fails, so a later
    /// sweep (`AppContainer.sweepPendingGuestCleanups`) can delete it
    /// instead of leaking the local-only database permanently.
    func stashPendingCleanup(_ datasetID: String) {
        var ids = pendingCleanupIDs
        if !ids.contains(datasetID) {
            ids.append(datasetID)
        }
        defaults.set(ids, forKey: Self.pendingCleanupKey)
    }

    /// The stashed orphaned guest dataset ids, in stash order.
    var pendingCleanupIDs: [String] {
        (defaults.array(forKey: Self.pendingCleanupKey) as? [String]) ?? []
    }

    /// Drops one id from the pending-cleanup list after its file is gone.
    func clearPendingCleanup(_ datasetID: String) {
        defaults.set(pendingCleanupIDs.filter { $0 != datasetID }, forKey: Self.pendingCleanupKey)
    }

    /// Retires the guest choice after successful adoption: the file is
    /// deleted by the coordinator, and the key must not resurrect it.
    func retire() {
        defaults.removeObject(forKey: Self.datasetIDKey)
        currentGuestDatasetID = nil
    }

    static let datasetIDKey = "com.timeoflife.guest.datasetID"
    /// Persisted orphaned guest ids awaiting a deferred file-removal retry.
    static let pendingCleanupKey = "com.timeoflife.guest.pendingCleanupIDs"
}
