import SwiftUI

/// The bottom-fixed Today composer row (day-planner 9.1/10.1/11.1/25.3,
/// 7.1 no-resign): the create button left of the persistent inline field
/// in the shared `FieldCard` chrome (secondary background against the
/// primary page, `minTapArea` minimum height, contrasting hairline border
/// in both appearances, Liquid Glass surface on iOS 26+), so it reads as
/// a card apart from the list.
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
        HStack(spacing: Theme.spacingSmall) {
            Button {
                vm.beginCreate()
            } label: {
                Image(systemName: "plus")
                    .font(.title3)
                    .frame(minWidth: Theme.minTapArea, minHeight: Theme.minTapArea)
            }
            .modifier(PlannerCreateButtonChrome())
            .accessibilityLabel(Text(L10n.plannerAdd.text))
            .accessibilityIdentifier("PlannerCreateButton")
            FieldCard {
                HStack(spacing: Theme.spacingSmall) {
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
            .plannerGlass(RoundedRectangle(cornerRadius: Theme.cornerRadius))
        }
        .padding(.horizontal, Theme.screenHorizontalPadding)
        .padding(.vertical, Theme.spacingSmall)
    }
}
