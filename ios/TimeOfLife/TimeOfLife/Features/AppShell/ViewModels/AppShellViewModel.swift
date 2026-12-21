import Foundation
import Combine

/// One push on a tab's navigation path (per-tab-navigation-paths).
///
/// `entry` carries the tapped History entry snapshot for the pushed unified
/// entry form (every saved entry opens EDIT); `namePicker`
/// carries the Track draft snapshot for the pushed shared picker and
/// `notesEditor` the running draft's notes snapshot for the pushed notes
/// page (completion closures resolve at the destination from the owning
/// tab's view model, so the route itself stays a value). `categoryEditor`
/// carries nothing for the pushed inline category editor (create mode only;
/// completions likewise resolve at the destination). Profile is NOT a route:
/// it presents as a sheet over the shell (add-wide-screen-layouts — the
/// native tab-app convention, with no push-transition title jump). Remaining
/// caller-local `NavigationLink`s (Manage Categories from Profile, pickers
/// inside the entry form and sheets) always sit under a non-empty path or
/// outside any tab bar, so every push past a tab root is path-observed.
/// Path-driven pushes (entry, the Track name picker, notes, planner, and
/// category-editor routes) hide the tab bar through the owning stack's
/// path-driven visibility (app-shell "Tab bar hidden on pushed destinations");
/// only destinations reached through caller-local links (Manage Categories
/// from Profile, pickers inside the entry form and sheets — always under
/// a non-empty path or outside any tab bar) keep their own agreeing
/// backstop modifiers.
enum ShellRoute: Hashable {
    case entry(TimeEntry)
    case namePicker(initialText: String)
    case notesEditor(initialText: String, entryName: String)
    /// Post-stop notes review (preserve-running-notes-on-live-stop): pushed
    /// only when the running editor is no longer open (the open editor page
    /// itself is the review surface otherwise). Carries no payload — the
    /// destination reads the retained text and entry identity from the
    /// owning tab's view model, so the route itself stays a value
    /// (namePicker precedent).
    case notesReview
    /// Inline category creation from the running-tag row
    /// (inline-category-creation): create mode only, no payload — completions
    /// resolve at the destination from the owning tab's view model, so the
    /// route itself stays a value (namePicker precedent).
    case categoryEditor
    /// The Today day-planner (add-day-planner): pushed onto the Track
    /// navigation stack from the toolbar progress control. No payload — the
    /// destination reads the owning tab's planner view model, so the route
    /// itself stays a value (namePicker precedent).
    case planner

    /// Whether this route is the running-notes editor page (its pop without
    /// a stop resolving it abandons the tracked typing).
    var isNotesEditor: Bool {
        if case .notesEditor = self { return true }
        return false
    }
}

/// View model for the app shell (app-shell spec): owns the selected
/// destination and one independent navigation path per tab.
@MainActor
final class AppShellViewModel: ObservableObject {
    enum Tab: Hashable {
        case track
        case history
        case insights

        /// The adjacent tab in declaration order (add-tab-swipe-navigation):
        /// forward (left swipe) advances, backward (right swipe) retreats.
        /// The ends have no neighbor — outward swipes never wrap.
        func neighbor(toward direction: TabSwipeDirection) -> Tab? {
            switch (self, direction) {
            case (.track, .forward): return .history
            case (.history, .forward): return .insights
            case (.history, .backward): return .track
            case (.insights, .backward): return .history
            default: return nil
            }
        }
    }

    @Published var selectedTab: Tab = .track
    /// One independent push state per tab (per-tab-navigation-paths): pushing
    /// a History entry on one tab never pre-pushes it on the others. Each
    /// tab's `NavigationStack(path:)` binds to its own path. Profile never
    /// touches a path — it presents as one sheet over the shell.
    @Published var trackPath: [ShellRoute] = []
    @Published var historyPath: [ShellRoute] = []
    @Published var insightsPath: [ShellRoute] = []
    /// Whether the Profile sheet is presented over the shell
    /// (add-wide-screen-layouts): one presentation for every tab — opening
    /// Profile never touches a tab path, so there is no per-tab Profile
    /// state and no push-transition title jump. Idempotent by nature:
    /// re-setting true while presented is a no-op.
    @Published var isProfilePresented = false

    /// Presents the Profile sheet over the shell. Never changes the selected
    /// tab and never touches a tab path.
    func openProfile() {
        isProfilePresented = true
    }

    /// Commits a completed tab swipe (add-tab-swipe-navigation): the single
    /// routing point for swipe selection, rechecking the source at release so
    /// a stale or superseded drag cannot switch. Assigns exactly once on
    /// success and never assigns the current value (a redundant publish
    /// would retrigger the shell's Track reload). Paths, timer state and the
    /// reload/link handlers keep their existing owners; returns whether the
    /// switch happened.
    @discardableResult
    func selectAdjacentTab(from source: Tab, toward direction: TabSwipeDirection) -> Bool {
        guard selectedTab == source,
              !isProfilePresented,
              !Self.isTabBarHidden(path: path(for: source)),
              let neighbor = source.neighbor(toward: direction)
        else { return false }
        selectedTab = neighbor
        return true
    }

    private func path(for tab: Tab) -> [ShellRoute] {
        switch tab {
        case .track: return trackPath
        case .history: return historyPath
        case .insights: return insightsPath
        }
    }

    /// Whether a tab's stack hides the tab bar (fix-tab-bar-return-jump):
    /// the bar shows iff the tab sits at its root. Every push past a tab
    /// root is path-observed (path-driven pushes plus the Track name picker
    /// route; remaining caller-local links always sit under a non-empty
    /// path or outside any tab bar), so a stack-level declaration never
    /// disagrees with a destination backstop. Pure function of depth —
    /// unit-tested, no view state involved.
    static func isTabBarHidden(path: [ShellRoute]) -> Bool {
        !path.isEmpty
    }

    /// Post-stop notes route lifecycle (preserve-running-notes-on-live-stop):
    /// the effect of a track-path transition given the retained session
    /// state. Pure function of the transition — unit-tested, no view state
    /// involved; the shell applies the result to the owning tab view model.
    enum TrackNotesRouteEffect: Equatable {
        /// The running editor popped with no pending decision: abandon the
        /// tracked typing (ordinary running-editor cancel semantics).
        case editorClosed
        /// X/back from a review surface, or the pushed review page popped:
        /// discard the unconfirmed edits (the entry keeps confirmed notes).
        case discardReview
        /// No session effect for this transition.
        case noEffect
    }

    /// Maps a track-path transition to its session effect:
    /// - the running editor popping with no pending decision abandons the
    ///   tracked typing;
    /// - X/back from a review surface (the kept-open editor bound to review,
    ///   or the pushed review page) discards the unconfirmed edits;
    /// - a still-awaiting decision survives an editor pop (Review re-pushes
    ///   the review page when the editor is gone).
    static func notesRouteEffect(
        oldPath: [ShellRoute],
        newPath: [ShellRoute],
        hasPendingReview: Bool,
        isReviewing: Bool
    ) -> TrackNotesRouteEffect {
        let hadEditor = oldPath.contains { $0.isNotesEditor }
        let hasEditor = newPath.contains { $0.isNotesEditor }
        if hadEditor, !hasEditor {
            if hasPendingReview, isReviewing { return .discardReview }
            if !hasPendingReview { return .editorClosed }
            return .noEffect
        }
        let hadReview = oldPath.contains(.notesReview)
        let hasReview = newPath.contains(.notesReview)
        if hadReview, !hasReview, hasPendingReview { return .discardReview }
        return .noEffect
    }
}
