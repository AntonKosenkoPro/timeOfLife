// swiftlint:disable file_length
// (hosts the alert, both notes destinations, and the route-lifecycle
// observers; splitting the shell view is future work, not this change.)
import Combine
import SwiftUI

/// The app shell (app-shell spec): Track, History, and Insights as primary
/// destinations, with Profile opened from a consistent top-trailing person
/// control. History and Insights render no in-app running-timer surface;
/// Track is the timer surface.
struct AppShellView: View {
    /// StateObject, not ObservedObject: `RootView` builds this view (and a
    /// fresh `AppShellViewModel`) on every one of its own re-renders — e.g.
    /// any `SessionStore` emission, including silent restores and sign-in
    /// flips. An ObservedObject would inject the fresh VM each time and
    /// reset `selectedTab` to `.track`, yanking the user off History or
    /// Insights without request (app-shell "Return from profile" scenario).
    /// StateObject keeps the first instance; later values are ignored.
    /// (`trackVM` below already follows this pattern.)
    @StateObject var vm: AppShellViewModel
    @EnvironmentObject var container: AppContainer
    @EnvironmentObject var navigation: AppNavigationStack
    /// Observed directly (not via `container`): `AppContainer` publishes
    /// nothing, so a nested read would never invalidate this view and the
    /// sync-exit reload below would be missed (HistoryView precedent).
    @EnvironmentObject var sync: SyncController
    @StateObject private var trackVM: TrackViewModel
    /// The Today planner view model (add-day-planner): owned here (the
    /// trackVM pattern) so the Track toolbar progress control and the
    /// pushed Today page share one snapshot and one serialized reload.
    @StateObject private var plannerVM: PlannerViewModel
    /// Presents the Log Time sheet from History (manual-entry spec). Owned
    /// here so the [+] lives in the same toolbar scope as the Profile
    /// button; the sheet itself stays in `HistoryView`, which owns the
    /// refresh.
    @State private var isHistoryLogTimeActive = false
    /// Whether the History search query currently hides the bottom tab
    /// bar (history-search spec, design D4): mirrored up from
    /// `HistoryView` as the blank vs non-blank query state changes.
    /// Read only by the History stack's stack-owned tab-bar visibility
    /// below; no other tab reads it.
    @State private var historySearchHidesTabBar = false
    /// App-owned clock (screenshot-capture seam; production `.live`).
    private let clock: AppClock
    /// Dynamic Type for the wide-track fit gate (add-wide-screen-layouts):
    /// accessibility sizes need the widest windows or the layout falls back.
    @Environment(\.dynamicTypeSize)
    private var dynamicTypeSize

    init(vm: AppShellViewModel, container: AppContainer, trackSnapshot: TrackSnapshot? = nil, plannerSnapshot: PlannerToday.Preloaded? = nil, clock: AppClock = .live) {
        _vm = StateObject(wrappedValue: vm)
        self.clock = clock
        _trackVM = StateObject(wrappedValue: {
            let trackVM = TrackViewModel(
                service: container.timerService,
                connectivity: container.connectivity,
                now: clock.now,
                calendar: clock.calendar
            )
            // A gate-preloaded snapshot paints complete on the first commit
            // instead of re-querying (steady-track-launch). Previews and
            // hosts without one load on appear as before.
            if let trackSnapshot {
                trackVM.adopt(trackSnapshot)
            }
            return trackVM
        }())
        _plannerVM = StateObject(wrappedValue: {
            let plannerVM = PlannerViewModel(
                store: container.localStore,
                undoBuffer: container.undoBuffer,
                timer: container.timerService,
                clock: clock
            )
            // A gate-preloaded snapshot paints complete on the first commit
            // instead of flashing 0/0 until the first reload
            // (timer-capture-experience 12.3). Hosts without one load on
            // appear as before.
            if let plannerSnapshot {
                plannerVM.adopt(plannerSnapshot)
            }
            return plannerVM
        }())
    }

