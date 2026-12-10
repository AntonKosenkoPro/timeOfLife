import Testing
import Foundation
// swiftlint:disable file_length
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
    private static let expectedLocales = ["de", "el", "en", "es-419", "fr", "it", "ja", "ko", "nl", "pt-BR", "ru", "zh-Hans"]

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

    /// Format specifiers must match `en` in every locale as an unordered
    /// multiset of indexed placeholders: German word order legitimately
    /// reorders placeholders (`%1$d von %2$d`), so comparison is
    /// order-independent only for genuine positional moves. The check
    /// parses each key's format specifiers into `(index, specifier)` pairs
    /// (unnumbered specifiers numbered sequentially in call order, matching
    /// how `String.localizedStringWithFormat` fills arguments) and compares
    /// the sorted pairs per key — reordering allowed, added/dropped/
    /// duplicated-index/changed-type rejected. A dropped or duplicated
    /// `%@`/`%d` still shows up as garbage text at runtime.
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

    /// The order-independent comparison itself: positional moves compare
    /// equal, identity/type changes do not. Pins design decision 3 with a
    /// synthetic reorder (no shipped key is required to reorder).
    @Test("format specifier comparison ignores placeholder order")
    func formatSpecifierComparisonIsOrderIndependent() throws {
        let reordered = try Self.formatSpecifiers(in: "%2$d von %1$d erledigt")
        let ordered = try Self.formatSpecifiers(in: "Done %1$d of %2$d")
        #expect(reordered == ordered)
        let strings = try Self.formatSpecifiers(in: "%@ hat %@")
        let mixed = try Self.formatSpecifiers(in: "%@ hat %d")
        #expect(strings != mixed)
        let single = try Self.formatSpecifiers(in: "%@")
        let double = try Self.formatSpecifiers(in: "%@ %@")
        #expect(single != double)
        // Duplicate argument indices render the same value twice, so they
        // must not compare equal to distinct indices.
        let duplicated = try Self.formatSpecifiers(in: "%1$d von %1$d")
        let distinct = try Self.formatSpecifiers(in: "%1$d von %2$d")
        #expect(duplicated != distinct)
        // Unnumbered specifiers fill in call order, so a type swap across
        // positions renders wrong and must not compare equal.
        let unnumbered = try Self.formatSpecifiers(in: "%d für %@")
        let swapped = try Self.formatSpecifiers(in: "%@ für %d")
        #expect(unnumbered != swapped)
    }

    private static func formatSpecifiers(in text: String) throws -> [String] {
        // Indexed `(index, specifier)` pairs, encoded as "index:specifier"
        // then sorted: explicit `%N$` indices are kept, unnumbered
        // specifiers consume arguments in call order so they are numbered
        // sequentially. German reorders placeholders, so only genuine
        // positional moves compare equal — duplicate indices
        // (`%1$d von %1$d`) and unnumbered type swaps (`%d für %@` vs
        // `%@ für %d`) compare unequal, matching how
        // `String.localizedStringWithFormat` fills arguments in call order.
        // (`%ds` is a legacy `%d` spelling and counts as unnumbered `%d`.)
        let pattern = "%ds|%(?:(\\d+)\\$)?[@dfsu]"
        let regex = try NSRegularExpression(pattern: pattern)
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        var nextUnnumbered = 1
        var pairs: [String] = []
        for match in regex.matches(in: text, range: range) {
            guard let range = Range(match.range, in: text) else {
                throw CocoaError(.coderInvalidValue)
            }
            let specifier = String(text[range])
            if specifier == "%ds" {
                pairs.append("\(nextUnnumbered):%d")
                nextUnnumbered += 1
                continue
            }
            let index: Int
            let indexRange = match.range(at: 1)
            if indexRange.location != NSNotFound,
               let swiftRange = Range(indexRange, in: text),
               let explicit = Int(text[swiftRange]) {
                index = explicit
            } else {
                index = nextUnnumbered
                nextUnnumbered += 1
            }
            pairs.append("\(index):%\(specifier.suffix(1))")
        }
        return pairs.sorted()
    }

    // MARK: - Notes placeholders

    /// Collapsed presenters keep "Optional notes" while the expanded editor
    /// page uses its own "Dear diary..." prompt (change-expanded-notes-placeholder).
    @Test("collapsed and expanded notes placeholders are exact and distinct")
    func notesPlaceholders() throws {
        let en = try bundle(for: "en")
        let ru = try bundle(for: "ru")
        let de = try bundle(for: "de")
        let el = try bundle(for: "el")
        let fr = try bundle(for: "fr")
        let ko = try bundle(for: "ko")
        let nl = try bundle(for: "nl")

        #expect(NSLocalizedString("entry.notesPlaceholder", bundle: en, comment: "") == "Optional notes")
        #expect(NSLocalizedString("entry.notesPlaceholder", bundle: ru, comment: "") == "Необязательные заметки")
        #expect(NSLocalizedString("entry.notesPlaceholder", bundle: de, comment: "") == "Optionale Notizen")
        #expect(NSLocalizedString("entry.notesPlaceholder", bundle: el, comment: "") == "Προαιρετικές σημειώσεις")
        #expect(NSLocalizedString("entry.notesPlaceholder", bundle: fr, comment: "") == "Notes facultatives")
        #expect(NSLocalizedString("entry.notesPlaceholder", bundle: ko, comment: "") == "메모 입력(선택 사항)")
        #expect(NSLocalizedString("entry.notesPlaceholder", bundle: nl, comment: "") == "Optionele notities")
        #expect(NSLocalizedString("notes.editorPlaceholder", bundle: en, comment: "") == "Dear diary...")
        #expect(NSLocalizedString("notes.editorPlaceholder", bundle: ru, comment: "") == "Дорогой дневник...")
        #expect(NSLocalizedString("notes.editorPlaceholder", bundle: de, comment: "") == "Liebes Tagebuch…")
        #expect(NSLocalizedString("notes.editorPlaceholder", bundle: el, comment: "") == "Αγαπητό ημερολόγιο...")
        #expect(NSLocalizedString("notes.editorPlaceholder", bundle: fr, comment: "") == "Cher journal…")
        #expect(NSLocalizedString("notes.editorPlaceholder", bundle: ko, comment: "") == "오늘의 기록을 적어 보세요…")
        #expect(NSLocalizedString("notes.editorPlaceholder", bundle: nl, comment: "") == "Lief dagboek...")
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
            "ja": "例：",
            "ru": "Пример:",
            "zh-Hans": "示例：",
            "es-419": "Ejemplo:",
            "it": "Esempio:",
            "pt-BR": "Exemplo:",
            "de": "Beispiel:",
            "el": "Παράδειγμα:",
            "fr": "Exemple :",
            "ko": "예:",
            "nl": "Voorbeeld:",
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

    // MARK: - German locale (add-german-localization pilot)

    /// German plural rule (CLDR `de`: `one` for exactly 1, `other`
    /// otherwise — no zero/few/many) through the same stringsdict path
    /// production uses for the search summary, plus a deterministic
    /// stringsdict assertion pinning the `one`/`other` plural keys
    /// (`String.localizedStringWithFormat` uses the ambient process locale,
    /// not the German bundle, so raw specimens cannot pin the German rule —
    /// and `de` shares the rule with `en` anyway).
    @Test("German search summary uses one/other plurals")
    func germanSearchSummaryPlurals() throws {
        let de = try bundle(for: "de")
        let locale = Locale(identifier: "de_DE")
        let one = try #require(
            HistorySearchSummary.text(count: 1, totalSeconds: 60, locale: locale, bundle: de)
        )
        #expect(one.contains("1 passender Eintrag"))
        let many = try #require(
            HistorySearchSummary.text(count: 5, totalSeconds: 60, locale: locale, bundle: de)
        )
        #expect(many.contains("5 passende Einträge"))
        #expect(
            HistorySearchSummary.text(count: 0, totalSeconds: 0, locale: locale, bundle: de) == nil
        )
        let stringsdictURL = try #require(
            de.url(forResource: "Localizable", withExtension: "stringsdict"),
            "Missing de Localizable.stringsdict"
        )
        let stringsdict = try #require(
            PropertyListSerialization.propertyList(
                from: try Data(contentsOf: stringsdictURL), format: nil
            ) as? [String: Any],
            "de Localizable.stringsdict is not a dictionary plist"
        )
        let entry = try #require(
            stringsdict[L10n.historySearchSummary.rawValue] as? [String: Any],
            "Missing history.search.summary in de stringsdict"
        )
        let entries = try #require(
            entry["entries"] as? [String: Any],
            "Missing entries variable in de history.search.summary"
        )
        let pluralKeys = Set(entries.keys).subtracting(
            ["NSStringFormatSpecTypeKey", "NSStringFormatValueTypeKey"]
        )
        #expect(pluralKeys == ["one", "other"], "German plural keys changed: \(pluralKeys.sorted())")
        #expect(entries["one"] as? String == "%d passender Eintrag")
        #expect(entries["other"] as? String == "%d passende Einträge")
    }

    /// Germany-region assumptions the `de` product profile pins: 24-hour
    /// clock and day-first dates under `de_DE`.
    @Test("Germany region uses 24-hour times and day-first dates")
    func germanyRegionDateTime() {
        let timeZone = TimeZone(secondsFromGMT: 0)!
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 7
        components.hour = 14
        components.minute = 30
        let date = calendar.date(from: components)!

        let time = DateFormatter()
        time.locale = Locale(identifier: "de_DE")
        time.timeZone = timeZone
        time.timeStyle = .short
        #expect(time.string(from: date) == "14:30")

        let day = DateFormatter()
        day.locale = Locale(identifier: "de_DE")
        day.timeZone = timeZone
        day.dateStyle = .medium
        #expect(day.string(from: date) == "07.12.2026")
    }

    /// Duration unit words come from Foundation under the caller's locale.
    /// The pilot pins the real contract, including the German-specific
    /// minute abbreviation (`1min` vs source `1m` — this very difference
    /// proves locale-sensitive rendering is active for `de`). Exact pins
    /// match existing practice (`1 ч 40 мин`, `1h 20m`); a future OS
    /// change fails loudly and forces a conscious update.
    @Test("German duration units use German abbreviations")
    func germanDurationUnits() {
        let locale = Locale(identifier: "de_DE")
        #expect(DurationFormatting.unit(1, .hour, locale) == "1h")
        #expect(DurationFormatting.unit(1, .minute, locale) == "1min")
        #expect(DurationFormatting.unit(1, .second, locale) == "1s")
        #expect(DurationFormatting.unit(1, .day, locale) == "1d")
    }

    /// Natural-language intervals in the Germany region (History D5 grammar
    /// through Foundation unit words): the `min` minute abbreviation (vs
    /// EN `m`) proves locale-sensitive rendering for every tier.
    @Test("German natural durations use German intervals")
    func germanNaturalDurations() {
        let locale = Locale(identifier: "de_DE")
        #expect(DurationFormatting.natural(0, locale: locale) == "0s")
        #expect(DurationFormatting.natural(33, locale: locale) == "33s")
        #expect(DurationFormatting.natural(60, locale: locale) == "1min")
        #expect(DurationFormatting.natural(80, locale: locale) == "1min 20s")
        #expect(DurationFormatting.natural(3_320, locale: locale) == "55min 20s")
        #expect(DurationFormatting.natural(3_600, locale: locale) == "1h")
        #expect(DurationFormatting.natural(4_320, locale: locale) == "1h 12min")
        #expect(DurationFormatting.natural(43_200, locale: locale) == "12h")
        #expect(DurationFormatting.natural(86_400, locale: locale) == "1d")
        #expect(DurationFormatting.natural(129_600, locale: locale) == "1d 12h")
        #expect(DurationFormatting.natural(259_200, locale: locale) == "3d")
    }

    /// 12-hour (US) vs 24-hour (Germany) clock contrast on the same instant.
    @Test("US region uses 12-hour times while Germany uses 24-hour")
    func twelveVsTwentyFourHourClock() {
        let timeZone = TimeZone(secondsFromGMT: 0)!
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 7
        components.hour = 14
        components.minute = 30
        let date = calendar.date(from: components)!

        let us = DateFormatter()
        us.locale = Locale(identifier: "en_US")
        us.timeZone = timeZone
        us.timeStyle = .short
        let usText = us.string(from: date)
        #expect(usText.contains("2:30"))
        #expect(usText.localizedCaseInsensitiveContains("PM"))

        let de = DateFormatter()
        de.locale = Locale(identifier: "de_DE")
        de.timeZone = timeZone
        de.timeStyle = .short
        #expect(de.string(from: date) == "14:30")
    }

    /// Sync-age quantities (Profile "Last synced" row) count in German.
    @Test("German sync quantities use German plurals")
    func germanSyncQuantities() {
        let locale = Locale(identifier: "de_DE")
        #expect(DurationFormatting.syncQuantity(for: .minutes(5), locale: locale) == "5 Minuten")
        #expect(DurationFormatting.syncQuantity(for: .minutes(59), locale: locale) == "59 Minuten")
        #expect(DurationFormatting.syncQuantity(for: .hours(2), locale: locale) == "2 Stunden")
        #expect(DurationFormatting.syncQuantity(for: .days(3), locale: locale) == "3 Tage")
    }

    /// `de-AT` / `de-CH` devices ship no dedicated `.lproj`, so they fall
    /// back to the `de` bundle (same language, Germany-region profile).
    @Test("Austrian and Swiss regions fall back to the German bundle")
    func austrianAndSwissRegionsFallBackToGerman() throws {
        #expect(Bundle.main.path(forResource: "de-AT", ofType: "lproj") == nil)
        #expect(Bundle.main.path(forResource: "de-CH", ofType: "lproj") == nil)
        #expect(Locale(identifier: "de_AT").language.languageCode == "de")
        #expect(Locale(identifier: "de_CH").language.languageCode == "de")
        for preference in ["de-AT", "de-CH"] {
            #expect(
                Bundle.preferredLocalizations(
                    from: Self.allLocales, forPreferences: [preference]
                ).first == "de",
                "Preference \(preference) did not resolve to de"
            )
        }
        let de = try bundle(for: "de")
        for key in ["tab.track", "history.day.today", "insights.footnote"] {
            let value = NSLocalizedString(key, bundle: de, comment: "")
            #expect(value != key, "Fallback bundle misses \(key)")
            #expect(!value.isEmpty)
        }
    }

    /// Japanese starter seeding: a new dataset created under a Japanese device
    /// language materializes the Japanese names once; a later seed call with
    /// another language's names (the language-switch path) renames nothing.
    @Test("japanese starters seed once and never rename on language switch")
    func japaneseSeedingMaterializesOnce() async throws {
        let ja = try bundle(for: "ja")
        let keys = [
            "category.seed.work", "category.seed.hobby", "category.seed.sport",
            "category.seed.education", "category.seed.relax", "category.seed.sleep",
            "category.seed.entertainment", "category.seed.food",
        ]
        let jaNames = keys.map { NSLocalizedString($0, bundle: ja, comment: "") }
        #expect(Set(jaNames) == [
            "仕事", "趣味", "スポーツ", "学習",
            "リラックス", "睡眠", "エンターテイメント", "食事",
        ])
        let url = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "ja-seed-u1"))
        let store = try LocalStore(url: url, userID: "ja-seed-u1")
        let first = try await store.seedStarterCategoriesIfNeeded(names: jaNames)
        guard case .seeded(let seeded) = first else {
            Issue.record("expected a fresh seed, got \(first)")
            return
        }
        #expect(seeded.map(\.name) == jaNames)
        let en = try bundle(for: "en")
        let enNames = keys.map { NSLocalizedString($0, bundle: en, comment: "") }
        let second = try await store.seedStarterCategoriesIfNeeded(names: enNames)
        #expect(second == .alreadySeeded)
        #expect(Set(try await store.categories().map(\.name)) == Set(jaNames))
    }

    // MARK: - Greek locale (add-greek-localization)

    /// Greek plural rule (CLDR `el`: `one` for exactly 1, `other`
    /// otherwise — no zero/few/many) through the same stringsdict path
    /// production uses for the search summary, plus a deterministic
    /// stringsdict assertion pinning the `one`/`other` plural keys
    /// (`String.localizedStringWithFormat` uses the ambient process locale,
    /// not the Greek bundle, so raw specimens cannot pin the Greek rule —
    /// and `el` shares the one/other boundary with `en` for 1 vs 5 anyway).
    @Test("Greek search summary uses one/other plurals")
    func greekSearchSummaryPlurals() throws {
        let el = try bundle(for: "el")
        let locale = Locale(identifier: "el_GR")
        let one = try #require(
            HistorySearchSummary.text(count: 1, totalSeconds: 60, locale: locale, bundle: el)
        )
        #expect(one.contains("1 αντίστοιχη εγγραφή"))
        let many = try #require(
            HistorySearchSummary.text(count: 5, totalSeconds: 60, locale: locale, bundle: el)
        )
        #expect(many.contains("5 αντίστοιχες εγγραφές"))
        #expect(
            HistorySearchSummary.text(count: 0, totalSeconds: 0, locale: locale, bundle: el) == nil
        )
        let stringsdictURL = try #require(
            el.url(forResource: "Localizable", withExtension: "stringsdict"),
            "Missing el Localizable.stringsdict"
        )
        let stringsdict = try #require(
            PropertyListSerialization.propertyList(
                from: try Data(contentsOf: stringsdictURL), format: nil
            ) as? [String: Any],
            "el Localizable.stringsdict is not a dictionary plist"
        )
        let entry = try #require(
            stringsdict[L10n.historySearchSummary.rawValue] as? [String: Any],
            "Missing history.search.summary in el stringsdict"
        )
        let entries = try #require(
            entry["entries"] as? [String: Any],
            "Missing entries variable in el history.search.summary"
        )
        let pluralKeys = Set(entries.keys).subtracting(
            ["NSStringFormatSpecTypeKey", "NSStringFormatValueTypeKey"]
        )
        #expect(pluralKeys == ["one", "other"], "Greek plural keys changed: \(pluralKeys.sorted())")
        #expect(entries["one"] as? String == "%d αντίστοιχη εγγραφή")
        #expect(entries["other"] as? String == "%d αντίστοιχες εγγραφές")
    }

    /// Greece-region assumptions the `el` product profile pins: 12-hour
    /// clock with `μμ`/`πμ` dayperiod and day-first dates under `el_GR`
    /// (unlike Germany's 24-hour clock — each profile pins its own region).
    @Test("Greece region uses 12-hour times and day-first dates")
    func greeceRegionDateTime() {
        let timeZone = TimeZone(secondsFromGMT: 0)!
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 7
        components.hour = 14
        components.minute = 30
        let date = calendar.date(from: components)!

        let time = DateFormatter()
        time.locale = Locale(identifier: "el_GR")
        time.timeZone = timeZone
        time.timeStyle = .short
        #expect(time.string(from: date) == "2:30\u{202F}μμ")

        let day = DateFormatter()
        day.locale = Locale(identifier: "el_GR")
        day.timeZone = timeZone
        day.dateStyle = .medium
        #expect(day.string(from: date) == "7 Δεκ 2026")
    }

    /// Duration unit words come from Foundation under the caller's locale.
    /// The `λ`/`ώ`/`δ`/`η` abbreviations (vs source `m`/`h`/`s`/`d`) prove
    /// locale-sensitive rendering is active for `el`. Exact pins match
    /// existing practice; a future OS change fails loudly and forces a
    /// conscious update.
    @Test("Greek duration units use Greek abbreviations")
    func greekDurationUnits() {
        let locale = Locale(identifier: "el_GR")
        #expect(DurationFormatting.unit(1, .hour, locale) == "1 ώ")
        #expect(DurationFormatting.unit(1, .minute, locale) == "1 λ")
        #expect(DurationFormatting.unit(1, .second, locale) == "1 δ")
        #expect(DurationFormatting.unit(1, .day, locale) == "1 η")
    }

    /// Natural-language intervals in the Greece region (History D5 grammar
    /// through Foundation unit words): the `λ` minute abbreviation (vs
    /// EN `m`) proves locale-sensitive rendering for every tier.
    @Test("Greek natural durations use Greek intervals")
    func greekNaturalDurations() {
        let locale = Locale(identifier: "el_GR")
        #expect(DurationFormatting.natural(0, locale: locale) == "0 δ")
        #expect(DurationFormatting.natural(33, locale: locale) == "33 δ")
        #expect(DurationFormatting.natural(60, locale: locale) == "1 λ")
        #expect(DurationFormatting.natural(80, locale: locale) == "1 λ 20 δ")
        #expect(DurationFormatting.natural(3_320, locale: locale) == "55 λ 20 δ")
        #expect(DurationFormatting.natural(3_600, locale: locale) == "1 ώ")
        #expect(DurationFormatting.natural(4_320, locale: locale) == "1 ώ 12 λ")
        #expect(DurationFormatting.natural(43_200, locale: locale) == "12 ώ")
        #expect(DurationFormatting.natural(86_400, locale: locale) == "1 η")
        #expect(DurationFormatting.natural(129_600, locale: locale) == "1 η 12 ώ")
        #expect(DurationFormatting.natural(259_200, locale: locale) == "3 η")
    }

    /// Sync-age quantities (Profile "Last synced" row) count in Greek.
    @Test("Greek sync quantities use Greek plurals")
    func greekSyncQuantities() {
        let locale = Locale(identifier: "el_GR")
        #expect(DurationFormatting.syncQuantity(for: .minutes(5), locale: locale) == "5 λεπτά")
        #expect(DurationFormatting.syncQuantity(for: .minutes(59), locale: locale) == "59 λεπτά")
        #expect(DurationFormatting.syncQuantity(for: .hours(2), locale: locale) == "2 ώρες")
        #expect(DurationFormatting.syncQuantity(for: .days(3), locale: locale) == "3 ημέρες")
    }

    /// `el-CY` devices ship no dedicated `.lproj`, so they fall back to
    /// the `el` bundle (same language, Greece-region profile).
    @Test("Cyprus region falls back to the Greek bundle")
    func cyprusRegionFallsBackToGreek() throws {
        #expect(Bundle.main.path(forResource: "el-CY", ofType: "lproj") == nil)
        #expect(Locale(identifier: "el_CY").language.languageCode == "el")
        #expect(
            Bundle.preferredLocalizations(
                from: Self.allLocales, forPreferences: ["el-CY"]
            ).first == "el",
            "Preference el-CY did not resolve to el"
        )
        let el = try bundle(for: "el")
        for key in ["tab.track", "history.day.today", "insights.footnote"] {
            let value = NSLocalizedString(key, bundle: el, comment: "")
            #expect(value != key, "Fallback bundle misses \(key)")
            #expect(!value.isEmpty)
        }
    }

    // MARK: - French locale (add-french-localization)

    /// French plural rule (CLDR `fr`: `one` for 0 and 1, `other`
    /// otherwise — no zero/few/many) through the same stringsdict path
    /// production uses for the search summary, plus a deterministic
    /// stringsdict assertion pinning the `one`/`other` plural keys
    /// (`String.localizedStringWithFormat` uses the ambient process locale,
    /// not the French bundle, so raw specimens cannot pin the French rule —
    /// and the count-0 contract returns nil before plural selection anyway).
    @Test("French search summary uses one/other plurals")
    func frenchSearchSummaryPlurals() throws {
        let fr = try bundle(for: "fr")
        let locale = Locale(identifier: "fr_FR")
        let one = try #require(
            HistorySearchSummary.text(count: 1, totalSeconds: 60, locale: locale, bundle: fr)
        )
        #expect(one.contains("1 entrée correspondante"))
        let many = try #require(
            HistorySearchSummary.text(count: 5, totalSeconds: 60, locale: locale, bundle: fr)
        )
        #expect(many.contains("5 entrées correspondantes"))
        #expect(
            HistorySearchSummary.text(count: 0, totalSeconds: 0, locale: locale, bundle: fr) == nil
        )
        let stringsdictURL = try #require(
            fr.url(forResource: "Localizable", withExtension: "stringsdict"),
            "Missing fr Localizable.stringsdict"
        )
        let stringsdict = try #require(
            PropertyListSerialization.propertyList(
                from: try Data(contentsOf: stringsdictURL), format: nil
            ) as? [String: Any],
            "fr Localizable.stringsdict is not a dictionary plist"
        )
        let entry = try #require(
            stringsdict[L10n.historySearchSummary.rawValue] as? [String: Any],
            "Missing history.search.summary in fr stringsdict"
        )
        let entries = try #require(
            entry["entries"] as? [String: Any],
            "Missing entries variable in fr history.search.summary"
        )
        let pluralKeys = Set(entries.keys).subtracting(
            ["NSStringFormatSpecTypeKey", "NSStringFormatValueTypeKey"]
        )
        #expect(pluralKeys == ["one", "other"], "French plural keys changed: \(pluralKeys.sorted())")
        #expect(entries["one"] as? String == "%d entrée correspondante")
        #expect(entries["other"] as? String == "%d entrées correspondantes")
    }

    /// France-region assumptions the `fr` product profile pins: 24-hour
    /// clock and day-first dates under `fr_FR`.
    @Test("France region uses 24-hour times and day-first dates")
    func franceRegionDateTime() {
        let timeZone = TimeZone(secondsFromGMT: 0)!
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 7
        components.hour = 14
        components.minute = 30
        let date = calendar.date(from: components)!

        let time = DateFormatter()
        time.locale = Locale(identifier: "fr_FR")
        time.timeZone = timeZone
        time.timeStyle = .short
        #expect(time.string(from: date) == "14:30")

        let day = DateFormatter()
        day.locale = Locale(identifier: "fr_FR")
        day.timeZone = timeZone
        day.dateStyle = .medium
        #expect(day.string(from: date) == "7 déc. 2026")
    }

    /// Duration unit words come from Foundation under the caller's locale.
    /// The `fr` pins record the real contract, including the French-specific
    /// day abbreviation (`1j` vs source `1d` — this very difference proves
    /// locale-sensitive rendering is active for `fr`). Exact pins match
    /// existing practice (`1 ч 40 мин`, `1h 20m`); a future OS change fails
    /// loudly and forces a conscious update.
    @Test("French duration units use French abbreviations")
    func frenchDurationUnits() {
        let locale = Locale(identifier: "fr_FR")
        #expect(DurationFormatting.unit(1, .hour, locale) == "1h")
        #expect(DurationFormatting.unit(1, .minute, locale) == "1min")
        #expect(DurationFormatting.unit(1, .second, locale) == "1s")
        #expect(DurationFormatting.unit(1, .day, locale) == "1j")
    }

    /// Natural-language intervals in the France region (History D5 grammar
    /// through Foundation unit words): the `min` minute and `j` day
    /// abbreviations (vs EN `m`/`d`) prove locale-sensitive rendering for
    /// every tier.
    @Test("French natural durations use French intervals")
    func frenchNaturalDurations() {
        let locale = Locale(identifier: "fr_FR")
        #expect(DurationFormatting.natural(0, locale: locale) == "0s")
        #expect(DurationFormatting.natural(33, locale: locale) == "33s")
        #expect(DurationFormatting.natural(60, locale: locale) == "1min")
        #expect(DurationFormatting.natural(80, locale: locale) == "1min 20s")
        #expect(DurationFormatting.natural(3_320, locale: locale) == "55min 20s")
        #expect(DurationFormatting.natural(3_600, locale: locale) == "1h")
        #expect(DurationFormatting.natural(4_320, locale: locale) == "1h 12min")
        #expect(DurationFormatting.natural(43_200, locale: locale) == "12h")
        #expect(DurationFormatting.natural(86_400, locale: locale) == "1j")
        #expect(DurationFormatting.natural(129_600, locale: locale) == "1j 12h")
        #expect(DurationFormatting.natural(259_200, locale: locale) == "3j")
    }

    /// Sync-age quantities (Profile "Last synced" row) count in French.
    @Test("French sync quantities use French plurals")
    func frenchSyncQuantities() {
        let locale = Locale(identifier: "fr_FR")
        #expect(DurationFormatting.syncQuantity(for: .minutes(5), locale: locale) == "5 minutes")
        #expect(DurationFormatting.syncQuantity(for: .minutes(59), locale: locale) == "59 minutes")
        #expect(DurationFormatting.syncQuantity(for: .hours(2), locale: locale) == "2\u{a0}heures")
        #expect(DurationFormatting.syncQuantity(for: .days(3), locale: locale) == "3\u{a0}jours")
    }

    // MARK: - Korean locale (add-korean-localization)

    /// Korean plural rule (CLDR `ko`: `other` only — no one/zero/few/many)
    /// through the same stringsdict path production uses for the search
    /// summary, plus a deterministic stringsdict assertion pinning the
    /// `other`-only plural table (`String.localizedStringWithFormat` uses
    /// the ambient process locale, not the Korean bundle, so raw specimens
    /// cannot pin the Korean rule on their own).
    @Test("Korean search summary uses the other-only plural")
    func koreanSearchSummaryPlurals() throws {
        let ko = try bundle(for: "ko")
        let locale = Locale(identifier: "ko_KR")
        let one = try #require(
            HistorySearchSummary.text(count: 1, totalSeconds: 60, locale: locale, bundle: ko)
        )
        #expect(one.contains("1개의 일치 항목"))
        let many = try #require(
            HistorySearchSummary.text(count: 5, totalSeconds: 60, locale: locale, bundle: ko)
        )
        #expect(many.contains("5개의 일치 항목"))
        #expect(
            HistorySearchSummary.text(count: 0, totalSeconds: 0, locale: locale, bundle: ko) == nil
        )
        let stringsdictURL = try #require(
            ko.url(forResource: "Localizable", withExtension: "stringsdict"),
            "Missing ko Localizable.stringsdict"
        )
        let stringsdict = try #require(
            PropertyListSerialization.propertyList(
                from: try Data(contentsOf: stringsdictURL), format: nil
            ) as? [String: Any],
            "ko Localizable.stringsdict is not a dictionary plist"
        )
        let entry = try #require(
            stringsdict[L10n.historySearchSummary.rawValue] as? [String: Any],
            "Missing history.search.summary in ko stringsdict"
        )
        let entries = try #require(
            entry["entries"] as? [String: Any],
            "Missing entries variable in ko history.search.summary"
        )
        let pluralKeys = Set(entries.keys).subtracting(
            ["NSStringFormatSpecTypeKey", "NSStringFormatValueTypeKey"]
        )
        #expect(pluralKeys == ["other"], "Korean plural keys changed: \(pluralKeys.sorted())")
        #expect(entries["other"] as? String == "%d개의 일치 항목")
    }

    /// South-Korea-region assumptions the `ko` product profile pins:
    /// 12-hour clock with 오전/오후 markers and year-first dates under
    /// `ko_KR` (contrast with the German 24-hour profile).
    @Test("Korea region uses 12-hour times and year-first dates")
    func koreaRegionDateTime() {
        let timeZone = TimeZone(secondsFromGMT: 0)!
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 7
        components.hour = 14
        components.minute = 30
        let date = calendar.date(from: components)!

        let time = DateFormatter()
        time.locale = Locale(identifier: "ko_KR")
        time.timeZone = timeZone
        time.timeStyle = .short
        #expect(time.string(from: date) == "오후 2:30")

        var morningComponents = components
        morningComponents.hour = 9
        morningComponents.minute = 15
        let morning = calendar.date(from: morningComponents)!
        #expect(time.string(from: morning) == "오전 9:15")

        let day = DateFormatter()
        day.locale = Locale(identifier: "ko_KR")
        day.timeZone = timeZone
        day.dateStyle = .medium
        #expect(day.string(from: date) == "2026. 12. 7.")
    }

    /// Duration unit words come from Foundation under the caller's locale.
    /// Exact pins match existing practice (`1 ч 40 мин`, `1h 20m`, `1min`);
    /// a future OS change fails loudly and forces a conscious update.
    @Test("Korean duration units use Korean words")
    func koreanDurationUnits() {
        let locale = Locale(identifier: "ko_KR")
        #expect(DurationFormatting.unit(1, .hour, locale) == "1시간")
        #expect(DurationFormatting.unit(1, .minute, locale) == "1분")
        #expect(DurationFormatting.unit(1, .second, locale) == "1초")
        #expect(DurationFormatting.unit(1, .day, locale) == "1일")
    }

    /// Natural-language intervals in the South Korea region (History D5
    /// grammar through Foundation unit words).
    @Test("Korean natural durations use Korean intervals")
    func koreanNaturalDurations() {
        let locale = Locale(identifier: "ko_KR")
        #expect(DurationFormatting.natural(0, locale: locale) == "0초")
        #expect(DurationFormatting.natural(33, locale: locale) == "33초")
        #expect(DurationFormatting.natural(60, locale: locale) == "1분")
        #expect(DurationFormatting.natural(80, locale: locale) == "1분 20초")
        #expect(DurationFormatting.natural(3_320, locale: locale) == "55분 20초")
        #expect(DurationFormatting.natural(3_600, locale: locale) == "1시간")
        #expect(DurationFormatting.natural(4_320, locale: locale) == "1시간 12분")
        #expect(DurationFormatting.natural(43_200, locale: locale) == "12시간")
        #expect(DurationFormatting.natural(86_400, locale: locale) == "1일")
        #expect(DurationFormatting.natural(129_600, locale: locale) == "1일 12시간")
        #expect(DurationFormatting.natural(259_200, locale: locale) == "3일")
    }

    /// Sync-age quantities (Profile "Last synced" row) count in Korean.
    @Test("Korean sync quantities use Korean words")
    func koreanSyncQuantities() {
        let locale = Locale(identifier: "ko_KR")
        #expect(DurationFormatting.syncQuantity(for: .minutes(5), locale: locale) == "5분")
        #expect(DurationFormatting.syncQuantity(for: .minutes(59), locale: locale) == "59분")
        #expect(DurationFormatting.syncQuantity(for: .hours(2), locale: locale) == "2시간")
        #expect(DurationFormatting.syncQuantity(for: .days(3), locale: locale) == "3일")
    }

    /// `ko-KR` devices resolve to the `ko` bundle (South-Korea-region
    /// profile); no dedicated `ko-KR` `.lproj` ships.
    @Test("Korea region falls back to the Korean bundle")
    func koreaRegionFallsBackToKorean() throws {
        #expect(Bundle.main.path(forResource: "ko-KR", ofType: "lproj") == nil)
        #expect(Locale(identifier: "ko_KR").language.languageCode == "ko")
        #expect(
            Bundle.preferredLocalizations(
                from: Self.allLocales, forPreferences: ["ko-KR"]
            ).first == "ko",
            "Preference ko-KR did not resolve to ko"
        )
        let ko = try bundle(for: "ko")
        for key in ["tab.track", "history.day.today", "insights.footnote"] {
            let value = NSLocalizedString(key, bundle: ko, comment: "")
            #expect(value != key, "Fallback bundle misses \(key)")
            #expect(!value.isEmpty)
        }
    }

    // MARK: - Dutch locale (add-dutch-localization)

    /// Dutch plural rule (CLDR `nl`: `one` for exactly 1 with no visible
    /// fraction digits, `other` otherwise) through the same stringsdict path
    /// production uses for the search summary, plus a deterministic
    /// stringsdict assertion pinning the `one`/`other` plural keys
    /// (`String.localizedStringWithFormat` uses the ambient process locale,
    /// not the Dutch bundle, so raw specimens cannot pin the Dutch rule —
    /// and `nl` shares the integer rule with `en` anyway).
    @Test("Dutch search summary uses one/other plurals")
    func dutchSearchSummaryPlurals() throws {
        let nl = try bundle(for: "nl")
        let locale = Locale(identifier: "nl_NL")
        let one = try #require(
            HistorySearchSummary.text(count: 1, totalSeconds: 60, locale: locale, bundle: nl)
        )
        #expect(one.contains("1 overeenkomende registratie"))
        let many = try #require(
            HistorySearchSummary.text(count: 5, totalSeconds: 60, locale: locale, bundle: nl)
        )
        #expect(many.contains("5 overeenkomende registraties"))
        #expect(
            HistorySearchSummary.text(count: 0, totalSeconds: 0, locale: locale, bundle: nl) == nil
        )
        let stringsdictURL = try #require(
            nl.url(forResource: "Localizable", withExtension: "stringsdict"),
            "Missing nl Localizable.stringsdict"
        )
        let stringsdict = try #require(
            PropertyListSerialization.propertyList(
                from: try Data(contentsOf: stringsdictURL), format: nil
            ) as? [String: Any],
            "nl Localizable.stringsdict is not a dictionary plist"
        )
        let entry = try #require(
            stringsdict[L10n.historySearchSummary.rawValue] as? [String: Any],
            "Missing history.search.summary in nl stringsdict"
        )
        let entries = try #require(
            entry["entries"] as? [String: Any],
            "Missing entries variable in nl history.search.summary"
        )
        let pluralKeys = Set(entries.keys).subtracting(
            ["NSStringFormatSpecTypeKey", "NSStringFormatValueTypeKey"]
        )
        #expect(pluralKeys == ["one", "other"], "Dutch plural keys changed: \(pluralKeys.sorted())")
        #expect(entries["one"] as? String == "%d overeenkomende registratie")
        #expect(entries["other"] as? String == "%d overeenkomende registraties")
    }

    /// Netherlands-region assumptions the `nl` product profile pins:
    /// 24-hour clock and day-first dates under `nl_NL`.
    @Test("Netherlands region uses 24-hour times and day-first dates")
    func netherlandsRegionDateTime() {
        let timeZone = TimeZone(secondsFromGMT: 0)!
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 7
        components.hour = 14
        components.minute = 30
        let date = calendar.date(from: components)!

        let time = DateFormatter()
        time.locale = Locale(identifier: "nl_NL")
        time.timeZone = timeZone
        time.timeStyle = .short
        #expect(time.string(from: date) == "14:30")

        let day = DateFormatter()
        day.locale = Locale(identifier: "nl_NL")
        day.timeZone = timeZone
        day.dateStyle = .medium
        #expect(day.string(from: date) == "7 dec 2026")
    }

    /// Duration unit words come from Foundation under the caller's locale.
    /// The pilot pins the real contract, including the Dutch-specific
    /// hour abbreviation (`1 u` vs source `1h` — this very difference
    /// proves locale-sensitive rendering is active for `nl`). Exact pins
    /// match existing practice (`1 ч 40 мин`, `1h 20m`); a future OS
    /// change fails loudly and forces a conscious update.
    @Test("Dutch duration units use Dutch abbreviations")
    func dutchDurationUnits() {
        let locale = Locale(identifier: "nl_NL")
        #expect(DurationFormatting.unit(1, .hour, locale) == "1 u")
        #expect(DurationFormatting.unit(1, .minute, locale) == "1 m")
        #expect(DurationFormatting.unit(1, .second, locale) == "1 s")
        #expect(DurationFormatting.unit(1, .day, locale) == "1 d")
    }

    /// Natural-language intervals in the Netherlands region (History D5
    /// grammar through Foundation unit words): the `u` hour abbreviation
    /// (vs EN `h`) proves locale-sensitive rendering for every tier.
    @Test("Dutch natural durations use Dutch intervals")
    func dutchNaturalDurations() {
        let locale = Locale(identifier: "nl_NL")
        #expect(DurationFormatting.natural(0, locale: locale) == "0 s")
        #expect(DurationFormatting.natural(33, locale: locale) == "33 s")
        #expect(DurationFormatting.natural(60, locale: locale) == "1 m")
        #expect(DurationFormatting.natural(80, locale: locale) == "1 m 20 s")
        #expect(DurationFormatting.natural(3_320, locale: locale) == "55 m 20 s")
        #expect(DurationFormatting.natural(3_600, locale: locale) == "1 u")
        #expect(DurationFormatting.natural(4_320, locale: locale) == "1 u 12 m")
        #expect(DurationFormatting.natural(43_200, locale: locale) == "12 u")
        #expect(DurationFormatting.natural(86_400, locale: locale) == "1 d")
        #expect(DurationFormatting.natural(129_600, locale: locale) == "1 d 12 u")
        #expect(DurationFormatting.natural(259_200, locale: locale) == "3 d")
    }

    /// Sync-age quantities (Profile "Last synced" row) count in Dutch.
    @Test("Dutch sync quantities use Dutch plurals")
    func dutchSyncQuantities() {
        let locale = Locale(identifier: "nl_NL")
        #expect(DurationFormatting.syncQuantity(for: .minutes(5), locale: locale) == "5 minuten")
        #expect(DurationFormatting.syncQuantity(for: .minutes(59), locale: locale) == "59 minuten")
        #expect(DurationFormatting.syncQuantity(for: .hours(2), locale: locale) == "2 uur")
        #expect(DurationFormatting.syncQuantity(for: .days(3), locale: locale) == "3 dagen")
    }

    /// `nl-BE` devices ship no dedicated `.lproj`, so they fall back to
    /// the `nl` bundle (same language, Netherlands-region profile).
    @Test("Belgian region falls back to the Dutch bundle")
    func belgianRegionFallsBackToDutch() throws {
        #expect(Bundle.main.path(forResource: "nl-BE", ofType: "lproj") == nil)
        #expect(Locale(identifier: "nl_BE").language.languageCode == "nl")
        #expect(
            Bundle.preferredLocalizations(
                from: Self.allLocales, forPreferences: ["nl-BE"]
            ).first == "nl",
            "Preference nl-BE did not resolve to nl"
        )
        let nl = try bundle(for: "nl")
        for key in ["tab.track", "history.day.today", "insights.footnote"] {
            let value = NSLocalizedString(key, bundle: nl, comment: "")
            #expect(value != key, "Fallback bundle misses \(key)")
            #expect(!value.isEmpty)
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
