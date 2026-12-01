import Testing
import Foundation
@testable import TimeOfLife

/// Regression guard for the owner correction: on Welcome, Continue with
/// Email must carry the same visual weight as Sign in with Apple (same
/// button size and emphasis), ordered Apple first, email second, guest
/// unchanged. Without a view-introspection harness these tests pin the
/// source structure (PrimaryButton + identifiers + order) and the geometry
/// contract both buttons share.
@Suite("Welcome auth actions — equal weight")
struct WelcomeAuthActionsTests {

    /// Both prominent buttons share the 54 pt filled geometry: the native
    /// Apple control is framed at 54 pt and `PrimaryButton` mirrors it.
    @Test("email PrimaryButton matches the Apple button height")
    func emailButtonMatchesAppleHeight() {
        #expect(PrimaryButton.minHeight == 54)
    }

    @Test("Welcome renders email as a PrimaryButton with its identifier")
    func welcomeEmailIsPrimaryButton() throws {
        let source = try viewsSource(named: "WelcomeView.swift")
        #expect(source.contains("PrimaryButton("),
                "Welcome email action must use PrimaryButton for equal weight")
        #expect(source.contains("WelcomeContinueWithEmailButton"))
        #expect(source.contains("L10n.welcomeContinueWithEmail.text"))
        #expect(source.contains("navigation.push(.emailEntry)"),
                "email action must still push the email entry route")
    }

    @Test("Welcome keeps Apple first, email second, guest last")
    func welcomeActionOrder() throws {
        let source = try viewsSource(named: "WelcomeView.swift")
        let apple = try #require(source.range(of: "AppleSignInButton"),
                                 "Apple button missing from Welcome")
        let email = try #require(source.range(of: "WelcomeContinueWithEmailButton"),
                                 "email button missing from Welcome")
        let guest = try #require(source.range(of: "WelcomeContinueAsGuestButton"),
                                 "guest button missing from Welcome")
        #expect(apple.lowerBound < email.lowerBound,
                "Sign in with Apple must come before Continue with Email")
        #expect(email.lowerBound < guest.lowerBound,
                "Continue with Email must come before Continue without an account")
    }

    @Test("EnableSync keeps the same equal-weight email pairing")
    func enableSyncEmailIsPrimaryButton() throws {
        let source = try viewsSource(named: "EnableSyncSheet.swift")
        #expect(source.contains("PrimaryButton("),
                "EnableSync email action must match Welcome's equal weight")
        #expect(source.contains("EnableSyncContinueWithEmailButton"))
        let apple = try #require(source.range(of: "AppleSignInButton"),
                                 "Apple button missing from EnableSync")
        let email = try #require(source.range(of: "EnableSyncContinueWithEmailButton"),
                                 "email button missing from EnableSync")
        #expect(apple.lowerBound < email.lowerBound,
                "EnableSync must also order Apple before email")
    }

    // MARK: - Helpers

    /// Reads a view source file relative to this test file:
    /// `TimeOfLifeTests/*.swift` → `TimeOfLife/Features/Auth/Views/<name>`.
    private func viewsSource(
        named file: String,
        testFile: String = #filePath
    ) throws -> String {
        let testsDir = URL(fileURLWithPath: testFile).deletingLastPathComponent()
        let sourceURL = testsDir
            .deletingLastPathComponent()
            .appendingPathComponent("TimeOfLife/Features/Auth/Views/\(file)")
        return try String(contentsOf: sourceURL, encoding: .utf8)
    }
}