    var body: some View {
        TabView(selection: $vm.selectedTab) {
            trackStack
                .tabItem { Label(L10n.tabTrack.text, systemImage: "timer") }
                .tag(AppShellViewModel.Tab.track)
                .accessibilityIdentifier("TabTrack")

            historyStack
                .tabItem { Label(L10n.tabHistory.text, systemImage: "clock.arrow.circlepath") }
                .tag(AppShellViewModel.Tab.history)
                .accessibilityIdentifier("TabHistory")

            insightsStack
                .tabItem { Label(L10n.tabInsights.text, systemImage: "chart.line.uptrend.xyaxis") }
                .tag(AppShellViewModel.Tab.insights)
                .accessibilityIdentifier("TabInsights")
        }
        .tint(Theme.accentPrimary)
        // The Profile sheet (add-wide-screen-layouts): one presentation over
        // the shell for every tab — the native tab-app convention (sheet,
        // not a push, so there is no push-transition title jump). Dismissing
        // (swipe or Close) reloads Track data once, the sheet-era equivalent
        // of the old per-tab Profile-exit reload. The sheet carries its own
        // NavigationStack, so Account and Manage Categories keep pushing with
        // system Back inside it.
        .sheet(
            isPresented: $vm.isProfilePresented,
            onDismiss: { Task { await reloadTrack() } },
            content: {
                NavigationStack {
                    ProfileView()
                        .environmentObject(container)
                        .environmentObject(container.sessionStore)
                }
            }
        )
        // Post-stop notes decision (preserve-running-notes-on-live-stop):
        // retained unconfirmed running-notes text offers Review Notes
        // (non-destructive) or Discard Changes (destructive, system red).
        // The prompt never saves; Review opens the retained editable text
        // bound to the exact completed entry, Discard abandons only the
        // unconfirmed edits. Attached at the shell level so it presents over
        // pushed pages (existing alert modality also keeps Start
        // inaccessible while the flow is presented — no Start lock is
        // added). Placement and adaptive layout follow HIG/native alert
        // conventions with no fixed position. Presentation derives from the
        // retained session, not a transient flag: an implicit dismissal is
        // not discard — the decision stays resumable.
        .alert(
            "\(L10n.notesStopDecisionTitle.text)",
            isPresented: notesDecisionBinding,
            presenting: trackVM.pendingReview
        ) { _ in
            Button(L10n.notesStopDecisionReview.text) {
                trackVM.beginReview()
                let editorOpen = vm.trackPath.contains { $0.isNotesEditor }
                if !editorOpen {
                    vm.trackPath.append(.notesReview)
                }
            }
            .accessibilityIdentifier("NotesDecisionReviewButton")
            Button(L10n.notesStopDecisionDiscard.text, role: .destructive) {
                trackVM.discardPendingReview()
            }
            .accessibilityIdentifier("NotesDecisionDiscardButton")
        } message: { _ in
            Text(L10n.notesStopDecisionMessage.text)
        }
        // TabView keeps mounted tabs alive, so Track's own `.task` runs only
        // on first appear: refresh recents + categories on every return, so
        // History edits are inherited and chip icons stay current.
        // `dropFirst` skips the initial value (already covered by `.task`).
        .onReceive(vm.$selectedTab.dropFirst().filter { $0 == .track }) { _ in
            Task { await reloadTrack() }
        }
        // Foreground return never re-appears the visible tab: reconcile
        // here too, or a background save leaves the Track timer ticking
        // until the next tab switch (device finding — draft gone,
        // in-memory run stale). Single foreground path
        // (fix-database-suspension-kill): `DatabaseSuspension` posts
        // `didResumeNotification` synchronously from its own
        // `willEnterForeground` observer, so a foreground subscription here
        // would double every return (two invalidates → two full
        // `loadSnapshot` queries — the duplication the History/Insights
        // change removed). The resume signal implies a foreground return
        // and carries resumable access (a read that raced ahead of the
        // queue resume fails silent with the stale flag preserved and
        // retries here), so it owns the reload alone. Serialized reload,
        // same as the tab-return path.
        .onReceive(NotificationCenter.default.publisher(for: DatabaseSuspension.didResumeNotification)) { _ in
            Task { await reloadTrack() }
        }
        // A cold-open link can arrive before the shell subscribes.
        // Claim the replayed ID once without disturbing per-tab push state.
        .onReceive(navigation.$trackRequestID) { id in
            guard navigation.claimTrackRequest(id) else { return }
            vm.selectedTab = .track
        }
        // Island-Stop link (fix-terminated-stop-saved-face Spike D): the
        // widget cannot stop anything with the app dead, so opening the app
        // IS the stop — select Track, reload (orders the cold-open case:
        // the draft lands before the stop reads it), then stop through the
        // exact in-app path. No running draft → `stop()` no-ops gracefully.
        // The stop is fenced to runs that predate the request
        // (preserve-running-notes-on-live-stop): a stale duplicate link
        // landing after a replacement run started must not stop the new run
        // while the prior resolution is pending.
        .onReceive(navigation.$islandStopRequestID) { id in
            guard navigation.claimIslandStopRequest(id) else { return }
            vm.selectedTab = .track
            Task {
                let requestTime = Date()
                await reloadTrack()
                await trackVM.stop(onlyIfStartedAtBefore: requestTime)
                // The stop committed behind possibly-visible tabs: tell
                // History/Insights to reload (same event the retired intent
                // flow posted; the link flow is the only external stop now).
                NotificationCenter.default.post(name: .timerStoppedExternally, object: nil)
            }
        }
        // A sync cycle merges relay state into LocalStore behind Track: the
        // first-sync pull lands after the shell mounts, so reload on exit
        // from `.syncing` (idle or error — a failed cycle may have applied
        // partial merges before throwing). Same staleness contract as
        // HistoryView/InsightsView; the guarded reload never blanks the
        // last good snapshot.
        .onChange(of: sync.status) { _, status in
            switch status {
            case .idle, .error:
                Task { await reloadTrack() }
            case .inactive, .syncing:
                break
            }
        }
        // First-load fallback (day-planner): hosts mounted without a
        // gate-preloaded snapshot (previews, screenshot hosts, a failed
        // `try?` preload in RootView) paint the toolbar progress control
        // from an empty snapshot. Today converges on its own appear task,
        // but the shell owns the toolbar — so it triggers the guarded load
        // itself. A no-op after `adopt` (needsReload already cleared).
        .task { await plannerVM.loadIfNeeded() }
    }

