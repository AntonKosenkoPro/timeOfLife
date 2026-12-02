import SwiftUI

/// iMessage-metrics geometry for the Today entry cluster (day-planner
/// 26.1): one token source shared by the composer row and the task rows,
/// so the cluster's outer edges align with the row content edges by
/// construction (the system list default differs by OS, so neither side
/// hardcodes it). SwiftUI layout is not unit-testable — the tests pin
/// these helpers and the structural consumption (the `PlannerStartSlot`
/// precedent).
enum PlannerComposerMetrics {
    /// Outer leading/trailing inset shared by the composer cluster, the
    /// chips strip, and the task rows (via explicit `listRowInsets`).
    static var outerInset: CGFloat { Theme.spacingMedium }

    /// Button↔field gap (the same breathing token the rows use between
    /// their toggle and name, so the whole screen shares one rhythm).
    static var interItemSpacing: CGFloat { Theme.spacingSmall }

    /// Vertical breathing gap for the whole entry cluster (day-planner
    /// 27): one token sets all three visible gaps — list→chips (the
    /// chips strip's top padding), chips→field (the composer's top
    /// padding, the strip carries none below so the gap never doubles),
    /// and field→keyboard (the composer's bottom padding). Even by
    /// construction, including the No-match placeholder (same row
    /// height as a chip).
    static var verticalGap: CGFloat { Theme.spacingSmall }
}

/// The bottom-fixed Today composer row (day-planner 9.1/10.1/11.1/25.3,
/// 7.1 no-resign, 26.1 capsule field, 27 neutral compose disc): a circular
/// compose button left of the capsule field. The disc matches the field's
/// rendered height (min 44pt target) in the field's own secondary surface
/// + hairline, glass-layered on iOS 26+; the compose glyph is monochrome
/// adaptive. The button opens the editor sheet in create mode — it never
/// submits the draft (the `+`-implies-submit confusion is why the plus
/// went away).
/// field is a true capsule (radius always half the height, continuous —
/// no boxy fixed-radius corners) in the shared `FieldCard` chrome
/// (secondary background against the primary page, `minTapArea` minimum
/// height, contrasting hairline border, Liquid Glass surface on iOS 26+).
/// The cluster spans the row with `outerInset` on both sides and
/// `interItemSpacing` between button and field, matching the task rows'
/// explicit insets — even insets, no ragged indents.
///
/// Return appends one task at the end, clears the draft, scrolls the new
/// row into view, and focus never leaves — the UIKit-backed field declines
/// the Return default resign at dispatch (day-planner 7.1), so the keyboard
/// never animates away no matter how slow the store/reload round-trip is.
/// The create button opens the editor sheet in create mode (day-planner
/// 25.4, no delete affordance); the composer's Add accessibility action is
/// the VoiceOver submit path (day-planner 11.1, no visible Add affordance
/// inside the card). A trailing clear button (Mail-search grammar — a
/// bright adaptive filled glyph near the trailing capsule cap,
/// day-planner 27) empties the draft without dismissing the
/// keyboard or losing focus; its visibility follows the UIKit editing state
/// mirrored from the field delegate (ground truth), not the focus flag
/// (which only issues focus requests). Return on an empty draft dismisses
/// the keyboard. A downward swipe starting on the composer dismisses
/// discretely through the field's own swipe recognizer (day-planner 25.3,
/// issue #269.4: discrete — no finger-tracking claim — with the raw-touch
/// observation as fallback; the recognizer stands down under VoiceOver,
/// where single-finger swipes navigate). The composer never unmounts and no layout jumps; the
/// representable keeps its stable identity inside the card, so
/// first-responder survival is unchanged.
struct PlannerComposerRow: View {
    @ObservedObject var vm: PlannerViewModel
    /// Focus intent (issue #82 precedent — the binding belongs on the
    /// field itself, passed straight through to `PlannerComposerField`).
    let focused: FocusState<Bool>.Binding
    /// UIKit editing state of the field (drives the clear-button
    /// visibility).
    @Binding var editing: Bool
    /// The measured capsule height (day-planner 27): the compose disc
    /// matches the field's rendered height — including clear-button and
    /// Dynamic Type growth — instead of a fixed compact visual.
    @State private var cardHeight: CGFloat = Theme.minTapArea

    var body: some View {
        HStack(spacing: PlannerComposerMetrics.interItemSpacing) {
            Button {
                vm.beginCreate()
            } label: {
                Image(systemName: "square.and.pencil")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(
                        width: max(Theme.minTapArea, cardHeight),
                        height: max(Theme.minTapArea, cardHeight)
                    )
                    .background(Theme.backgroundSecondary, in: Circle())
                    .overlay {
                        Circle().stroke(Theme.hairline, lineWidth: 0.7)
                    }
                    .modifier(PlannerCreateButtonChrome())
            }
            .frame(minWidth: Theme.minTapArea, minHeight: Theme.minTapArea)
            .contentShape(Rectangle())
            .accessibilityLabel(Text(L10n.plannerCreateTitle.text))
            .accessibilityIdentifier("PlannerCreateButton")
            FieldCard(shape: Capsule()) {
                HStack(spacing: PlannerComposerMetrics.interItemSpacing) {
                    PlannerComposerField(
                        text: $vm.draft,
                        placeholder: L10n.plannerComposerPlaceholder.text,
                        focused: focused,
                        accessibilityIdentifier: "PlannerComposerField",
                        onReturn: { Task { await vm.submit() } },
                        onEditingChanged: { editing = $0 }
                    )
                    // Single-line lock (issue #269.1): the representable
                    // keeps its intrinsic single-line height instead of
                    // stretching to fill (the `fixedSize` precedent used by
                    // every other text surface) — the capsule height then
                    // depends only on font/Dynamic Type with the `FieldCard`
                    // `minTapArea` floor, never on text length; long text
                    // scrolls horizontally inside the field exactly like an
                    // ordinary one-line entry.
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAction(named: Text(L10n.plannerAdd.text)) {
                        Task { await vm.submit() }
                    }
                    if ClearButtonVisibility.shouldShow(isFocused: editing, text: vm.draft) {
                        ClearTextButton(
                            action: {
                                vm.draft = ""
                                focused.wrappedValue = true
                            },
                            accessibilityId: "PlannerComposerClear",
                            prominent: true
                        )
                    }
                }
            }
            .plannerGlass(Capsule())
            .background(
                GeometryReader { geo in
                    Color.clear
                        .onAppear { cardHeight = geo.size.height }
                        .onChange(of: geo.size.height) { _, height in cardHeight = height }
                }
            )
        }
        .padding(.horizontal, PlannerComposerMetrics.outerInset)
        .padding(.vertical, PlannerComposerMetrics.verticalGap)
    }
}
