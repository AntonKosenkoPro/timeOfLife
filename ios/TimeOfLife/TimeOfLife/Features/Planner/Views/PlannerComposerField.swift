import SwiftUI
import UIKit

// swiftlint:disable file_length
// (hosts the single-line text-view subclass, the representable, and the
// coordinator; splitting the control is future work, not this change.)

/// The Today composer field (day-planner spec 7.1): a UIKit-backed inline
/// field that submits on Return while DECLINING the default resign, so the
/// field never leaves first responder across a submit — no dismiss/reopen
/// cycle of any duration. SwiftUI `onSubmit` offers no resign suppression
/// (the 6.1 next-tick re-assertion still flashed, because Return resigns
/// first at dispatch); the `UITextView` delegate answers a Return newline
/// with `false` and runs the custom submit without resigning.
///
/// HOW THIS MATCHES IMESSAGE (issue #269 follow-up, researched 2026-12-02
/// by driving the real Messages app): the compose field exposes BOTH
/// scroll bars in AX — it is a `UITextView`, not a `UITextField`; a slow
/// downward drag starting ON the field dismisses discretely (the keyboard
/// stays up for the whole drag) for scrollable and non-scrollable content
/// alike; any touch visibly bounces the entry — `UIScrollView`
/// rubber-banding, which a field can never do. This composer keeps the
/// established single-line contract (long text scrolls inside instead of
/// growing the capsule) with the native control: a `UITextView` locked to
/// one line by the text container (`maximumNumberOfLines = 1`, untracked
/// infinite width so the line never wraps and scrolls horizontally), and a
/// translation-gated `UIPanGestureRecognizer` for the discrete dismiss (a
/// velocity-gated swipe only fires on fast flicks — the 1-in-5 cause).
///
/// The same field instance survives draft-clear, chips-line mount/unmount,
/// and snapshot reload (stable representable identity — never re-created
/// with `.id()`), so UIKit never drops first responder. Styling,
/// placeholder, sentences autocapitalization, autocorrection,
/// VoiceOver behavior, the chip fill path, and the
/// invalid-submit-keeps-draft rule all match the previous field; focus
/// intent still flows through the caller's `FocusState`.
final class PlannerDismissTextView: UITextView {
    /// Fired once per touch when a downward drag ends on the field.
    var onDownwardDrag: (() -> Void)?

    /// Placeholder label (the `InputTextView` pattern — `UITextView` has no
    /// native placeholder): same font as the text, secondary color, pinned
    /// to the text origin; hidden whenever the text is non-empty.
    let placeholderLabel = UILabel()

    private var dragStart: CGPoint?

