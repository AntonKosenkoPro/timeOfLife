import Testing
import Foundation
@testable import TimeOfLife

/// Regression guard for the owner correction: on Welcome, Continue with
/// Email must carry the same visual weight as Sign in with Apple (same
/// button size and emphasis), ordered Apple first, email second, guest
/// unchanged. Without a view-introspection harness these tests pin the
/// construction sites that install the rendered controls (the
/// `AppleSignInButton {` call site, the `accessibilityId:` argument the
/// component forwards to the tree, the guest's installed identifier) with
/// exactly-once occurrence checks plus source order, and the geometry
/// parity both buttons resolve to.
@Suite("Welcome auth actions — equal weight")
struct WelcomeAuthActionsTests {

    /// Both prominent buttons share the 54 pt filled geometry: the native
    /// Apple control is framed at 54 pt and `PrimaryButton` mirrors it.
    /// Fails if either side changes height independently.
    @Test("email PrimaryButton matches the Apple button height")
    func emailButtonMatchesAppleHeight() throws {
        let appleSource = try viewsSource(named: "AppleSignInButton.swift", in: "AppleSignIn")
        #expect(appleSource.contains(".frame(height: 54)"),
                "Apple button must keep its 54 pt frame")
        #expect(PrimaryButton.minHeight == 54,
                "email PrimaryButton must mirror the Apple button's 54 pt height")
    }

    @Test("Welcome renders email as a PrimaryButton with its identifier")
    func welcomeEmailIsPrimaryButton() throws {
        let source = try viewsSource(named: "WelcomeView.swift", in: "Auth/Views")
        #expect(source.contains("PrimaryButton("),
                "Welcome email action must use PrimaryButton for equal weight")
        #expect(occurrenceCount(of: "accessibilityId: \"WelcomeContinueWithEmailButton\"", in: source) == 1,
                "email button identifier must be installed exactly once")
        #expect(source.contains("navigation.push(.emailEntry)"),
                "email action must still push the email entry route")
        // The constructor arg must reach the tree: PrimaryButton forwards
        // it to the accessibility identifier (checked at the component).
        let primarySource = try componentSource(named: "PrimaryButton.swift")
        #expect(primarySource.contains(".accessibilityIdentifier(accessibilityId)"),
                "PrimaryButton must forward accessibilityId to the rendered tree")
    }

    @Test("Welcome keeps Apple first, email second, guest last")
    func welcomeActionOrder() throws {
        let source = try viewsSource(named: "WelcomeView.swift", in: "Auth/Views")
        let apple = try #require(renderedPosition(of: "AppleSignInButton {", in: source),
                                 "Apple button construction missing from Welcome")
        let email = try #require(renderedPosition(of: "accessibilityId: \"WelcomeContinueWithEmailButton\"", in: source),
                                  "email button identifier missing from Welcome")
        let guest = try #require(renderedPosition(of: "\"WelcomeContinueAsGuestButton\"", in: source),
                                  "guest button identifier missing from Welcome")
        #expect(apple < email,
                "Sign in with Apple must come before Continue with Email")
        #expect(email < guest,
                "Continue with Email must come before Continue without an account")
    }

    @Test("EnableSync keeps the same equal-weight email pairing")
    func enableSyncEmailIsPrimaryButton() throws {
        let source = try viewsSource(named: "EnableSyncSheet.swift", in: "Auth/Views")
        #expect(source.contains("PrimaryButton("),
                "EnableSync email action must match Welcome's equal weight")
        #expect(occurrenceCount(of: "accessibilityId: \"EnableSyncContinueWithEmailButton\"", in: source) == 1,
                "EnableSync email identifier must be installed exactly once")
        let apple = try #require(renderedPosition(of: "AppleSignInButton {", in: source),
                                  "Apple button construction missing from EnableSync")
        let email = try #require(renderedPosition(of: "accessibilityId: \"EnableSyncContinueWithEmailButton\"", in: source),
                                  "email button identifier missing from EnableSync")
        #expect(apple < email,
                "EnableSync must also order Apple before email")
    }

    // MARK: - Helpers

    /// Reads a view source file relative to this test file.
    /// `#filePath` is a compile-time source path (valid wherever the tests
    /// build), with an ancestor-directory search as fallback for relocated
    /// checkouts.
    private func viewsSource(
        named file: String,
        in subdir: String,
        testFile: String = #filePath
    ) throws -> String {
        var dir = URL(fileURLWithPath: testFile).deletingLastPathComponent()
        for _ in 0..<8 {
            let candidate = dir
                .deletingLastPathComponent()
                .appendingPathComponent("TimeOfLife/Features/\(subdir)/\(file)")
            if FileManager.default.fileExists(atPath: candidate.path) {
                return try String(contentsOf: candidate, encoding: .utf8)
            }
            dir = dir.deletingLastPathComponent()
        }
        throw CocoaError(.fileNoSuchFile)
    }

    /// Reads a shared component source (`TimeOfLife/Core/Design/...`).
    private func componentSource(
        named file: String,
        testFile: String = #filePath
    ) throws -> String {
        var dir = URL(fileURLWithPath: testFile).deletingLastPathComponent()
        for _ in 0..<8 {
            let candidate = dir
                .deletingLastPathComponent()
                .appendingPathComponent("TimeOfLife/Core/Design/Components/\(file)")
            if FileManager.default.fileExists(atPath: candidate.path) {
                return try String(contentsOf: candidate, encoding: .utf8)
            }
            dir = dir.deletingLastPathComponent()
        }
        throw CocoaError(.fileNoSuchFile)
    }

    /// The construction site of a rendered control (call site with its
    /// body brace). Line-comment aware: a token mentioned only in a `//`
    /// comment is not a construction site. String literals are NOT skipped
    /// — identifier tokens occur inside them at the real call site, and the
    /// scan tracks them so `https://…` in a string never reads as a comment.
    /// Block comments are not stripped (none exist in the pinned views).
    private func renderedPosition(of token: String, in source: String) -> String.Index? {
        var searchFrom = source.startIndex
        while let found = source.range(of: token, range: searchFrom..<source.endIndex) {
            if !isLineCommented(found.lowerBound, in: source) { return found.lowerBound }
            searchFrom = found.upperBound
        }
        return nil
    }

    /// Whether `index` lies inside a `//` comment: scans the enclosing line
    /// tracking string literals (with `\` escapes), so a `//` inside a
    /// string never hides a real call site later on the same line.
    private func isLineCommented(_ index: String.Index, in source: String) -> Bool {
        let lineStart = source[..<index].lastIndex(of: "\n")
            .map { source.index(after: $0) } ?? source.startIndex
        var cursor = lineStart
        var inString = false
        while cursor < index {
            let char = source[cursor]
            if inString {
                if char == "\\" {
                    cursor = source.index(after: cursor)
                    if cursor < index { cursor = source.index(after: cursor) }
                    continue
                }
                if char == "\"" { inString = false }
            } else if char == "\"" {
                inString = true
            } else if char == "/",
                      source.index(after: cursor) < source.endIndex,
                      source[source.index(after: cursor)] == "/" {
                return true
            }
            cursor = source.index(after: cursor)
        }
        return false
    }

    private func occurrenceCount(of token: String, in source: String) -> Int {
        var count = 0
        var searchFrom = source.startIndex
        while let found = source.range(of: token, range: searchFrom..<source.endIndex) {
            if !isLineCommented(found.lowerBound, in: source) { count += 1 }
            searchFrom = found.upperBound
        }
        return count
    }
}
