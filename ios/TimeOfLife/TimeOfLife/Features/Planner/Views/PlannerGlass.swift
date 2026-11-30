import SwiftUI

/// Liquid Glass surfaces for the planner entry cluster (day-planner
/// 25.5): the composer card, the chips line, and the create button get
/// real glass on iOS 26+ and keep their exact existing Theme chrome below
/// (HistoryView `usesGlassTabBar` precedent: glass on 26+, opaque before).
///
/// The `#available` gate must wrap the glass call itself — `glassEffect`
/// and `.glass` do not exist on the iOS 18 deployment target, and a
/// Bool-typed helper cannot carry availability through the type-checker
/// (verified: Debug + Release compile warning-free).
struct PlannerGlass<S: Shape>: ViewModifier {
    let shape: S

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content
        }
    }
}

/// The create button's chrome (day-planner 25.4/26.1, neutral 27): the
/// field's own neutral surface (secondary fill + hairline, Track
/// selected-chip grammar retired with the blue disc) with Liquid Glass
/// layered in the same circle on iOS 26+, the plain surface below. The
/// disc is the compact visual only — the 44pt target lives on the button
/// frame outside this chrome, so the button reads iMessage-size while
/// staying tappable; the contrasting adaptive plus is the caller's
/// foreground.
struct PlannerCreateButtonChrome: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content.glassEffect(.regular, in: Circle())
        } else {
            content
        }
    }
}

/// One chip's surface (day-planner 25.5): capsule glass on iOS 26+ (the
/// selected chip keeps its accent-tinted fill beneath the glass so the
/// selected/isolated presentation survives the material); below 26 the
/// exact pre-glass capsule (accent or secondary fill + hairline stroke).
/// Foreground colors, the `.isSelected` trait, and identifiers are
/// identical on both paths, so VoiceOver and tests are unaffected.
struct PlannerChipGlass: ViewModifier {
    var selected: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            if selected {
                content
                    .background(Theme.accentPrimary, in: Capsule())
                    .glassEffect(.regular, in: Capsule())
            } else {
                content
                    .glassEffect(.regular, in: Capsule())
            }
        } else {
            content
                .background(selected ? Theme.accentPrimary : Theme.backgroundSecondary)
                .clipShape(Capsule())
                .overlay {
                    Capsule().stroke(
                        selected ? Theme.accentPrimary : Theme.hairline,
                        lineWidth: 0.7
                    )
                }
        }
    }
}

extension View {
    /// Layers Liquid Glass in `shape` over the view on iOS 26+; identity
    /// below (the caller keeps its own fallback chrome).
    func plannerGlass<S: Shape>(_ shape: S) -> some View {
        modifier(PlannerGlass(shape: shape))
    }
}
