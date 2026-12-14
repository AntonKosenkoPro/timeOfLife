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
}
