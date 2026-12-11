import SwiftUI

/// Period-scoped breakdown of committed tracked time (insights-breakdown
/// spec). A read-only mirror: hero total plus proportional rows under a
/// period switch and a lens toggle. Rows are deliberately non-tappable and
/// the screen never judges (no percentages, targets, or comparisons).
///
/// Lifecycle mirrors `HistoryView`: guarded reload on appear, stale on leave,
/// event-driven reload on external stop and foreground return so committed
/// saves appear without leaving the tab; reload on sync-cycle exit.
struct InsightsView: View {
    /// Observed directly (not via `container`): `AppContainer` publishes
    /// nothing, so nested reads like `container.syncController.status` never
    /// invalidate this view — the status change would be missed and the
    /// breakdown would stay stale after a sync (HistoryView precedent).
    @EnvironmentObject var sync: SyncController
    @StateObject private var vm: InsightsViewModel
    @State private var period: InsightsPeriod = .week
    @State private var lens: InsightsLens = .category
    /// App-owned clock (screenshot-capture seam; production `.live`).
    private let clock: AppClock
    /// Dynamic Type for the dual-lens fit gate (add-wide-screen-layouts).
    @Environment(\.dynamicTypeSize)
    private var dynamicTypeSize

    init(store: LocalStore, clock: AppClock = .live) {
        _vm = StateObject(wrappedValue: InsightsViewModel(store: store, now: clock.now))
        self.clock = clock
    }

