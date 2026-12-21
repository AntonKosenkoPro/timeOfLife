## Context

`AppShellView` owns a stable `TabView(selection: $vm.selectedTab)` with three independent navigation stacks. Its `vm.$selectedTab` subscriber calls `reloadTrack()` on every publish of `.track` after the initial value, refreshing both Track and Today. History and Insights instead manage visibility and invalidation on their own stable root containers. Even assigning the current tab at a boundary risks unnecessary work.

The [shell contract](../../specs/app-shell/spec.md) protects pushed navigation and launch selection. The active `optional-account-sync` and `add-wide-screen-layouts` deltas also apply: guests share this shell, Profile is a sheet, and Today can share the Track root. See the [proposal](proposal.md) and [swipe scenarios](specs/app-shell/spec.md).

## Goals / Non-Goals

**Goals:** Keep one selection binding and one decision per touch sequence. Give each root control over where the shortcut can start. Separate the testable decision from touch delivery.

**Non-Goals:** A second navigation model, changes to `LocalStore`, timer or link handling, per-frame shell updates, and custom paging animations.

## Decisions

### 1. Commit through the existing selection binding

Use an explicit neighbor mapping for `AppShellViewModel.Tab`. Left advances in declaration order; right reverses it. Return no destination at the ends. This matches the linear tab bar and prevents an outward swipe from jumping across History. On a valid release, assign the neighbor once. Keep the existing `StateObject`, stack paths, labels and `TabTrack` / `TabHistory` / `TabInsights` identifiers. Leave reloads to the existing subscribers and appearance handlers.

SwiftUI's `.page` style supplies scrolling pages and an index presentation. Adopting it would change the native tab controls and require validating adjacent-page appearance against visibility-driven reloads. Keeping the current style also preserves the existing Reduce Motion behavior without adding an animated offset or preview.

### 2. Recognize intent locally

Use a small root modifier with an iOS 18 `UIGestureRecognizerRepresentable` pan and coordinator. Follow `PlannerComposerField`'s pattern of observing movement alongside native scrolling and extracting a pure decision. A blanket simultaneous `DragGesture` on `TabView` would observe child drags too; high priority could steal scrolling. Filter starts before recognizing, allow simultaneous vertical scrolling, and leave controls and system edge gestures alone. Avoid a hit-testing overlay or private view hierarchy inspection.

| Surface | Eligible starts | Reserved starts |
| --- | --- | --- |
| Track | Timer and open space in `TrackContent` in either layout | UIKit controls, horizontally scrolling content and the entire embedded `PlannerView` (SwiftUI buttons/chips consume no horizontal drag, so they stay eligible — as History rows require) |
| History | Empty state, headers and list including entry rows | Search, toolbar, an active long press or context menu |
| Insights | Empty state, summary and breakdown in either column | Period and lens controls, any horizontally scrollable content |

Use the content boundaries themselves where possible: attach on the timer side of `WideTrackView`, never the enclosing split. Where controls share a container, exclude their actual bounds in the root's coordinate space at touch-down. Do not infer ownership from whether a child can scroll farther. History rows have tap and context-menu actions but no horizontal action (`history-entry-list`, “No other row actions”). A horizontal drag may select a tab without acting on the entry.

Start with a one-finger pan away from the outer 24 pt at each side of the window. At the first meaningful motion (12 pt), require horizontal travel at least twice the vertical travel. Reject a vertical or ambiguous start for the entire drag. On normal release require at least 60 pt net horizontal travel in the original direction and the same dominance. These are initial tuning values for compact and wide testing. Use actual displacement, so a short flick or a return to the origin stays put. Never publish provisional selection.

### 3. Treat loss of eligibility as cancellation

Check the source tab and its own empty path (`isTabBarHidden(path:)`), existing tab bar visibility, modal state and editing state at touch-down. Use actual search/composer focus as well as keyboard visibility: a hardware keyboard can leave focus active, and `historySearchHidesTabBar` can remain true after dismissal. Suspend recognition for VoiceOver and Switch Control, including changes while the shell is mounted. Preserve normal tab taps whenever the bar is available.

Discard an in-flight candidate on cancellation, loss of eligibility, root disappearance, compact/wide transition, selection change or a claimed Track/Stop link, including a request for the already selected tab. Recheck the source and gates at release. A drag begun on a pushed screen or sheet cannot become eligible as it dismisses. Keep transient recognition state local; observe the existing navigation events without claiming a request a second time.

## Risks / Trade-offs

- **A simultaneous recognizer can still interfere with a list or long press** → Exercise populated and empty roots on iOS 18 and a current runtime. Verify tap, menu, diagonal pull, scroll and interactive back as well as successful swipes. Narrow recognition if a child loses an interaction.
- **Fewer eligible starts on a busy Track screen** → Keep the timer surface usable at accessibility text sizes and on both Duo layouts. Test a timer-side swipe beside a planner row swipe; neither interaction may trigger the other.
- **Redundant selection can cause an invisible extra reload** → Before implementation, record a failing Swift Testing check for the four transitions, both boundaries and publication count, or document infeasibility and substitute evidence per `docs/project-context.md` S3/S5. Verify the same cases green, compare swipe and tap lifecycle effects, prune temporary probes and rerun final checks. (Recorded at apply: red build failure first, then green; simulator checks additionally caught a recognizer `isEnabled` latch after search editing, fixed by filtering live in the delegate instead of toggling.)

## Research

Context7, 2026-12-21. SwiftUI queries use the **iOS 18 SDK via Xcode 16+** pin. The gesture thresholds and exclusions above are product choices to verify on device.

- Topic — `/websites/developer_apple_swiftui`: “iOS 18 SDK via Xcode 16+: TabView selection binding and default tab bar versus page style scrolling and page indicators”. [TabView](https://developer.apple.com/documentation/swiftui/tabview) supports programmatic selection; [page](https://developer.apple.com/documentation/swiftui/tabviewstyle/page) provides paged scrolling.
- Apple API — `/websites/developer_apple_swiftui`: “iOS 18 SDK via Xcode 16+: simultaneousGesture DragGesture precedence with child gestures and UIGestureRecognizerRepresentable coordinator for gesture arbitration”. [Simultaneous gestures](https://developer.apple.com/documentation/swiftui/view/simultaneousgesture(_:including:)) allow concurrent recognition; the [coordinator](https://developer.apple.com/documentation/swiftui/uigesturerecognizerrepresentable/makecoordinator(converter:)-504ge) supports local gesture coordination on iOS 18.
- HIG — `/websites/developer_apple_design_human-interface-guidelines`: “Custom swipe gestures as shortcuts: accessible onscreen alternatives and avoiding conflicts with standard gestures”. [Gestures](https://developer.apple.com/design/human-interface-guidelines/gestures) and [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility) support keeping the visible controls and yielding to system gestures.
- External setup/best practices waived: this change uses Apple frameworks already in the iOS target and introduces no third-party library or service.
