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
    /// account" action only): generates a new id, persists it, and
    /// publishes it.
    @discardableResult
    func chooseNewGuest() -> String {
        let id = generateID()
        defaults.set(id, forKey: Self.datasetIDKey)
        currentGuestDatasetID = id
        return id
    }

    /// Retires the guest choice after successful adoption: the file is
    /// deleted by the coordinator, and the key must not resurrect it.
    func retire() {
        defaults.removeObject(forKey: Self.datasetIDKey)
        currentGuestDatasetID = nil
    }

    static let datasetIDKey = "com.timeoflife.guest.datasetID"
}