    /// Presents the post-stop notes decision while the retained session
    /// needs one. The setter ignores dismissal: an implicit dismissal is
    /// not discard — the session persists and the decision re-presents
    /// (preserve-running-notes-on-live-stop). Action taps resolve the
    /// session, which flips the getter and dismisses for real.
    private var notesDecisionBinding: Binding<Bool> {
        Binding(
            get: { trackVM.pendingReview?.needsDecision ?? false },
            set: { _ in }
        )
    }

    /// Serialized Track reload shared by the tab-return, Profile-exit, and
    /// sync-exit paths. The planner snapshot reloads alongside (same three
    /// paths keep the toolbar progress and Today converged).
    @MainActor
    private func reloadTrack() async {
        trackVM.invalidate()
        await trackVM.loadIfNeeded()
        plannerVM.invalidate()
        await plannerVM.loadIfNeeded()
    }

    /// Adjacent-tab swipe wiring per root (add-tab-swipe-navigation): the
    /// recognizer rechecks live shell state at touch-down and release —
    /// source selected, its own stack at root (the same predicate that
    /// hides the tab bar), no Profile sheet, post-stop decision alert or
    /// Log Time sheet, and for History no nonblank search hiding the bar.
    /// Focused text input and assistive navigation are gated inside the
    /// recognizer; the commit rechecks through `selectAdjacentTab`.
    private func tabSwipeConfiguration(for tab: AppShellViewModel.Tab) -> TabSwipeConfiguration {
        let hidesTabBarForSearch = tab == .history && historySearchHidesTabBar
        let presentsLogTime = isHistoryLogTimeActive
        return TabSwipeConfiguration(
            sourceTab: tab,
            isEligible: {
                let path: [ShellRoute]
                switch tab {
                case .track: path = vm.trackPath
                case .history: path = vm.historyPath
                case .insights: path = vm.insightsPath
                }
                return vm.selectedTab == tab
                    && !vm.isProfilePresented
                    && !AppShellViewModel.isTabBarHidden(path: path)
                    && !hidesTabBarForSearch
                    && !(trackVM.pendingReview?.needsDecision ?? false)
                    && !presentsLogTime
            },
            linkRequestMark: {
                navigation.trackRequestID + navigation.islandStopRequestID
            },
            onSelect: { direction in
                vm.selectAdjacentTab(from: tab, toward: direction)
            }
        )
    }