    var body: some View {
        // ZStack, not Group: the lifecycle modifiers below must hang on a
        // structurally stable container (same rationale as HistoryView).
        ZStack {
            if !vm.hasLoaded {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if !vm.hasCommittedAllTime {
                EmptyState(
                    icon: "chart.line.uptrend.xyaxis",
                    title: L10n.insightsEmptyTitle.text,
                    subtitle: L10n.insightsEmptySubtitle.text
                )
            } else {
                breakdownContent
            }
        }
        .background(Theme.backgroundPrimary.ignoresSafeArea())
        .task { await vm.loadIfNeeded() }
        .onAppear {
            vm.setVisible(true)
            Task { await vm.loadIfNeeded() }
        }
        .onDisappear {
            vm.setVisible(false)
            vm.invalidate()
        }
        // A save that lands while Insights stays visible (external stop) or
        // while suspended (foreground return) reloads inside the view model,
        // which owns those two subscriptions so the real notification path
        // is unit-testable (HistoryView mirror). Period/lens selection is
        // view state and is untouched. Only the sync-cycle exit below still
        // observes from the view (it reads the view-owned sync status).
        // Same staleness as HistoryView: a sync cycle merges relay state
        // behind this view while the Profile sheet covers it, so reload on
        // exit from `.syncing` (idle or error — a failed cycle may have
        // applied partial merges before throwing).
        .onChange(of: sync.status) { _, status in
            switch status {
            case .idle, .error:
                Task { await vm.handleExternalReload() }
            case .inactive, .syncing:
                break
            }
        }
    }

    private var breakdownContent: some View {
        GeometryReader { geometry in
            // Dual-lens gate (add-wide-screen-layouts): width + text size,
            // never device or orientation. Both columns derive from the same
            // committed snapshot under one period picker and one hero total;
            // the compact lens selection is retained untouched for the
            // fallback. One outer scroll — the columns never scroll alone.
            let dual = WideLayoutPolicy.shouldShowDualInsights(
                width: geometry.size.width,
                isAccessibilitySize: dynamicTypeSize.isAccessibilitySize
            )
            let categoryBreakdown = vm.breakdown(period: period, lens: .category, calendar: clock.calendar)
            let activityBreakdown = vm.breakdown(period: period, lens: .activity, calendar: clock.calendar)
            let breakdown = lens == .category ? categoryBreakdown : activityBreakdown
            ScrollView {
                VStack(spacing: Theme.spacingMedium) {
                    periodPicker
                    if breakdown.rows.isEmpty, let empty = period.emptyText {
                        Text(empty)
                            .font(.body)
                            .foregroundStyle(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.top, Theme.spacingLarge)
                    } else {
                        hero(totalSeconds: breakdown.totalSeconds)
                        if dual {
                            dualColumns(category: categoryBreakdown, activity: activityBreakdown)
                        } else {
                            lensPicker
                            breakdownRows(breakdown)
                            if lens == .category {
                                Text(L10n.insightsFootnote.text)
                                    .font(.footnote)
                                    .foregroundStyle(Theme.textSecondary)
                                    .multilineTextAlignment(.center)
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.spacingMedium)
                .padding(.vertical, Theme.spacingSmall)
            }
        }
        .accessibilityIdentifier("InsightsList")
    }

    /// Both lenses side by side under the shared period and hero
    /// (add-wide-screen-layouts): each column scales its bars within its own
    /// lens, and the full-credit footnote stays with By category.
    private func dualColumns(category: InsightsBreakdown, activity: InsightsBreakdown) -> some View {
        HStack(alignment: .top, spacing: Theme.spacingLarge) {
            VStack(alignment: .leading, spacing: Theme.spacingSmall) {
                Text(InsightsLens.category.label)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                breakdownRows(category)
                Text(L10n.insightsFootnote.text)
                    .font(.footnote)
                    .foregroundStyle(Theme.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .top)
            VStack(alignment: .leading, spacing: Theme.spacingSmall) {
                Text(InsightsLens.activity.label)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                breakdownRows(activity)
            }
            .frame(maxWidth: .infinity, alignment: .top)
        }
    }

    private var periodPicker: some View {
        Picker(period.label, selection: $period) {
            ForEach(InsightsPeriod.allCases) { item in
                Text(item.label).tag(item)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityIdentifier("InsightsPeriodPicker")
    }

    private var lensPicker: some View {
        Picker(lens.label, selection: $lens) {
            ForEach(InsightsLens.allCases) { item in
                Text(item.label).tag(item)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityIdentifier("InsightsLensPicker")
    }

    private func hero(totalSeconds: Int) -> some View {
        VStack(spacing: Theme.spacingExtraSmall) {
            Text(HistoryViewModel.naturalDuration(totalSeconds))
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
                .monospacedDigit()
            Text("\(L10n.historyTracked.text) · \(period.label)")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
        }
        .accessibilityElement(children: .combine)
        .padding(.top, Theme.spacingSmall)
    }

    private func breakdownRows(_ breakdown: InsightsBreakdown) -> some View {
        let maxSeconds = breakdown.rows.map(\.totalSeconds).max() ?? 0
        return VStack(spacing: Theme.spacingSmall) {
            ForEach(breakdown.rows) { row in
                BreakdownRow(row: row, maxSeconds: maxSeconds)
            }
        }
    }
}

/// One breakdown row: icon, name, duration, and a proportional bar scaled to
/// the largest row (relative presence — never scaled to the hero, never
/// implying summation). Non-tappable by design (mirror-only spec).
private struct BreakdownRow: View {
    let row: InsightsBucket
    let maxSeconds: Int

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacingExtraSmall) {
            HStack(spacing: Theme.spacingSmall) {
                Image(systemName: row.icon)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: 24)
                Text(row.name)
                    .font(.body)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Spacer()
                Text(HistoryViewModel.naturalDuration(row.totalSeconds))
                    .font(.body)
                    .foregroundStyle(Theme.textPrimary)
                    .monospacedDigit()
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: Theme.cornerRadiusSmall, style: .continuous)
                        .fill(Theme.backgroundSecondary)
                    RoundedRectangle(cornerRadius: Theme.cornerRadiusSmall, style: .continuous)
                        .fill(Theme.accentPrimary)
                        .frame(width: proxy.size.width * fraction)
                }
            }
            .frame(height: 6)
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(row.name), \(HistoryViewModel.naturalDuration(row.totalSeconds))")
        .accessibilityIdentifier("InsightsRow(\(row.id))")
    }

    private var fraction: Double {
        guard maxSeconds > 0 else { return 0 }
        return Double(row.totalSeconds) / Double(maxSeconds)
    }
}

#if DEBUG
#Preview("Insights") {
    let container = AppContainer.production()
    NavigationStack {
        InsightsView(store: container.localStore)
    }
    .environmentObject(container)
    .environmentObject(container.syncController)
}
#endif