    /// Single-line ideal height (the `UITextField` parity the capsule
    /// metrics assume): one line of the current typeface plus the
    /// container insets. A scrolling `UITextView` reports NO intrinsic
    /// size on its own (`UIScrollView` has none) — and `sizeThatFits`
    /// follows the laid-out content, which is empty (zero) before the
    /// first keystroke — so without this the representable lays out at
    /// zero height: taps fall through, the placeholder never draws, and
    /// assistive tech sees nothing. The height never depends on text
    /// length (the container lock keeps one laid-out line), so long text
    /// scrolls horizontally inside instead of growing the capsule.
    private var singleLineHeight: CGFloat {
        (font?.lineHeight ?? UIFont.systemFont(ofSize: UIFont.systemFontSize).lineHeight)
            + textContainerInset.top + textContainerInset.bottom
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: singleLineHeight)
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: size.width, height: singleLineHeight)
    }

    override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        configureSingleLine()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// The iMessage single-line lock: one laid-out line on an untracked
    /// infinite-width container, so text never wraps and the height never
    /// depends on text length — long text scrolls horizontally inside with
    /// native rubber-banding. `isScrollEnabled` stays on (it is what makes
    /// the view a scroll view: bounce, loupe, caret scrolling).
    private func configureSingleLine() {
        isScrollEnabled = true
        showsHorizontalScrollIndicator = false
        showsVerticalScrollIndicator = false
        // The view owns dismissal (discrete resign below); never let the
        // scroll view drive the keyboard itself.
        keyboardDismissMode = .none
        textContainer.maximumNumberOfLines = 1
        textContainer.lineBreakMode = .byClipping
        textContainer.widthTracksTextView = false
        textContainer.size = CGSize(
            width: CGFloat.greatestFiniteMagnitude,
            height: CGFloat.greatestFiniteMagnitude
        )
        textContainer.lineFragmentPadding = 0
    }

    /// Vertically centers the single line (the `UITextField` parity the
    /// capsule metrics assume — a text view top-aligns by default).
    /// Equality-guarded: setting the inset re-triggers layout, so an
    /// unguarded write would loop.
    override func layoutSubviews() {
        super.layoutSubviews()
        let lineHeight = font?.lineHeight ?? 0
        guard lineHeight > 0, bounds.height > 0 else { return }
        let pad = max(0, (bounds.height - lineHeight) / 2)
        if abs(textContainerInset.top - pad) > 0.5 {
            textContainerInset.top = pad
            textContainerInset.bottom = pad
        }
        let originX = textContainerInset.left + textContainer.lineFragmentPadding
        let labelFrame = CGRect(
            x: originX,
            y: textContainerInset.top,
            width: max(0, bounds.width - originX * 2),
            height: lineHeight
        )
        if placeholderLabel.frame != labelFrame {
            placeholderLabel.frame = labelFrame
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        dragStart = touches.first?.location(in: self)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        defer { dragStart = nil }
        // Fallback verdict for clean began→ended sequences (when the loupe
        // takes over the sequence ends cancelled and the pan owns it).
        // Taps and upward/level drags never dismiss.
        guard let start = dragStart, let end = touches.first?.location(in: self) else { return }
        if PlannerComposerField.isDownwardDismissDrag(from: start, to: end) {
            onDownwardDrag?()
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        dragStart = nil
    }
}

struct PlannerComposerField: UIViewRepresentable {
    @Binding var text: String
    let placeholder: String
    /// Focus intent (issue #82 precedent: the binding belongs on the field
    /// itself — never on a wrapper container).
    let focused: FocusState<Bool>.Binding
    let accessibilityIdentifier: String
    /// Fired on Return INSTEAD of the default newline (the view submits the
    /// composer draft, as the old `onSubmit` did).
    let onReturn: () -> Void
    /// UIKit editing-state mirror (day-planner 11.1): the `focused`
    /// binding only issues focus requests — it never observes UIKit-side
    /// focus back. The delegate is ground truth for "while editing".
    var onEditingChanged: (Bool) -> Void = { _ in }

    /// Whether the Return key may take its default resign instead of
    /// submitting (day-planner 18.3, sole dismiss path since 21.1): an
    /// empty (or whitespace-only) draft
    /// is invalid for submit, so Return dismisses the keyboard — the only
    /// submit-path resign allowed. Any submittable text declines the
    /// resign and runs `onReturn` instead (day-planner 7.1, pinned by the
    /// focus-lifetime suite). Pinned here because the dispatch verdict is
    /// unit-testable while the resign itself is UIKit default behavior.
    /// Whether a drag from `start` to `current` counts as a discrete
    /// downward dismiss (day-planner 25.3): dominantly downward past touch
    /// slop. Pure and unit-testable (the `shouldResignOnReturn` precedent);
    /// the touch-fallback path feeds it live touch coordinates while the
    /// pan recognizer feeds it cumulative translation — both share this
    /// one gate, so taps, typing, and horizontal selection drags never
    /// dismiss.
    static func isDownwardDismissDrag(from start: CGPoint, to current: CGPoint) -> Bool {
        let dy = current.y - start.y
        return dy > 24 && abs(dy) > abs(current.x - start.x)
    }

    static func shouldResignOnReturn(text: String) -> Bool {
        ActivityName.normalized(text).isEmpty
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> PlannerDismissTextView {
        let field = PlannerDismissTextView()
        field.delegate = context.coordinator
        field.font = .preferredFont(forTextStyle: .body)
        field.textColor = UIColor(Theme.textPrimary)
        field.backgroundColor = .clear
        field.textContainerInset = .zero
        field.autocapitalizationType = .sentences
        field.autocorrectionType = .yes
        field.returnKeyType = .done
        field.text = text
        field.accessibilityIdentifier = accessibilityIdentifier
        // A `UITextView` is a scroll-view container, which SwiftUI does not
        // bridge to accessibility by default (the field predecessor was an
        // element out of the box): without this the field is invisible to
        // assistive tech and to the probes' `textViews` queries. The
        // placeholder label itself stays hidden (decorative).
        field.isAccessibilityElement = true
        field.placeholderLabel.isAccessibilityElement = false
        // Placeholder (the `InputTextView` pattern): same typeface as the
        // text, secondary color, single line at the text origin.
        field.placeholderLabel.font = field.font
        field.placeholderLabel.textColor = UIColor(Theme.textSecondary)
        field.placeholderLabel.text = placeholder
        field.placeholderLabel.numberOfLines = 1
        field.placeholderLabel.isHidden = !text.isEmpty
        field.addSubview(field.placeholderLabel)
        // Single-line geometry: without required vertical priorities
        // SwiftUI stretches the representable to fill the available area
        // (observed 322 pt tall), swallowing taps below the composer.
        // The 1-line text-container lock above fixes the content height;
        // these pins fix the frame — belt and braces (the pre-fix field
        // stretched on device with the content pin alone absent).
        field.setContentHuggingPriority(.required, for: .vertical)
        field.setContentCompressionResistancePriority(.required, for: .vertical)
        // Discrete pan-down dismiss (day-planner 25.3, issue #269.4,
        // iMessage parity): translation-gated, so slow and fast drags alike
        // dismiss (a velocity-gated swipe only fires on fast flicks). Never
        // fires for taps, typing, or horizontal drags (shared threshold
        // gate); `cancelsTouchesInView` stays off and simultaneous
        // recognition stays on, so caret, selection, and scrolling survive.
        // An active selection, an in-flight IME composition, or VoiceOver
        // stands the gesture down. The resign is genuine, so the end-echo
        // gate latches it shut. Target is the coordinator (a recognizer
        // retains its target — targeting the field would cycle).
        let pan = UIPanGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handlePan(_:))
        )
        pan.maximumNumberOfTouches = 1
        pan.cancelsTouchesInView = false
        pan.delegate = context.coordinator
        field.addGestureRecognizer(pan)
        // The shared dismiss callback (touch fallback above and the pan
        // recognizer both funnel here — a double report resigns twice and
        // the second is a no-op past first responder, so no once-guard is
        // needed). VoiceOver stands the gesture down; the resign is genuine
        // (delegate `didEnd` fires), so the end-echo gate latches it shut.
        field.onDownwardDrag = { [weak field] in
            guard !UIAccessibility.isVoiceOverRunning else { return }
            field?.resignFirstResponder()
        }
        if focused.wrappedValue {
            // Not in a window yet: defer until the runloop mounts the view.
            DispatchQueue.main.async { [weak field] in
                _ = field?.becomeFirstResponder()
            }
        }
        return field
    }

    func updateUIView(_ uiView: PlannerDismissTextView, context: Context) {
        // External writes only (submit clears the draft, a chip fills
        // it): never echo the in-flight keystroke back, so the cursor stays
        // put while typing.
        if uiView.text != text {
            uiView.text = text
        }
        uiView.placeholderLabel.text = placeholder
        uiView.placeholderLabel.isHidden = !text.isEmpty
        // Dynamic Type follows the system setting without a restart (the
        // field class has no `adjustsFontForContentSizeCategory` of its
        // own — the `UITextField` predecessor did — so re-resolve the
        // typeface on every update pass; SwiftUI re-runs this on trait
        // changes).
        let font = UIFont.preferredFont(forTextStyle: .body)
        if uiView.font?.pointSize != font.pointSize {
            uiView.font = font
            uiView.placeholderLabel.font = font
        }
        uiView.accessibilityIdentifier = accessibilityIdentifier
        // Become-only, mirroring SwiftUI `.focused`: the binding asserts
        // focus (initial entry, chip tap) and the begin-echo keeps it
        // truthful — but the binding is an async focus-engine request, so
        // a resign-triggered update storm can read a still-true intent.
        // The end-echo gate (day-planner 24.1) blocks re-acquire after ANY
        // genuine resign — empty Return, drag dismiss, system — until a
        // genuine begin unlatches it. The §22 dispatch clear stays as
        // defense in depth; the gate alone carries the device.
        if focused.wrappedValue, !uiView.isFirstResponder, !context.coordinator.observedResign {
            _ = uiView.becomeFirstResponder()
        }
    }

    final class Coordinator: NSObject, UITextViewDelegate, UIGestureRecognizerDelegate {
        private var parent: PlannerComposerField
        /// End-echo (day-planner 24.1): the last delegate-observed
        /// first-responder state — ground truth. A `FocusState` write is a
        /// focus-engine request, not a synchronous store set: the §22
        /// dispatch write may not have flushed when the resign-triggered
        /// update storm runs `updateUIView`, which then reads the
        /// still-true intent and re-grabs — the keyboard never dismisses
        /// (the Hold dismiss probe reproduced this on sim AND device with
        /// the real keyboard path; hosted unit tests stay green either way
        /// because no software keyboard presents in a unit host). A genuine
        /// resign latches this; only a genuine begin unlatches it; update
        /// passes never re-acquire while latched — every resign sticks,
        /// whatever the flush timing. Harmless when spuriously latched
        /// (e.g. a steal while focused): `becomeFirstResponder` is only
        /// ever attempted while NOT first responder, and any real begin
        /// clears the latch.
        private(set) var observedResign = false
        /// Pan-dismiss once-guard per touch (the recognizer reports
        /// `.changed` continuously — the dismiss fires once, on the first
        /// pass that crosses the shared threshold).
        private var panFired = false
        /// Whether the pan stood down for an in-progress selection or IME
        /// composition (recorded at `.began`, when the intent is known).
        private var panSuppressed = false

        init(_ parent: PlannerComposerField) {
            self.parent = parent
        }

        /// Lets the text system's own recognizers (loupe, selection,
        /// scrolling) proceed alongside the dismiss pan: the pan never
        /// claims touches (`cancelsTouchesInView` is off) and only resigns
        /// past the shared downward threshold, so typing, caret placement,
        /// selection, and horizontal scrolling are untouched. Foreign
        /// recognizers (any other view's) stay non-simultaneous.
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            otherGestureRecognizer.view === gestureRecognizer.view
        }

        /// Discrete pan-down dismiss (day-planner 25.3, issue #269.4,
        /// iMessage parity): touch-down translation feeds the shared gate,
        /// so slow and fast drags dismiss alike. An in-progress selection
        /// or IME composition recorded at `.began` stands the touch down;
        /// VoiceOver stands it down too. The resign is genuine, so the
        /// end-echo gate latches it shut.
        @objc
        func handlePan(_ recognizer: UIPanGestureRecognizer) {
            guard let view = recognizer.view as? UITextView else { return }
            switch recognizer.state {
            case .began:
                panFired = false
                panSuppressed = view.selectedRange.length > 0 || view.markedTextRange != nil
            case .changed:
                guard !panFired, !panSuppressed else { return }
                let translation = recognizer.translation(in: view)
                if PlannerComposerField.isDownwardDismissDrag(from: .zero, to: translation) {
                    panFired = true
                    guard !UIAccessibility.isVoiceOverRunning else { return }
                    view.resignFirstResponder()
                }
            case .ended, .cancelled, .failed:
                panFired = false
                panSuppressed = false
            default:
                break
            }
        }

        /// The `UITextView` editing mirror (day-planner 11.1 ground truth):
        /// reports the text and drives the trailing clear button.
        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
            (textView as? PlannerDismissTextView)?.placeholderLabel.isHidden = !textView.text.isEmpty
        }

        /// Return dispatch (day-planner 18.3, sole dismiss path since
        /// 21.1): the view never inserts newlines — a Return newline is
        /// answered with `false` and routed instead (empty draft resigns
        /// explicitly; anything else submits WITHOUT resigning, so the
        /// keyboard never animates away). The verdict reads the view itself
        /// (ground truth at dispatch), not the binding. The §22 dispatch
        /// clear plus the `textViewDidEndEditing` end-echo gate (24.1) keep
        /// the dismissal stuck. Pasted multiline text routes the same way.
        func textView(
            _ textView: UITextView,
            shouldChangeTextIn range: NSRange,
            replacementText text: String
        ) -> Bool {
            guard text.contains("\n") else { return true }
            if PlannerComposerField.shouldResignOnReturn(text: textView.text) {
                parent.focused.wrappedValue = false
                textView.resignFirstResponder()
            } else {
                parent.onReturn()
            }
            return false
        }

        /// Echoes focus INTO the binding only: the binding asserts focus
        /// (initial entry, chip tap, steal recovery) but never
        /// relinquishes it — resigns arrive solely from the system. The
        /// unlatch here is the other half of the end-echo (day-planner
        /// 24.1): a genuine begin is the ONLY thing that re-arms
        /// re-acquire after a genuine resign — the user refocusing is what
        /// releases the gate, never an update pass. The UIKit editing
        /// state itself is reported separately through `onEditingChanged`
        /// (the binding never observes UIKit-side focus back, so it cannot
        /// drive visibility).
        func textViewDidBeginEditing(_ textView: UITextView) {
            observedResign = false
            parent.focused.wrappedValue = true
            parent.onEditingChanged(true)
        }

        /// End-echo, latching half (day-planner 24.1): mirrors the
        /// UIKit-side resign into the editing state (visibility) AND latches
        /// the observed resign, so the next update pass cannot re-acquire
        /// (see `updateUIView`). The `focused` binding is deliberately left
        /// for the §22 dispatch write / SwiftUI reconcile — the gate alone
        /// decides re-acquire.
        func textViewDidEndEditing(_ textView: UITextView) {
            observedResign = true
            parent.onEditingChanged(false)
        }
    }
}