    /// Track tab: its own push state. Profile never touches a path — it
    /// presents as one sheet over the shell.
    /// The path observer lives on the stack (not the shell body): one
    /// `onChange` per expression keeps the type-checker fast on every
    /// toolchain — a single body-wide chain timed out CI's build.
    private var trackStack: some View {
        NavigationStack(path: $vm.trackPath) {
            GeometryReader { geometry in
                let isWide = WideLayoutPolicy.shouldShowWideTrack(
                    width: geometry.size.width,
                    isAccessibilitySize: dynamicTypeSize.isAccessibilitySize
                )
                Group {
                    if isWide {
                        // Wide Track (add-wide-screen-layouts): Today on the
                        // left, the timer on the right. One live timer and
                        // one planner snapshot — collapsing loses nothing.
                        WideTrackView(
                            trackVM: trackVM,
                            plannerVM: plannerVM,
                            onOpenNamePicker: {
                                vm.trackPath.append(.namePicker(initialText: trackVM.nameDraft))
                            },
                            onOpenNotesEditor: {
                                trackVM.openRunningNotesEditor()
                                vm.trackPath.append(.notesEditor(
                                    initialText: trackVM.state.draft?.notes ?? "",
                                    entryName: trackVM.state.draft?.text ?? ""
                                ))
                            },
                            onOpenCategoryEditor: {
                                vm.trackPath.append(.categoryEditor)
                            },
                            onStartActive: {
                                Task { await reloadTrack() }
                            },
                            tabSwipeConfiguration: tabSwipeConfiguration(for: .track)
                        )
                    } else {
                        TrackView(vm: trackVM) {
                            vm.trackPath.append(.namePicker(initialText: trackVM.nameDraft))
                        } onOpenNotesEditor: {
                            // Capture the confirmed baseline before pushing: the page
                            // reports every keystroke back, so the stop path can tell an
                            // unconfirmed change (including a clear) from a revert.
                            trackVM.openRunningNotesEditor()
                            vm.trackPath.append(.notesEditor(
                                initialText: trackVM.state.draft?.notes ?? "",
                                entryName: trackVM.state.draft?.text ?? ""
                            ))
                        } onOpenCategoryEditor: {
                            vm.trackPath.append(.categoryEditor)
                        }
                        .tabSwipeNavigation(tabSwipeConfiguration(for: .track))
                    }
                }
                .navigationTitle(L10n.tabTrack.text)
                .navigationBarTitleDisplayMode(.inline)
                .modifier(ShellToolbar(
                    showsLogTime: false,
                    onLogTime: {},
                    onProfile: { vm.openProfile() }
                ))
                // The compact Today progress control (day-planner): a
                // toolbar entry in the navigation chrome — outside the
                // timer's measured layout, so counts and timer state never
                // shift the numeric readout or Start/Stop. Usable while
                // timing and when the list is empty. Hidden while both
                // panes are visible: progress appears once, in the planner
                // pane header (add-wide-screen-layouts).
                .toolbar {
                    if !isWide {
                        ToolbarItem(placement: .navigationBarLeading) {
                            PlannerProgressControl(snapshot: plannerVM.snapshot) {
                                if !vm.trackPath.contains(.planner) { vm.trackPath.append(.planner) }
                            }
                        }
                    }
                }
                .navigationDestination(for: ShellRoute.self) { route in
                    switch route {
                    case .namePicker(let initialText):
                        // The shared picker for Track (dedicated-name-picker):
                        // completions resolve here from the owning tab's view
                        // model, so the route stays a value. Back cancels.
                        NamePicker(
                            initialText: initialText,
                            recents: trackVM.allNames,
                            categories: trackVM.categories,
                            placeholder: L10n.timerNamePlaceholder.text,
                            emptyHint: L10n.timerRecentsEmptyHint.text,
                            onCompleteSuggestion: { trackVM.select($0) },
                            onCompleteText: {
                                trackVM.nameDraft = $0
                                trackVM.syncReadyFromDraft()
                            }
                        )
                    case let .notesEditor(initialText, entryName):
                        // The running notes editor for Track
                        // (separate-notes-editor): pre-stop, ✓ writes back
                        // through the owning tab's view model (dirty-tracked
                        // for the post-stop decision); X discards. Post-stop
                        // the same surface becomes the review editor: ✓
                        // confirms to the exact completed entry and pops only
                        // on success, so a failed write keeps the text open
                        // for correction/retry. Input/✓ freeze while a stop
                        // or a review write is in flight. Back cancels.
                        NotesEditorPage(
                            initialText: initialText,
                            entryName: entryName,
                            onTextChange: { trackVM.updateRunningNotesCurrent($0) },
                            confirmReview: { notes in
                                await trackVM.confirmNotesFromEditor(notes)
                            },
                            isInputDisabled: trackVM.runningNotesEdit?.frozen == true
                                || trackVM.pendingReview?.phase == .savingReview
                        )
                    case .notesReview:
                        // The pushed post-stop review surface
                        // (preserve-running-notes-on-live-stop): shown only
                        // when the running editor is no longer open (the open
                        // editor page itself is the review surface otherwise).
                        // Seeded with the retained text bound to the exact
                        // completed entry; opening validates/writes nothing.
                        // X/back discards the unconfirmed edits (the entry
                        // keeps its confirmed notes).
                        if let review = trackVM.pendingReview {
                            NotesEditorPage(
                                initialText: review.retainedText,
                                entryName: review.entryName,
                                onTextChange: nil,
                                confirmReview: { notes in
                                    await trackVM.confirmReviewedNotes(notes)
                                },
                                isInputDisabled: review.phase == .savingReview
                            )
                        } else {
                            EmptyView()
                        }
                    case .entry:
                        EmptyView()
                    case .planner:
                        // The Today day-planner (add-day-planner): pushed
                        // onto the Track stack from the toolbar progress
                        // control (namePicker precedent — the route stays a
                        // value, the destination reads the planner view
                        // model). A successful one-tap Start pops back to
                        // Track and reloads it, so the linked run presents
                        // immediately (day-planner 9.2): the pop alone
                        // would leave the settled idle snapshot on screen
                        // until the next tab switch.
                        PlannerView(vm: plannerVM) {
                            vm.trackPath.removeAll { $0 == .planner }
                            Task { await reloadTrack() }
                        }
                    case .categoryEditor:
                        // Inline category creation from the running-tag row
                        // (inline-category-creation): create mode only.
                        // Completions resolve here from the owning tab's view
                        // model, so the route stays a value (namePicker
                        // precedent). Saving attaches the new category to
                        // the held draft (running or recoverable error) or
                        // freshens the pool outside a draft; duplicates keep
                        // the editor open with the banner via the shared
                        // view model. No toolbar X —
                        // the system Back button cancels.
                        CategoryEditorForm(
                            store: container.localStore,
                            category: nil,
                            onSaved: { trackVM.attachCreatedCategory($0) },
                            onDuplicate: { _ in },
                            showsDismiss: false
                        )
                    }
                }
                // Wide-track presentation follow-through
                // (add-wide-screen-layouts): expanding with a pushed Today
                // route collapses it in place — the inline pane IS that
                // destination, so no duplicate page. Collapsing while Today
                // holds unsaved work (open editor, create sheet, or draft)
                // re-opens the pushed page so it stays reachable; otherwise
                // the timer root stands alone and the toolbar control
                // returns as the entry point.
                .onChange(of: isWide) { _, wide in
                    if wide {
                        vm.trackPath.removeAll { $0 == .planner }
                    } else if !plannerVM.draft.isEmpty || plannerVM.editingTask != nil || plannerVM.isCreatingTask {
                        // Open sheets die with the unmounting pane, so
                        // re-present them even above other routes. A bare
                        // draft is VM-safe — only re-open it at the root so
                        // collapsing never buries an unrelated pushed page.
                        if plannerVM.editingTask != nil || plannerVM.isCreatingTask || vm.trackPath.isEmpty {
                            if !vm.trackPath.contains(.planner) { vm.trackPath.append(.planner) }
                        }
                    }
                }
            }
        }
        // Stack-owned tab-bar visibility (fix-tab-bar-return-jump): the bar
        // shows iff this tab sits at its root. Flipping at pop commit (not
        // after the destination disappears) settles bar + content in one
        // pass instead of two. Every push past a tab root is path-observed;
        // remaining caller-local links sit under non-empty paths or sheets.
        .toolbar(AppShellViewModel.isTabBarHidden(path: vm.trackPath) ? .hidden : .automatic, for: .tabBar)
        .onChange(of: vm.trackPath) { old, new in
            trackNotesRoutesChanged(old: old, new: new)
        }
        // A resolved/invalidated post-stop decision owns no surface: remove
        // any stale running/review editor routes (a confirm success or a
        // discard lands back on Track). Removals with no pending session
        // are no-ops in the path observer above — no ping-pong.
        .onChange(of: trackVM.pendingReview) { _, new in
            if new == nil {
                vm.trackPath.removeAll { $0.isNotesEditor || $0 == .notesReview }
            }
        }
    }

