import SwiftUI

/// iMessage-metrics geometry for the Today entry cluster (day-planner
/// 26.1): one token source shared by the composer row and the task rows,
/// so the cluster's outer edges align with the row content edges by
/// construction (the system list default differs by OS, so neither side
/// hardcodes it). SwiftUI layout is not unit-testable — the tests pin
/// these helpers and the structural consumption (the `PlannerStartSlot`
/// precedent).
enum PlannerComposerMetrics {
    /// Compact create-button visual diameter: the 44pt target minus a
    /// `spacingSmall` halo on each side, so the disc reads iMessage-size
    /// while the 44pt target stays intact.
    static var createVisualDiameter: CGFloat { Theme.minTapArea - 2 * Theme.spacingSmall }

    /// Outer leading/trailing inset shared by the composer cluster, the
    /// chips strip, and the task rows (via explicit `listRowInsets`).
    static var outerInset: CGFloat { Theme.spacingMedium }

    /// Button↔field gap (the same breathing token the rows use between
    /// their toggle and name, so the whole screen shares one rhythm).
    static var interItemSpacing: CGFloat { Theme.spacingSmall }
}

/// The bottom-fixed Today composer row (day-planner 9.1/10.1/11.1/25.3,
/// 7.1 no-resign, 26.1 iMessage metrics): the compact circular create
/// button left of the capsule field. The button carries a 44pt target
/// around an iMessage-size accent disc (glass-layered on iOS 26+); the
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
/// inside the card). A trailing clear button (the Track × grammar — small
/// dim trailing × while editing) empties the draft without dismissing the
/// keyboard or losing focus; its visibility follows the UIKit editing state
/// mirrored from the field delegate (ground truth), not the focus flag
/// (which only issues focus requests). Return on an empty draft dismisses
/// the keyboard. A downward swipe starting on the composer dismisses
/// discretely through the field's own pan recognizer (day-planner 25.3:
/// no finger-tracking claim — a fixed field has nothing to track against;
/// the recognizer stands down under VoiceOver, where single-finger swipes
/// navigate). The composer never unmounts and no layout jumps; the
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

    var body: some View {
        HStack(spacing: PlannerComposerMetrics.interItemSpacing) {
            Button {
                vm.beginCreate()
            } label: {
                Image(systemName: "plus")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.textOnAccent)
                    .frame(
                        width: PlannerComposerMetrics.createVisualDiameter,
                        height: PlannerComposerMetrics.createVisualDiameter
                    )
                    .background(Theme.accentPrimary, in: Circle())
                    .modifier(PlannerCreateButtonChrome())
            }
            .frame(minWidth: Theme.minTapArea, minHeight: Theme.minTapArea)
            .contentShape(Rectangle())
            .accessibilityLabel(Text(L10n.plannerAdd.text))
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
                    .accessibilityAction(named: Text(L10n.plannerAdd.text)) {
                        Task { await vm.submit() }
                    }
                    if ClearButtonVisibility.shouldShow(isFocused: editing, text: vm.draft) {
                        ClearTextButton(
                            action: {
                                vm.draft = ""
                                focused.wrappedValue = true
                            },
                            accessibilityId: "PlannerComposerClear"
                        )
                    }
                }
            }
            .plannerGlass(Capsule())
        }
        .padding(.horizontal, PlannerComposerMetrics.outerInset)
        .padding(.vertical, Theme.spacingSmall)
    }
}
