import SwiftUI

/// The wide Track layout (add-wide-screen-layouts): the full Today planner
/// on the left for planning and the existing timer on the right for tracking.
/// Both panes share the shell-owned view models, so there is exactly one live
/// timer and one planner snapshot — collapsing back to a single column loses
/// no run, draft, or editor state. Progress appears only in the planner pane
/// header while both panes are visible; the toolbar control stays hidden.
struct WideTrackView: View {
    @ObservedObject var trackVM: TrackViewModel
    @ObservedObject var plannerVM: PlannerViewModel
    var onOpenNamePicker: () -> Void = {}
    var onOpenNotesEditor: () -> Void = {}
    var onOpenCategoryEditor: () -> Void = {}
    var onStartActive: () -> Void = {}
    /// Adjacent-tab swipe on the timer pane only (add-tab-swipe-navigation):
    /// attached to `TrackContent`, never the enclosing split, so the
    /// embedded planner pane keeps every task gesture. Nil in previews.
    var tabSwipeConfiguration: TabSwipeConfiguration?

    var body: some View {
        HStack(spacing: 0) {
            PlannerView(vm: plannerVM, onStartActive: onStartActive, isEmbedded: true)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            TrackContent(
                vm: trackVM,
                onOpenNamePicker: onOpenNamePicker,
                onOpenNotesEditor: onOpenNotesEditor,
                onOpenCategoryEditor: onOpenCategoryEditor
            )
            .frame(minWidth: 300, maxWidth: 460, maxHeight: .infinity)
            .tabSwipeNavigation(tabSwipeConfiguration)
        }
        .background(Theme.backgroundPrimary.ignoresSafeArea())
        // Initial load (TrackView precedent): TrackContent carries no load
        // task of its own, so a wide launch with a failed gate preload
        // would paint an idle timer with empty recents until an unrelated
        // refresh. Guarded/idempotent — a no-op after adopt.
        .task { await trackVM.loadIfNeeded() }
    }
}