    /// History tab: its own push state. Destinations live in `HistoryView`
    /// (it owns the entry-form reload), so this stack declares none — one
    /// `navigationDestination(for: ShellRoute.self)` per stack, never two.
    private var historyStack: some View {
        NavigationStack(path: $vm.historyPath) {
            HistoryView(
                store: container.localStore,
                undoBuffer: container.undoBuffer,
                container: container,
                sync: container.syncController,
                connectivity: container.connectivity,
                logTimeActive: $isHistoryLogTimeActive,
                searchHidesTabBar: $historySearchHidesTabBar,
                clock: clock
            )
            .environmentObject(vm)
            .tabSwipeNavigation(tabSwipeConfiguration(for: .history))
            .navigationTitle(L10n.tabHistory.text)
            .navigationBarTitleDisplayMode(.inline)
            .modifier(ShellToolbar(
                showsLogTime: true,
                onLogTime: { isHistoryLogTimeActive = true },
                onProfile: { vm.openProfile() }
            ))
        }
        // Stack-owned tab-bar visibility (fix-tab-bar-return-jump): same
        // contract as the Track stack — the bar shows iff this tab sits at
        // its root — plus History search (history-search spec, design D4):
        // a non-blank query hides the bar with an animated transition and
        // clearing back to blank restores it. A blank query (including a
        // focused empty field) never hides it. The pushed entry form
        // declares nothing itself.
        .toolbar(
            (AppShellViewModel.isTabBarHidden(path: vm.historyPath) || historySearchHidesTabBar)
                ? .hidden : .automatic,
            for: .tabBar
        )
    }

