import Testing
import Foundation
@testable import TimeOfLife

@Suite("Localization")
struct LocalizationTests {

    /// All L10n cases enumerated at runtime.
    private var l10nCases: [L10n] {
        L10n.allCases
    }

    /// Every shipped locale, derived from the app bundle so a newly added
    /// `.lproj` is covered automatically. Pinned by `shippedLocales` below
    /// so a dropped locale fails loudly instead of passing vacuously.
    private static let expectedLocales = ["en", "es-419", "pt-BR", "ru", "zh-Hans"]

    private static var allLocales: [String] {
        Bundle.main.localizations.filter { $0 != "Base" }.sorted()
    }

    @Test("shipped locales match the expected set")
    func shippedLocales() {
        #expect(Self.allLocales == Self.expectedLocales,
                "Shipped locales changed: \(Self.allLocales)")
    }

    private func bundle(for locale: String) throws -> Bundle {
        let path = try #require(Bundle.main.path(forResource: locale, ofType: "lproj"),
                                "Missing \(locale).lproj in main bundle")
        return try #require(Bundle(path: path))
    }

    // MARK: - Key resolution

    @Test("all L10n keys resolve to non-empty strings in every locale")
    func allKeysResolve() throws {
        for locale in Self.allLocales {
            let bundle = try bundle(for: locale)
            for caseValue in l10nCases {
                let value = NSLocalizedString(caseValue.rawValue, bundle: bundle, comment: "")
                #expect(value != caseValue.rawValue,
                        "Unresolved key \(caseValue.rawValue) in \(locale)")
                #expect(!value.isEmpty,
                        "Empty value for key \(caseValue.rawValue) in \(locale)")
            }
        }
    }

    @Test("every catalog icon has a localized accessibility name")
    func catalogIconNamesResolve() throws {
        for locale in Self.allLocales {
            let bundle = try bundle(for: locale)
            for icon in CatalogIcon.allCases {
                let value = L10n.catalogIconName(icon, in: bundle)
                #expect(value != icon.rawValue, "Missing icon name for \(icon.rawValue) in \(locale)")
                #expect(!value.isEmpty)
            }
        }
    }

    /// The Live Activity copy is read from the extension's own bundle, so the
    /// appex must ship the same locales as the app.
    @Test("LifioLiveActivities appex ships every locale")
    func appexShipsAllLocales() throws {
        let appexPath = URL(fileURLWithPath: try #require(Bundle.main.builtInPlugInsPath), isDirectory: true).appendingPathComponent("LifioLiveActivities.appex", isDirectory: true).path
        let appex = try #require(Bundle(path: appexPath), "Missing appex at \(appexPath)")
        let shipped = Set(appex.localizations.filter { $0 != "Base" })
        #expect(shipped == Set(Self.expectedLocales), "Appex locales changed: \(shipped.sorted())")
    }

    /// Format specifiers must match `en` in every locale: a dropped or
    /// duplicated `%@`/`%d` only shows up as garbage text at runtime.
    @Test("format specifiers match en in every locale")
    func formatSpecifiersMatchEN() throws {
        let keys = l10nCases.map(\.rawValue)
            + CatalogIcon.allCases.map { "catalogIcon.\($0.rawValue)" }
        let enBundle = try bundle(for: "en")
        for locale in Self.allLocales where locale != "en" {
            let bundle = try bundle(for: locale)
            for key in keys {
                let enValue = NSLocalizedString(key, bundle: enBundle, comment: "")
                let value = NSLocalizedString(key, bundle: bundle, comment: "")
                #expect(
                    try Self.formatSpecifiers(in: value) == Self.formatSpecifiers(in: enValue),
                    "Specifier drift for key \(key) in \(locale)"
                )
            }
        }
    }

    private static func formatSpecifiers(in text: String) throws -> [String] {
        // Normalized markers (`%ds` → `%d`; in-order `%N$` stripped) so a
        // legitimate positional translation compares equal while reordered
        // or mixed markers stay raw and fail against en's plain sequence.
        let pattern = "%ds|%(?:\\d+\\$)?[@dfsu]"
        let regex = try NSRegularExpression(pattern: pattern)
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return try regex.matches(in: text, range: range).enumerated().map { position, match -> String in
            guard let range = Range(match.range, in: text) else {
                throw CocoaError(.coderInvalidValue)
            }
            var specifier = String(text[range])
            if specifier == "%ds" {
                return "%d"
            }
            if let dollar = specifier.firstIndex(of: "$"),
               let slot = Int(specifier[specifier.index(specifier.startIndex, offsetBy: 1)..<dollar]),
               slot == position + 1 {
                specifier = "%" + specifier[specifier.index(after: dollar)...]
            }
            return specifier
        }
    }

    // MARK: - Notes placeholders

    /// Collapsed presenters keep "Optional notes" while the expanded editor
    /// page uses its own "Dear diary..." prompt (change-expanded-notes-placeholder).
    @Test("collapsed and expanded notes placeholders are exact and distinct")
    func notesPlaceholders() throws {
        let en = try bundle(for: "en")
        let ru = try bundle(for: "ru")

        #expect(NSLocalizedString("entry.notesPlaceholder", bundle: en, comment: "") == "Optional notes")
        #expect(NSLocalizedString("entry.notesPlaceholder", bundle: ru, comment: "") == "Необязательные заметки")
        #expect(NSLocalizedString("notes.editorPlaceholder", bundle: en, comment: "") == "Dear diary...")
        #expect(NSLocalizedString("notes.editorPlaceholder", bundle: ru, comment: "") == "Дорогой дневник...")
    }

    // MARK: - Error codes

    @Test("known error codes resolve via ErrorLocalization without falling back to unknown")
    func errorCodesResolve() throws {
        let codes = [
            "invalid_body", "internal_error", "rate_limited",
            "invalid_otp", "otp_expired", "otp_attempts_exceeded",
            "invalid_refresh", "token_reuse", "refresh_expired",
            "refresh_attempt_completed", "refresh_attempt_conflict",
        ]
        let unknownText = NSLocalizedString("error.unknown", comment: "")

        for code in codes {
            let msg = L10n.text(in: .default, code: code)
            #expect(!msg.isEmpty)
            #expect(msg != unknownText,
                    "Code \(code) fell back to error.unknown")
        }
    }

    @Test("offline error maps to offline error text")
    func offlineMapping() {
        let msg = ErrorLocalization.message(for: .offline)
        #expect(!msg.isEmpty)
    }

    /// Issue #279: `ErrorLocalization` passed full keys (`error.<code>`) to
    /// `L10n.text`, which prepends `error.` itself — every specific message
    /// missed and collapsed to `error.unknown` (a 401 `invalid_otp` showed
    /// the generic banner). Bare codes must resolve to their own text.
    @Test("ErrorLocalization maps envelope codes to their specific messages")
    func envelopeCodesMapToSpecificMessages() {
        let invalidOtp = ErrorLocalization.message(
            for: .authenticationRejected(code: "invalid_otp", message: "Incorrect code. Try again.")
        )
        #expect(invalidOtp == L10n.text(in: .default, code: "invalid_otp"))
        #expect(invalidOtp != L10n.text(in: .default, code: "unknown"))

        let expired = ErrorLocalization.message(
            for: .server(code: "otp_expired", message: "This code has expired.")
        )
        #expect(expired == L10n.text(in: .default, code: "otp_expired"))
        #expect(expired != L10n.text(in: .default, code: "unknown"))

        #expect(ErrorLocalization.message(for: .offline) == L10n.text(in: .default, code: "offline"))
        #expect(ErrorLocalization.message(for: .unauthorized) == L10n.text(in: .default, code: "unauthorized"))
        #expect(ErrorLocalization.message(for: .transport(underlying: "x")) == L10n.text(in: .default, code: "unknown"))
    }

    @Test("refresh recovery codes resolve in every locale bundle")
    func refreshRecoveryCodesResolve() throws {
        try resolveKeys([
            "error.refresh_attempt_completed",
            "error.refresh_attempt_conflict",
        ])
    }

    // MARK: - Validation fragment keys

    @Test("validation fragment keys resolve in every locale bundle")
    func validationFragmentKeysResolve() throws {
        try resolveKeys([
            "common.and",
            "validation.emailEmpty",
            "validation.email.prefix",
            "validation.email.rule.invalid",
            "validation.email.rule.tooLong",
            "validation.otpEmpty",
            "validation.otp.prefix",
            "validation.otp.rule.invalid",
        ])
    }

    private func resolveKeys(_ keys: [String]) throws {
        for code in Self.allLocales {
            let bundle = try bundle(for: code)
            for key in keys {
                let value = NSLocalizedString(key, bundle: bundle, comment: "")
                #expect(value != key, "Unresolved key \(key) in \(code)")
                #expect(!value.isEmpty, "Empty value for key \(key) in \(code)")
            }
        }
    }

    // MARK: - History search copy (add-history-search 8.4)

    /// The syntax-hint example prefix is localized in every locale while
    /// the qualifier keywords and field identifiers stay English.
    @Test("history search hint is localized with English syntax")
    func historySearchHint() throws {
        let expectedPrefixes = [
            "en": "Example:",
            "ru": "Пример:",
            "zh-Hans": "示例：",
            "es-419": "Ejemplo:",
            "pt-BR": "Exemplo:",
        ]
        for locale in Self.allLocales {
            let bundle = try bundle(for: locale)
            let hint = NSLocalizedString("history.search.hint", bundle: bundle, comment: "")
            #expect(
                hint.hasPrefix(expectedPrefixes[locale] ?? "MISSING-LOCALE"),
                "hint prefix in \(locale): \(hint)"
            )
            #expect(hint.contains("in:name,notes"), "scope keywords stay English in \(locale)")
            #expect(
                hint.contains("started:2026-10-01..2026-10-31"),
                "started range stays English in \(locale)"
            )
        }
    }

    /// Search diagnostics keep the English qualifier keywords and field
    /// identifiers in every locale; only the surrounding copy translates.
    @Test("history search diagnostics keep English qualifier keywords")
    func historySearchDiagnosticKeywords() throws {
        for locale in Self.allLocales {
            let bundle = try bundle(for: locale)
            let unknown = NSLocalizedString("history.search.error.unknown", bundle: bundle, comment: "")
            #expect(
                unknown.contains("in:") && unknown.contains("started:")
                    && unknown.contains("ended:") && unknown.contains("has:"),
                "qualifier keywords in \(locale): \(unknown)"
            )
            let scope = NSLocalizedString("history.search.error.scope", bundle: bundle, comment: "")
            #expect(
                scope.contains("name") && scope.contains("categories") && scope.contains("notes"),
                "field identifiers in \(locale): \(scope)"
            )
            let operators = NSLocalizedString("history.search.error.operator", bundle: bundle, comment: "")
            #expect(
                operators.contains("AND") && operators.contains("OR") && operators.contains("-has:"),
                "boolean keywords in \(locale): \(operators)"
            )
            let has = NSLocalizedString("history.search.error.has", bundle: bundle, comment: "")
            #expect(
                has.contains("has:notes") && has.contains("has:category") && has.contains("-has:"),
                "has keywords in \(locale): \(has)"
            )
            let time = NSLocalizedString("history.search.error.time", bundle: bundle, comment: "")
            #expect(
                time.contains("HH:MM") && time.contains("HH:MM:SS"),
                "clock keywords in \(locale): \(time)"
            )
        }
    }

    // MARK: - L10n enum allCases matches strings files

    /// Sorted-keys snapshot of the `L10n` contract (values live in
    /// `LocalizationSnapshot.expectedKeys`): adding, removing, or
    /// renaming a key fails here with an exact diff (the former
    /// `allCasesCount == 148` only caught count drift and went stale on
    /// every copy change). Update the snapshot deliberately when copy
    /// changes land; the en+ru resolution tests above pin the values.
    @Test("L10n sorted-keys snapshot matches the recorded contract")
    func sortedKeysSnapshot() {
        #expect(l10nCases.map(\.rawValue).sorted() == LocalizationSnapshot.expectedKeys)
    }

}
