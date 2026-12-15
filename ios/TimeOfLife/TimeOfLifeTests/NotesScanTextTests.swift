import Testing
import SwiftUI
import UIKit
@testable import TimeOfLife

@Suite("Notes Scan Text")
struct NotesScanTextTests {
    @Test("scan button shows only when input is enabled and system can scan")
    func visibilityGate() {
        #expect(NotesEditorTextView.shouldShowScan(isInputDisabled: false, canPerformScan: true))
        #expect(!NotesEditorTextView.shouldShowScan(isInputDisabled: true, canPerformScan: true))
        #expect(!NotesEditorTextView.shouldShowScan(isInputDisabled: false, canPerformScan: false))
        #expect(!NotesEditorTextView.shouldShowScan(isInputDisabled: true, canPerformScan: false))
    }

    @Test("provisional marked text never publishes to the draft")
    func markedTextIsProvisional() {
        #expect(!NotesEditorTextView.shouldPublishText(hasMarkedText: true))
        #expect(NotesEditorTextView.shouldPublishText(hasMarkedText: false))
    }

    @Test("external text never overwrites an active scan composition")
    func externalTextRespectsComposition() {
        #expect(!NotesEditorTextView.shouldApplyExternalText(hasMarkedText: true, current: "a", incoming: "b"))
        #expect(!NotesEditorTextView.shouldApplyExternalText(hasMarkedText: false, current: "a", incoming: "a"))
        #expect(NotesEditorTextView.shouldApplyExternalText(hasMarkedText: false, current: "a", incoming: "b"))
    }

    @Test("placeholder hides while a scan preview is composed")
    func placeholderHidesDuringComposition() {
        #expect(NotesEditorTextView.showsPlaceholder(draftIsEmpty: true, hasMarkedText: false))
        #expect(!NotesEditorTextView.showsPlaceholder(draftIsEmpty: true, hasMarkedText: true))
        #expect(!NotesEditorTextView.showsPlaceholder(draftIsEmpty: false, hasMarkedText: true))
        #expect(!NotesEditorTextView.showsPlaceholder(draftIsEmpty: false, hasMarkedText: false))
    }
}

/// Wiring probe (add-notes-scan-text): the static decision table above
/// cannot catch a disconnected coordinator, so this suite drives the REAL
/// bridge through a genuine marked-text composition. Provisional scan text
/// must stay out of the draft while the composition is active, then commit
/// through the ordinary text path when it ends (counter and placeholder
/// follow from the draft/flag through the already-tested rules).
@MainActor
@Suite("Notes scan composition wiring")
struct NotesScanCompositionTests {
    @Test("marked preview never publishes, commit does")
    func markedTextStaysProvisionalUntilCommit() async throws {
        let probe = CompositionProbe()
        let host = UIHostingController(rootView: CompositionHarness(probe: probe))
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        let textView = try #require(
            await notesTextView(in: host.view),
            "notes UITextView never materialized"
        )
        #expect(textView.becomeFirstResponder())
        await pump()
        #expect(textView.isFirstResponder)
        // Provisional scan preview: marked text is visible in the field but
        // must not publish to the draft.
        textView.setMarkedText("gardenia pure", selectedRange: NSRange(location: 13, length: 0))
        var composed = false
        let composeDeadline = Date().addingTimeInterval(3)
        while !composed, Date() < composeDeadline {
            try? await Task.sleep(nanoseconds: 50_000_000)
            composed = probe.composing
        }
        #expect(composed, "scan preview never registered as a composition")
        #expect(probe.text.isEmpty, "provisional scan text leaked into the draft")
        // Ending the composition commits through the ordinary text path.
        textView.unmarkText()
        var committed = false
        let commitDeadline = Date().addingTimeInterval(3)
        while !committed, Date() < commitDeadline {
            try? await Task.sleep(nanoseconds: 50_000_000)
            committed = probe.text == "gardenia pure" && !probe.composing
        }
        #expect(committed, "committed scan text did not reach the draft")
        _ = (window, host)
    }

    // MARK: - Helpers

    @MainActor
    final class CompositionProbe: ObservableObject {
        @Published var text = ""
        @Published var composing = false
    }

    private struct CompositionHarness: View {
        @ObservedObject var probe: CompositionProbe
        @FocusState var focused: Bool

        var body: some View {
            NotesEditorTextView(
                text: $probe.text,
                isInputDisabled: false,
                focused: $focused,
                isComposing: $probe.composing
            )
        }
    }

    /// Polls the hosted hierarchy for the notes `UITextView`: SwiftUI
    /// materializes it asynchronously after the window goes key.
    private func notesTextView(in root: UIView) async -> UITextView? {
        let deadline = Date().addingTimeInterval(5)
        while Date() < deadline {
            if let found = findTextView(in: root) { return found }
            try? await Task.sleep(nanoseconds: 50_000_000)
            root.setNeedsLayout()
            root.layoutIfNeeded()
        }
        return nil
    }

    private func findTextView(in view: UIView) -> UITextView? {
        if let textView = view as? UITextView { return textView }
        for subview in view.subviews {
            if let found = findTextView(in: subview) { return found }
        }
        return nil
    }

    /// Yields to the main runloop so SwiftUI applies pending state updates.
    private func pump(_ nanoseconds: UInt64 = 100_000_000) async {
        try? await Task.sleep(nanoseconds: nanoseconds)
    }
}