    /// Insights tab: its own push state, mirroring the Track tab.
    private var insightsStack: some View {
        NavigationStack(path: $vm.insightsPath) {
            InsightsView(
                store: container.localStore,
                clock: clock
            )
            .tabSwipeNavigation(tabSwipeConfiguration(for: .insights))
            .navigationTitle(L10n.tabInsights.text)
            .navigationBarTitleDisplayMode(.inline)
            .modifier(ShellToolbar(
                showsLogTime: false,
                onLogTime: {},
                onProfile: { vm.openProfile() }
            ))
        }
        // Stack-owned tab-bar visibility (fix-tab-bar-return-jump): same
        // contract as the Track stack — the bar shows iff this tab sits at
        // its root.
        .toolbar(AppShellViewModel.isTabBarHidden(path: vm.insightsPath) ? .hidden : .automatic, for: .tabBar)
    }

    /// Running/review editor route lifecycle (preserve-running-notes-on-live-stop):
    /// - The running editor popping with no pending decision abandons the
    ///   tracked typing (ordinary running-editor cancel semantics).
    /// - X/back from a review surface (the kept-open editor bound to review,
    ///   or the pushed review page) discards the unconfirmed edits — the
    ///   completed entry keeps its confirmed notes.
    /// - A still-awaiting decision survives an editor pop (e.g. an implicit
    ///   prompt dismissal gap): Review re-pushes the review page when the
    ///   editor is gone.
    private func trackNotesRoutesChanged(old: [ShellRoute], new: [ShellRoute]) {
        switch AppShellViewModel.notesRouteEffect(
            oldPath: old,
            newPath: new,
            hasPendingReview: trackVM.pendingReview != nil,
            isReviewing: trackVM.pendingReview?.phase == .reviewing
        ) {
        case .editorClosed:
            trackVM.runningNotesEditorClosed()
        case .discardReview:
            trackVM.discardPendingReview()
        case .noEffect:
            break
        }
    }
}

/// The shell's navigation-bar scope (app-shell spec + manual-entry spec):
/// the Profile button on every tab, plus the Log Time [+] on History only.
private struct ShellToolbar: ViewModifier {
    let showsLogTime: Bool
    let onLogTime: () -> Void
    let onProfile: () -> Void

    func body(content: Content) -> some View {
        content.toolbar {
            if showsLogTime {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: onLogTime) {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel(L10n.historyLogTime.text)
                    .accessibilityIdentifier("HistoryLogTimeButton")
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: onProfile) {
                    Image(systemName: "person.crop.circle")
                        .font(.system(size: 19, weight: .regular))
                }
                .accessibilityLabel(L10n.profileTitle.text)
                .accessibilityIdentifier("ProfileButton")
            }
        }
    }
}
#if DEBUG
#Preview("App Shell") {
    let container = AppContainer.production()
    AppShellView(vm: AppShellViewModel(), container: container)
        .environmentObject(container)
        .environmentObject(AppNavigationStack())
        .environmentObject(container.syncController)
}
#endif
