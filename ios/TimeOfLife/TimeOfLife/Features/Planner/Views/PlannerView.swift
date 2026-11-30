import SwiftUI

// swiftlint:disable file_length
// (hosts the Today layout, inline composer, chips line, checklist,
// sheet wiring, and scroll contracts; splitting the view is future work,
// not this change.)

/// The Today planner page (day-planner spec): one inline composer fixed
/// at the bottom with the visible checklist above it. Today is the only
/// planner view — unfinished tasks plus completions on the current local
/// civil date, in the shared order, with done/total counts from the same
/// snapshot.
///
/// Layout contract: the composer sits in a bottom-fixed slot below the
/// list and never unmounts, so submitting never moves it and the keyboard
/// stays open across repeated Returns; a single horizontally scrollable
/// chips line sits fixed between the composer and the keyboard (visible
/// only while the keyboard is open), so each keystroke only swaps chips
/// inside that fixed-height line and neither the composer nor the list
/// moves; a fresh row expands in at the top (opacity-only under Reduce
/// Motion).
struct PlannerView: View {
    @ObservedObject var vm: PlannerViewModel
    @EnvironmentObject var sync: SyncController
    @Environment(\.undoManager)
    private var undoManager
    /// Opens Track after a successful one-tap Start (the run lives there).
    /// Defaults to no-op for previews.
    var onStartActive: () -> Void = {}
    @FocusState private var composerFocused: Bool
    /// Whether the software keyboard is open: the chips line mounts only
    /// then (day-planner 8.2), pinned just above it as the last slot.
    @State private var keyboardVisible = false
    /// Reorder mode (day-planner 18.2): the dedicated reorder control owns
    /// this — there is no Edit button and no edit-mode deletion UI. While
    /// active the list's `onMove` handles show drag handles (and the rotor
    /// reorder path stays live); delete affordances never appear.
    @State private var isReordering = false
    /// Blocked-Start error shake attempts (day-planner 19.1): a disabled
    /// Start tap shows the row's inline red error and plays the reject
    /// haptic instead of starting (NotesEditorPage overcount grammar —
    /// suppressed under Reduce Motion, the haptic still fires).
    @State private var blockedStartShakeAttempts = 0
    /// Under Reduce Motion the reject shake is suppressed (the reject
    /// haptic is the non-motion channel).
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    /// UIKit editing state of the composer (day-planner 11.1): drives the
    /// trailing clear button — the `composerFocused` flag only issues
    /// focus requests and never observes UIKit-side focus back.
    @State private var composerEditing = false
    var body: some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // The running indicator lives on the row (day-planner
                // spec): a planner-linked run reads the accent `In
                // progress` label on its row; a blocked Start under any
                // active run shows the row's inline red error instead
                // (day-planner 19.1) — the nav bar carries the title only.
                ToolbarItem(placement: .principal) {
                    Text(L10n.plannerTitle.text)
                        .font(.headline)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isReordering.toggle()
                    } label: {
                        Label(
                            L10n.plannerReorder.text,
                            systemImage: isReordering ? "checkmark" : "arrow.up.arrow.down"
                        )
                    }
                    .accessibilityIdentifier("PlannerReorderButton")
                }
            }
            .task { await reloadAndRegister() }
            .onAppear {
                Task { await reloadAndRegister() }
                // Fast repeated input: an empty composer takes focus on
                // entry so typing starts immediately.
                if vm.draft.isEmpty {
                    composerFocused = true
                }
            }
            .onDisappear {
                vm.invalidate()
            }
            // A sync cycle merges relay state behind this view: reload on
            // exit from `.syncing` (History precedent).
            .onChange(of: sync.status) { _, status in
                switch status {
                case .idle, .error:
                    Task { await invalidateReloadAndRegister() }
                case .inactive, .syncing:
                    break
                }
            }
            // Today follows the local calendar: re-derive when returning to
            // the foreground or when the clock/zone changes.
            .onReceive(NotificationCenter.default.publisher(
                for: UIApplication.willEnterForegroundNotification
            )) { _ in
                Task { await invalidateReloadAndRegister() }
            }
            .onReceive(NotificationCenter.default.publisher(
                for: .NSSystemClockDidChange
            )) { _ in
                Task { await invalidateReloadAndRegister() }
            }
            // System shake-to-undo for planner deletions (entry/category
            // precedent): shakes reach the registration `registerSystemUndo`
            // owns.
            .background(ShakeFirstResponderHost(undoManager: undoManager))
            .alert(
                L10n.text(in: .default, code: "error.unknown"),
                isPresented: Binding(
                    get: { vm.errorMessage != nil },
                    set: { if !$0 { vm.errorMessage = nil } }
                )
            ) {}
    }

    private var content: some View {
        // Chat mechanics (day-planner 25.2/25.3): list → chips → composer,
        // the composer sitting directly above the keyboard with the chips
        // line floating between list and composer.
        VStack(spacing: 0) {
            if vm.snapshot.tasks.isEmpty {
                emptyHint
            } else {
                ScrollViewReader { proxy in
                    taskList
                        // Scroll to the bottom whenever the list (re)mounts
                        // with content while focused (day-planner 25.2):
                        // `onChange(of: composerFocused)` misses the case
                        // where focus lands before the first load (no
                        // ScrollViewReader is mounted yet to observe it),
                        // and `onAppear` here fires exactly once the rows
                        // exist. Re-mounts only happen on empty↔non-empty
                        // transitions, so steady-state reloads never yank.
                        .onAppear { scrollTo(vm.snapshot.tasks.last?.id, with: proxy) }
                        .onChange(of: vm.scrollToTaskID) { _, taskID in
                            scrollImmediatelyTo(taskID, with: proxy)
                        }
                        // Presentation-complete trigger (day-planner 25.6): the
                        // settle above still races a slow keyboard animation —
                        // a scroll issued into the resize is discarded with
                        // no retry trigger left. `DidShow` fires after the
                        // animation commits, when the list geometry is final,
                        // so it lands every time; the duplicate target is
                        // idempotent with the settle.
                        //
                        // Gated on a non-empty list — deliberately NOT on
                        // the focus flag: the flag is a focus-engine request
                        // and can read false while the field genuinely holds
                        // first responder (observed on sim: keyboard up,
                        // chips mounted, flag false, scroll starved). Today
                        // owns the only focusable field, so a shown keyboard
                        // here is always the composer's.
                        .onReceive(NotificationCenter.default.publisher(
                            for: UIResponder.keyboardDidShowNotification
                        )) { _ in
                            if !vm.snapshot.tasks.isEmpty {
                                scrollTo(vm.snapshot.tasks.last?.id, with: proxy, after: 0)
                            }
                        }
                }
            }
            chipsLine
            composer
        }
        .background(Theme.backgroundPrimary.ignoresSafeArea())
        .onReceive(NotificationCenter.default.publisher(
            for: UIResponder.keyboardWillShowNotification
        )) { _ in
            keyboardVisible = true
        }
        .onReceive(NotificationCenter.default.publisher(
            for: UIResponder.keyboardWillHideNotification
        )) { _ in
            keyboardVisible = false
        }
    }

    /// Immediate reveal (day-planner 27): the submit/create scroll runs in
    /// the SAME animation as the fresh row's insertion — no fixed delay.
    /// `load()` publishes the snapshot inside `withAnimation` and the
    /// submit path sets `scrollToTaskID` in that same task, so this
    /// `onChange` fires right after the commit; a next-tick async finds
    /// the fresh row laid out, and wrapping the scroll in the same
    /// animation keeps the insert + reveal coherent instead of a row
    /// appearing and the list jumping a second later. Instant under Reduce
    /// Motion; animated otherwise. No-ops when the id is nil. The
    /// keyboard-open scroll below keeps its settle: a scroll issued into
    /// the keyboard resize is discarded, and there the DidShow trigger
    /// (not a same-tick reveal) is what lands reliably. Ordering and sort
    /// behavior are untouched (end-append allocation, shared projection).
    private func scrollImmediatelyTo(_ taskID: String?, with proxy: ScrollViewProxy) {
        guard let taskID else { return }
        DispatchQueue.main.async { [reduceMotion] in
            if reduceMotion {
                proxy.scrollTo(taskID, anchor: .bottom)
            } else {
                withAnimation { proxy.scrollTo(taskID, anchor: .bottom) }
            }
        }
    }

    /// Scrolls a task into view at the list's bottom edge (day-planner
    /// 25.2): the last row when the composer takes focus (mount or the
    /// DidShow trigger). Settles briefly first — rows may not be laid
    /// out yet when the scroll is requested, and the keyboard animation
    /// resizes the list mid-flight (a programmatic scroll issued into
    /// that resize is discarded); the settle lands after layout and the
    /// keyboard transition. Instant under Reduce Motion; animated
    /// otherwise. No-ops when the id is nil (empty list).
    private func scrollTo(_ taskID: String?, with proxy: ScrollViewProxy, after delay: TimeInterval = 1.0) {
        guard let taskID else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [reduceMotion] in
            if reduceMotion {
                proxy.scrollTo(taskID, anchor: .bottom)
            } else {
                withAnimation { proxy.scrollTo(taskID, anchor: .bottom) }
            }
        }
    }

    // MARK: - Composer (bottom-fixed, chips above it)

    /// The persistent inline field (see `PlannerComposerRow`): Return
    /// appends one task at the end, clears the draft, scrolls the new row
    /// into view, and focus never leaves; a create button opens the
    /// sheet in create mode; a trailing clear button, and — on an empty
    /// draft — Return dismisses the keyboard. A downward swipe starting on
    /// the composer dismisses discretely (no finger-tracking claim).
    private var composer: some View {
        PlannerComposerRow(
            vm: vm,
            focused: $composerFocused,
            editing: $composerEditing
        )
    }

    private var emptyHint: some View {
        Text(L10n.plannerEmptyHint.text)
            .font(.body)
            .foregroundStyle(Theme.textSecondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.screenHorizontalPadding)
            .padding(.top, Theme.spacingLarge)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .accessibilityIdentifier("PlannerEmptyHint")
    }

    // MARK: - Checklist (chips live between composer and keyboard)

    private var taskList: some View {
        List {
            // The task rows carry no section header (day-planner 10.2):
            // a fresh row expands in at the end (see `PlannerRowInsertion`;
            // opacity-only under Reduce Motion). Row taps open the task
            // editor sheet (day-planner 14.1) — the row never renames
            // inline, and completed taps are a no-op (day-planner 17.2,
            // gated in `beginEdit`). Row swipes carry labeled pills with
            // icon + text (day-planner 11.2): trailing-side delete into
            // the durable undo buffer (never for the running linked
            // task), leading-side complete/reopen with the toggle
            // semantics — no behavior change. There is no Edit button and
            // no edit-mode deletion UI (day-planner 18.2): reordering runs
            // through the dedicated reorder control, which only surfaces
            // the list's `onMove` handles — no delete affordances appear in
            // reorder mode. A disabled Start tap (a run is active) shows
            // the row's inline red error and plays the reject haptic
            // instead of starting (day-planner 19.1).
            ForEach(Array(vm.snapshot.tasks.enumerated()), id: \.element.id) { index, task in
                PlannerTaskRow(
                    task: task,
                    categories: vm.rowCategories(for: task),
                    timerActive: vm.timerActive,
                    isRunning: vm.linkedTaskID == task.id,
                    onToggle: { Task { await vm.toggleComplete(task) } },
                    onEdit: { vm.beginEdit(task) },
                    onStart: {
                        if vm.startShouldReject(task) {
                            vm.rejectDisabledStart(for: task)
                            if !reduceMotion {
                                blockedStartShakeAttempts += 1
                            }
                        } else if await vm.startTask(task) {
                            onStartActive()
                        }
                    },
                    blockedError: vm.blockedStartTaskID == task.id ? L10n.plannerBlockedStart.text : nil,
                    shakeAttempts: blockedStartShakeAttempts
                )
                // Explicit identity for programmatic scrolling
                // (day-planner 25.2): `ScrollViewReader.scrollTo` targets
                // this id when a submit or focus asks for the bottom.
                .id(task.id)
                // Screen-consistent horizontal insets (day-planner
                // 26.1): the rows and the composer cluster share
                // `outerInset`, so the card edges align with the row
                // content edges by construction (the system list default
                // differs by OS, so neither side relies on it). Vertical
                // insets preserve the previous default.
                .listRowInsets(EdgeInsets(
                    top: Theme.spacingSmall,
                    leading: PlannerComposerMetrics.outerInset,
                    bottom: Theme.spacingSmall,
                    trailing: PlannerComposerMetrics.outerInset
                ))
                .swipeActions(edge: .trailing) {
                    if vm.linkedTaskID != task.id {
                        Button(role: .destructive) {
                            Task { await vm.delete(at: IndexSet(integer: index)) }
                        } label: {
                            Label(L10n.entryDeleteConfirm.text, systemImage: "trash")
                        }
                        .tint(Theme.danger)
                    }
                }
                .swipeActions(edge: .leading) {
                    Button {
                        Task { await vm.toggleComplete(task) }
                    } label: {
                        if task.completedOn == nil {
                            Label(L10n.plannerMarkDone.text, systemImage: "checkmark")
                        } else {
                            Label(L10n.plannerReopen.text, systemImage: "arrow.uturn.backward")
                        }
                    }
                    .tint(Theme.accentPrimary)
                }
            }
            .onMove { source, destination in Task { await vm.move(from: source, to: destination) } }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        // Drag-to-dismiss (day-planner 24.2, direction-gated like iMessage):
        // ONLY a downward drag reaching the keyboard dismisses it
        // interactively (tracking the finger, cancellable by reversing);
        // upward scrolling always keeps the keyboard so the owner can
        // browse while typing. `.interactively` IS the mode that gates by
        // direction — `.immediately` (dismiss-on-any-scroll) violates the
        // upward-keeps contract and must not ship. Upward swipes in earlier
        // probes never dismissed precisely because the gate holds — that
        // was correct behavior, not a product failure. The end-echo gate
        // latches on the resign so it sticks, and no update pass
        // re-acquires. Draft, chips, and staged selection are untouched —
        // nothing submits.
        .scrollDismissesKeyboard(.interactively)
        .accessibilityIdentifier("PlannerTaskList")
        // Reorder mode surfaces drag handles with no delete affordances:
        // without an on-delete handler the framework shows handles only.
        .environment(\.editMode, .constant(isReordering ? .active : .inactive))
        // The task editor sheet (day-planner 14.1/15.1, unified 16.3): the
        // manual entry form minus Start/End — Name entry, ordered
        // Categories, Notes in the same order/cards/validation/save gate.
        // Tapping a row is the only edit entry point — the row itself never
        // renames inline. The create button opens the same sheet in create
        // mode (day-planner 25.4: blank form, no delete affordance).
        .sheet(item: $vm.editingTask) { _ in
            PlannerTaskEditorSheet(vm: vm)
        }
        .sheet(isPresented: $vm.isCreatingTask) {
            PlannerTaskEditorSheet(vm: vm)
        }
    }

    /// The chips line (day-planner 9.1, gap 10.2, placeholder 11.3, icons
    /// + staging 16.2, restack 25.3, even gaps 27): one horizontally
    /// scrollable row of recent-activity chips pinned between the task
    /// list and the composer — the middle VStack slot, so the keyboard's
    /// safe-area inset lands under the composer. The strip breathes one
    /// shared gap above the list (never touching its separator) and
    /// carries no padding below — the composer's own top padding supplies
    /// the lower half, so all three visible gaps (list→chips,
    /// chips→field, field→keyboard) are even by construction.
    /// Visible only while the keyboard is open; an empty draft shows the
    /// full capped strip, typing prefix-filters it, and tapping a chip
    /// fills the composer with its exact text (no task created, no timer
    /// started) while staging the Recent's full category set for the next
    /// submit — the line then shows only the selected chip until typing
    /// resumes. Each chip shows its Recent's first category icon. A draft
    /// that matches nothing shows the localized no-match placeholder
    /// instead of an empty strip. The slot stays mounted at one chip row
    /// while the keyboard is open even when the filter matches nothing
    /// (the placeholder — or a hidden prototype for a blank filter —
    /// holds the row height), so filter changes only swap chips inside
    /// the line and never move the composer or the list above. Chips use
    /// the Liquid Glass surface on iOS 26+ (day-planner 25.5).
    ///
    /// VoiceOver follows the visual order — list, then the chips line,
    /// then the composer next to the keyboard — so swipe order always
    /// matches the layout.
    @ViewBuilder private var chipsLine: some View {
        if keyboardVisible {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.spacingSmall) {
                    ForEach(vm.chips) { recent in
                        chip(recent)
                    }
                    if vm.chips.isEmpty {
                        if vm.showsChipsNoMatch {
                            // A non-blank draft with zero matches: the
                            // localized placeholder holds the row (same
                            // text metrics as a chip, no capsule — it is
                            // not tappable).
                            Text(L10n.plannerNoMatch.text)
                                .font(.subheadline)
                                .foregroundStyle(Theme.textSecondary)
                                .lineLimit(1)
                                .padding(.horizontal, Theme.spacingMedium)
                                .padding(.vertical, 12)
                                .frame(minHeight: Theme.minTapArea)
                                .accessibilityIdentifier("PlannerChipsNoMatch")
                        } else {
                            // Holds one chip row so the line never collapses:
                            // identical text metrics, hidden from sight and
                            // assistive tech.
                            Text(" ")
                                .font(.subheadline)
                                .padding(.horizontal, Theme.spacingMedium)
                                .padding(.vertical, 12)
                                .frame(minHeight: Theme.minTapArea)
                                .hidden()
                                .accessibilityHidden(true)
                        }
                    }
                }
                .padding(.horizontal, PlannerComposerMetrics.outerInset)
                .frame(minHeight: Theme.minTapArea)
            }
            .frame(minHeight: Theme.minTapArea)
            // Even gaps (day-planner 27): one shared gap above the strip —
            // the composer below supplies its own top padding, so the
            // chips never double-pad the middle gap. Constant while the
            // line is mounted, so it never moves the composer or the list.
            .padding(.top, PlannerComposerMetrics.verticalGap)
            .accessibilityIdentifier("PlannerChips")
        }
    }

    /// One chip: the Recent's first category icon plus its exact text
    /// (day-planner 16.2; text-only when the Recent carries no resolvable
    /// first category). Tapping fills the composer with the exact text and
    /// stages the Recent's full set for the created task, playing the
    /// selection haptic (day-planner 17.3). The isolated staged chip
    /// renders in the filled-accent selected presentation (day-planner
    /// 17.1, Track Recents parity: accent fill, on-accent content, the
    /// `.isSelected` trait) instead of the plain capsule.
    private func chip(_ recent: RecentEntry) -> some View {
        let selected = vm.isSelectedChip(recent)
        return Button {
            vm.fillFromChip(recent)
            composerFocused = true
        } label: {
            HStack(spacing: Theme.spacingExtraSmall) {
                if let symbol = vm.chipIconSymbol(for: recent) {
                    Image(systemName: symbol)
                        .font(.caption)
                        .foregroundStyle(selected ? Theme.textOnAccent : Theme.textSecondary)
                        .accessibilityHidden(true)
                }
                Text(recent.activityText)
                    .font(.subheadline)
                    .lineLimit(1)
                    .foregroundStyle(selected ? Theme.textOnAccent : Theme.textPrimary)
            }
            .padding(.horizontal, Theme.spacingMedium)
            .padding(.vertical, 12)
            .frame(minHeight: Theme.minTapArea)
            .modifier(PlannerChipGlass(selected: selected))
        }
        .buttonStyle(.plain)
        .accessibilityValue(selected ? L10n.undoSelected.text : "")
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("PlannerChip-\(recent.activityText)")
    }

    private func reloadAndRegister() async {
        await vm.loadIfNeeded()
        await vm.registerSystemUndo(with: undoManager)
    }

    private func invalidateReloadAndRegister() async {
        vm.invalidate()
        await reloadAndRegister()
    }
}
