import Testing
import SwiftUI
import UIKit
@testable import TimeOfLife

/// Autofocus regression probe (add-notes-scan-text): the shared notes editor
/// must open the keyboard on its own after the push transition settles. The
/// `UITextView` bridge has to convert the page's delayed focus intent into a
/// real first responder — a synchronous `becomeFirstResponder()` issued
/// inside `updateUIView` is swallowed by the SwiftUI update pass, so the page
/// opens with no keyboard while manual taps still work. This suite hosts the
/// REAL `NotesEditorPage` in a key window and asserts first-responder capture.
@MainActor
@Suite("Notes editor autofocus")
struct NotesEditorFocusTests {
    @Test("editor captures focus after the push settle")
    func autofocusAfterSettle() async throws {
        let ctx = try await makeHostedEditor()
        let deadline = Date().addingTimeInterval(5)
        while !ctx.textView.isFirstResponder, Date() < deadline {
            try? await Task.sleep(nanoseconds: 50_000_000)
        }
        #expect(
            ctx.textView.isFirstResponder,
            "notes editor did not autofocus: keyboard never opened on appear"
        )
    }

    @Test("scroll dismisses the keyboard interactively")
    func scrollDismissModeIsInteractive() async throws {
        let ctx = try await makeHostedEditor()
        #expect(
            ctx.textView.keyboardDismissMode == .interactive,
            "scroll-away dismissal lost: the bridge must carry the page's interactive dismiss mode"
        )
    }

    @Test("scan accessory follows the availability gate")
    func scanAccessoryFollowsGate() async throws {
        let probe = AccessoryProbe()
        let host = UIHostingController(rootView: AccessoryHarness(probe: probe))
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        let textView = try #require(
            await notesTextView(in: host.view),
            "notes UITextView never materialized"
        )
        await pump()
        let canPerform = textView.canPerformAction(
            #selector(UIResponder.captureTextFromCamera(_:)),
            withSender: nil
        )
        #expect(
            (textView.inputAccessoryView != nil)
                == NotesEditorTextView.shouldShowScan(isInputDisabled: false, canPerformScan: canPerform),
            "accessory wiring ignores the availability gate"
        )
        probe.disabled = true
        await pump()
        let canPerformDisabled = textView.canPerformAction(
            #selector(UIResponder.captureTextFromCamera(_:)),
            withSender: nil
        )
        #expect(
            (textView.inputAccessoryView != nil)
                == NotesEditorTextView.shouldShowScan(isInputDisabled: true, canPerformScan: canPerformDisabled),
            "accessory wiring ignores the disabled gate"
        )
        _ = (window, host)
    }

    // MARK: - Helpers

    private func makeHostedEditor() async throws -> HostedEditor {
        let host = UIHostingController(rootView: NotesEditorPage(
            initialText: "",
            entryName: "Кофе"
        ) { _ in })
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        let textView = try #require(
            await notesTextView(in: host.view),
            "notes UITextView never materialized"
        )
        return HostedEditor(textView: textView, window: window, host: host)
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

    private struct HostedEditor {
        let textView: UITextView
        let window: UIWindow
        let host: UIHostingController<NotesEditorPage>
    }

    @MainActor
    final class AccessoryProbe: ObservableObject {
        @Published var disabled = false
    }

    private struct AccessoryHarness: View {
        @ObservedObject var probe: AccessoryProbe
        @State private var text = ""
        @State private var composing = false
        @FocusState private var focused: Bool

        var body: some View {
            NotesEditorTextView(
                text: $text,
                isInputDisabled: probe.disabled,
                focused: $focused,
                isComposing: $composing
            )
        }
    }

    /// Yields to the main runloop so SwiftUI applies pending state updates.
    private func pump(_ nanoseconds: UInt64 = 100_000_000) async {
        try? await Task.sleep(nanoseconds: nanoseconds)
    }
}
