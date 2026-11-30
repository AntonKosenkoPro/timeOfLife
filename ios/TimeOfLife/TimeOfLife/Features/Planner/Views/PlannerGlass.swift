import SwiftUI

/// Liquid Glass surfaces for the planner entry cluster (day-planner
/// 25.5): the composer card, the chips line, and the create button get
/// real glass on iOS 26+ and keep their exact existing Theme chrome below
/// (HistoryView `usesGlassTabBar` precedent: glass on 26+, opaque before).
///
/// The `#available` gate alone cannot carry this: `glassEffect` ships
/// with the iOS 26 SDK, so an older toolchain (CI macos-15 lane) never
/// sees the declaration and fails even inside `#available`. The
/// `compiler(>=6.2)` floor (first toolchain with the iOS 26 SDK) keeps
/// native glass where available with a runtime gate, and the plain Theme
/// chrome otherwise.
struct PlannerGlass<S: Shape>: ViewModifier {
    let shape: S

    @ViewBuilder
    func body(content: Content) -> some View {
#if compiler(>=6.2)
        if #available(iOS 26, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content
        }
#else
        content
#endif
    }
}

/// The create button's chrome (day-planner 25.4/26.1, neutral 27): the
/// field's own neutral surface (secondary fill + hairline) with Liquid
/// Glass layered in the same circle on iOS 26+, the plain surface below.
/// The disc matches the capsule's rendered height — only the 44pt floor
/// lives on the button frame outside this chrome. The monochrome compose
/// glyph is the caller's foreground.
struct PlannerCreateButtonChrome: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
#if compiler(>=6.2)
        if #available(iOS 26, *) {
            content.glassEffect(.regular, in: Circle())
        } else {
            content
        }
#else
        content
#endif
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
#if compiler(>=6.2)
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
            fallback(content)
        }
#else
        fallback(content)
#endif
    }

    @ViewBuilder
    private func fallback(_ content: Content) -> some View {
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

extension View {
    /// Layers Liquid Glass in `shape` over the view on iOS 26+; identity
    /// below (the caller keeps its own fallback chrome).
    func plannerGlass<S: Shape>(_ shape: S) -> some View {
        modifier(PlannerGlass(shape: shape))
    }
}
