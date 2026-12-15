import SwiftUI
import UIKit

/// UIKit-backed multiline notes field owning the Scan Text responder.
///
/// SwiftUI `TextEditor` gives no handle to its backing `UITextView`, so a
/// one-tap native Scan Text launcher cannot target it. This bridge owns a
/// single `UITextView` so the system `captureTextFromCamera` action, the
/// selection, and the marked-text lifecycle all belong to the same
/// responder. Scanned text flows through the existing `text` binding exactly
/// like typing; provisional scan previews (marked text) never touch the
/// binding, so the counter, Track dirty state, and Stop/review boundaries
/// stay unchanged.
struct NotesEditorTextView: UIViewRepresentable {
    @Binding var text: String
    var isInputDisabled: Bool
    var focused: FocusState<Bool>.Binding
    /// Whether the responder holds provisional marked text (scan preview or
    /// IME composition). Mirrored out so the page can hide its empty-state
    /// placeholder while a preview is visibly composed — without publishing
    /// the preview to `text` (draft, counter, and dirty state stay clean).
    @Binding var isComposing: Bool

    /// Whether the Scan Text accessory should be visible. Pure gate so the
    /// button never appears as a dead control: hidden whenever notes input
    /// is disabled or the system action is unavailable on this device.
    static func shouldShowScan(isInputDisabled: Bool, canPerformScan: Bool) -> Bool {
        !isInputDisabled && canPerformScan
    }

    /// Whether a `textViewDidChange` callback carries committed text.
    /// A non-nil marked range means the native scanner (or IME) is still
    /// composing a preview — provisional, never draft state.
    static func shouldPublishText(hasMarkedText: Bool) -> Bool {
        !hasMarkedText
    }

    /// Whether the empty-state placeholder should show. An empty draft with
    /// an active composition still renders the preview text in the field, so
    /// the placeholder must step aside until the preview commits or clears.
    static func showsPlaceholder(draftIsEmpty: Bool, hasMarkedText: Bool) -> Bool {
        draftIsEmpty && !hasMarkedText
    }

    /// Whether an external binding write may overwrite the view's text.
    /// Never clobber an active composition; never set identical text (which
    /// would reset the caret/selection for no change).
    static func shouldApplyExternalText(hasMarkedText: Bool, current: String, incoming: String) -> Bool {
        !hasMarkedText && current != incoming
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.font = .preferredFont(forTextStyle: .body)
        textView.adjustsFontForContentSizeCategory = true
        textView.textColor = UIColor(Theme.textPrimary)
        textView.backgroundColor = .clear
        textView.isEditable = !isInputDisabled
        textView.isSelectable = true
        textView.isScrollEnabled = true
        // Restores the page's `.scrollDismissesKeyboard(.interactively)`
        // contract (the pre-bridge TextEditor semantic): the modifier does
        // not reach a UIKit-owned scroll view, whose dismiss mode defaults
        // to `.none`.
        textView.keyboardDismissMode = .interactive
        textView.autocapitalizationType = .sentences
        textView.autocorrectionType = .yes
        textView.returnKeyType = .default
        textView.text = text
        textView.accessibilityIdentifier = "NotesEditorTextView"
        context.coordinator.scanContainer = makeScanAccessory(for: textView, coordinator: context.coordinator)
        refreshScanAccessory(textView)
        return textView
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        context.coordinator.parent = self
        if Self.shouldApplyExternalText(
            hasMarkedText: uiView.markedTextRange != nil,
            current: uiView.text ?? "",
            incoming: text
        ) {
            uiView.text = text
        }
        uiView.isEditable = !isInputDisabled
        refreshScanAccessory(uiView)
        // First responder is owned by SwiftUI's focus engine through the
        // page's `.focused` binding — deliberately no manual
        // `becomeFirstResponder` here. A manual claim issued from this pass
        // never fires (a bare `FocusState` write without a `.focused`
        // participant does not reach the representable), and any deferred
        // block would carry a stale intent across pop/clear. The delegate
        // echo below keeps the binding truthful for the engine instead.
    }

    /// Builds the slim leading icon-plus-label accessory. The visible
    /// title/image come from the system capture action (localized by iOS);
    /// the tap handler captures the view weakly so the accessory never
    /// retains its owning text view.
    private func makeScanAccessory(for textView: UITextView, coordinator: Coordinator) -> UIView {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: Theme.minTapArea))
        container.backgroundColor = .clear
        let probe = UIAction.captureTextFromCamera(responder: textView, identifier: nil)
        let action = UIAction(title: probe.title, image: probe.image) { [weak textView] _ in
            textView?.captureTextFromCamera(nil)
        }
        let button = UIButton(primaryAction: action)
        button.accessibilityIdentifier = "NotesEditorScanButton"
        button.tintColor = UIColor(Theme.textPrimary)
        button.contentHorizontalAlignment = .leading
        button.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(button)
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: Theme.spacingMedium),
            button.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            button.heightAnchor.constraint(equalToConstant: Theme.minTapArea),
        ])
        coordinator.scanButton = button
        return container
    }

    /// Shows the accessory only while input is enabled and the responder
    /// reports the system action available; reloads the input views when the
    /// verdict flips under an active keyboard.
    private func refreshScanAccessory(_ textView: UITextView) {
        let canScan = textView.canPerformAction(
            #selector(UIResponder.captureTextFromCamera(_:)),
            withSender: nil
        )
        let show = Self.shouldShowScan(isInputDisabled: isInputDisabled, canPerformScan: canScan)
        let container = (textView.delegate as? Coordinator)?.scanContainer
        let currentlyShown = textView.inputAccessoryView != nil
        if show, textView.inputAccessoryView == nil {
            textView.inputAccessoryView = container
            if textView.isFirstResponder { textView.reloadInputViews() }
        } else if !show, currentlyShown {
            textView.inputAccessoryView = nil
            if textView.isFirstResponder { textView.reloadInputViews() }
        }
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: NotesEditorTextView
        var scanContainer: UIView?
        weak var scanButton: UIButton?

        init(_ parent: NotesEditorTextView) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            let composing = textView.markedTextRange != nil
            if parent.isComposing != composing {
                parent.isComposing = composing
            }
            guard NotesEditorTextView.shouldPublishText(hasMarkedText: composing) else {
                return
            }
            let next = textView.text ?? ""
            if parent.text != next {
                parent.text = next
            }
        }

        func textViewDidBeginEditing(_ textView: UITextView) {
            // Echoes UIKit-side focus back into the binding so the page's
            // focus intent stays truthful when the system resigns or grabs
            // first responder out of band (the engine owns the claim itself).
            parent.focused.wrappedValue = true
        }

        func textViewDidEndEditing(_ textView: UITextView) {
            parent.focused.wrappedValue = false
            // Composition cannot survive resign: clear a stale composing flag
            // so the placeholder restores even if the final didChange raced it.
            parent.isComposing = false
        }
    }
}
