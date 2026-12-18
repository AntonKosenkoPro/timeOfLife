#if SCREENSHOT_CAPTURE
import Foundation

/// Folded release-copy data for the six release decks plus the German
/// planner titles (full review pack). Source pin:
/// `scripts/screenshots/decks/release-copy.json`; this file is its folded
/// Swift form so capture needs no bundle resource and no `project.yml`
/// change (the shipped decks stay folded arrays in `ScreenshotFixture`).
/// Regenerate the three dictionaries with the tiny deterministic inline
/// `python3 -c` generator from the handoff (JSON insertion order per
/// locale; asserts no `"`, `\`, or control characters in any string so
/// JSON double-quoting stays valid Swift). Captions are deliberately NOT
/// folded: panel compositing owns them in Python. `de` carries no
/// texts/notes here (identity through `deEntryTexts`); existing five
/// decks are unchanged.
enum ScreenshotReleaseCopy {
    /// German draft twin key (`ScreenshotFixture.deEntryTexts[0]`).
    static let germanDraftKey = "Morgenlauf"
    /// German Add-entry sample key (also fixture index 21's text).
    static let germanAddEntryKey = "Konzentriertes Arbeiten"
    /// German notes key (the single notes value, fixture index 21).
    static let germanNotesKey = "Offline-Modus fertiggestellt"

    /// Locales whose entry texts/notes come from this fold.
    static let deckLocales = ["el", "fr", "it", "ja", "ko", "nl"]
    /// Locales seeding the three planner tasks (`de` plus the six decks).
    static let plannerLocales = ["de", "el", "fr", "it", "ja", "ko", "nl"]

    private static let textsByLocale: [String: [String: String]] = [
        "el": [
            "Abendspaziergang": "Βραδινή βόλτα",
            "Brunch": "Μπραντς",
            "Brötchen zum Frühstück": "Ψωμάκια για πρωινό",
            "Code prüfen": "Έλεγχος κώδικα",
            "Design-Abstimmung": "Συνάντηση σχεδιασμού",
            "Filmabend": "Βραδιά ταινίας",
            "Fitnessstudio": "Γυμναστήριο",
            "Fußballabend": "Βραδιά ποδοσφαίρου",
            "Grillabend": "Βραδιά μπάρμπεκιου",
            "Kaffee": "Καφές",
            "Konzentriertes Arbeiten": "Συγκεντρωμένη εργασία",
            "Konzert im Kiez": "Συναυλία στη γειτονιά",
            "Lauf im Wald": "Τρέξιμο στο δάσος",
            "Lesen": "Διάβασμα",
            "Livemusik": "Ζωντανή μουσική",
            "Mittagessen mit dem Team": "Μεσημεριανό με την ομάδα",
            "Mittagspause": "Μεσημεριανό διάλειμμα",
            "Morgenlauf": "Πρωινό τρέξιμο",
            "Nebenprojekt": "Παράλληλο πρότζεκτ",
            "Posteingang aufräumen": "Καθαρισμός εισερχομένων",
            "Quartalsplanung mit dem Plattformteam und den Fachbereichen": "Τριμηνιαίος σχεδιασμός πλατφόρμας και τμημάτων",
            "Schwimmen im Strandbad": "Κολύμπι σε εξωτερική πισίνα",
            "Suppe zum Mittag": "Σούπα για μεσημεριανό",
            "Wocheneinkauf": "Εβδομαδιαία ψώνια",
            "Wochenmarkt": "Λαϊκή αγορά",
            "Yoga": "Γιόγκα",
            "kaffee": "καφές",
        ],
        "fr": [
            "Abendspaziergang": "Balade du soir",
            "Brunch": "Brunch",
            "Brötchen zum Frühstück": "Petits pains pour le petit-déjeuner",
            "Code prüfen": "Revue de code",
            "Design-Abstimmung": "Réunion design",
            "Filmabend": "Soirée cinéma",
            "Fitnessstudio": "Salle de sport",
            "Fußballabend": "Soirée foot",
            "Grillabend": "Soirée barbecue",
            "Kaffee": "Café",
            "Konzentriertes Arbeiten": "Travail concentré",
            "Konzert im Kiez": "Concert dans le quartier",
            "Lauf im Wald": "Course en forêt",
            "Lesen": "Lecture",
            "Livemusik": "Musique live",
            "Mittagessen mit dem Team": "Déjeuner avec l’équipe",
            "Mittagspause": "Pause déjeuner",
            "Morgenlauf": "Course du matin",
            "Nebenprojekt": "Projet parallèle",
            "Posteingang aufräumen": "Boîte de réception triée",
            "Quartalsplanung mit dem Plattformteam und den Fachbereichen": "Planification trimestrielle plateforme et métiers",
            "Schwimmen im Strandbad": "Natation en plein air",
            "Suppe zum Mittag": "Soupe à midi",
            "Wocheneinkauf": "Courses de la semaine",
            "Wochenmarkt": "Marché hebdomadaire",
            "Yoga": "Yoga",
            "kaffee": "café",
        ],
        "it": [
            "Abendspaziergang": "Passeggiata serale",
            "Brunch": "Brunch",
            "Brötchen zum Frühstück": "Panini a colazione",
            "Code prüfen": "Revisione del codice",
            "Design-Abstimmung": "Riunione di design",
            "Filmabend": "Serata cinema",
            "Fitnessstudio": "Palestra",
            "Fußballabend": "Serata calcio",
            "Grillabend": "Grigliata serale",
            "Kaffee": "Caffè",
            "Konzentriertes Arbeiten": "Lavoro concentrato",
            "Konzert im Kiez": "Concerto nel quartiere",
            "Lauf im Wald": "Corsa nella foresta",
            "Lesen": "Lettura",
            "Livemusik": "Musica dal vivo",
            "Mittagessen mit dem Team": "Pranzo con il team",
            "Mittagspause": "Pausa pranzo",
            "Morgenlauf": "Corsa mattutina",
            "Nebenprojekt": "Progetto collaterale",
            "Posteingang aufräumen": "Pulizia della posta in arrivo",
            "Quartalsplanung mit dem Plattformteam und den Fachbereichen": "Pianificazione trimestrale con piattaforma e reparti",
            "Schwimmen im Strandbad": "Nuoto all'aperto",
            "Suppe zum Mittag": "Zuppa a pranzo",
            "Wocheneinkauf": "Spesa settimanale",
            "Wochenmarkt": "Mercato settimanale",
            "Yoga": "Yoga",
            "kaffee": "caffè",
        ],
        "ja": [
            "Abendspaziergang": "夕方の散歩",
            "Brunch": "ブランチ",
            "Brötchen zum Frühstück": "朝食のロールパン",
            "Code prüfen": "コードレビュー",
            "Design-Abstimmung": "デザイン調整",
            "Filmabend": "映画の夜",
            "Fitnessstudio": "ジム",
            "Fußballabend": "サッカーの夜",
            "Grillabend": "バーベキューの夜",
            "Kaffee": "コーヒー",
            "Konzentriertes Arbeiten": "集中作業",
            "Konzert im Kiez": "近所のコンサート",
            "Lauf im Wald": "森でのランニング",
            "Lesen": "読書",
            "Livemusik": "ライブ音楽",
            "Mittagessen mit dem Team": "チームと昼食",
            "Mittagspause": "昼休憩",
            "Morgenlauf": "朝のランニング",
            "Nebenprojekt": "サイドプロジェクト",
            "Posteingang aufräumen": "受信トレイ整理",
            "Quartalsplanung mit dem Plattformteam und den Fachbereichen": "プラットフォームと各部門の四半期計画",
            "Schwimmen im Strandbad": "屋外プールで泳ぐ",
            "Suppe zum Mittag": "昼食のスープ",
            "Wocheneinkauf": "週の買い物",
            "Wochenmarkt": "週のマーケット",
            "Yoga": "ヨガ",
            "kaffee": "コーヒー 1杯",
        ],
        "ko": [
            "Abendspaziergang": "저녁 산책",
            "Brunch": "브런치",
            "Brötchen zum Frühstück": "아침 식사 롤빵",
            "Code prüfen": "코드 검토",
            "Design-Abstimmung": "디자인 회의",
            "Filmabend": "영화의 밤",
            "Fitnessstudio": "헬스장",
            "Fußballabend": "축구의 밤",
            "Grillabend": "바비큐 파티",
            "Kaffee": "커피",
            "Konzentriertes Arbeiten": "집중 작업",
            "Konzert im Kiez": "동네 콘서트",
            "Lauf im Wald": "숲속 러닝",
            "Lesen": "독서",
            "Livemusik": "라이브 음악",
            "Mittagessen mit dem Team": "팀과의 점심",
            "Mittagspause": "점심 휴식",
            "Morgenlauf": "아침 러닝",
            "Nebenprojekt": "사이드 프로젝트",
            "Posteingang aufräumen": "받은편지함 정리",
            "Quartalsplanung mit dem Plattformteam und den Fachbereichen": "플랫폼 팀과 부서의 분기 계획",
            "Schwimmen im Strandbad": "야외 수영",
            "Suppe zum Mittag": "점심 수프",
            "Wocheneinkauf": "주간 장보기",
            "Wochenmarkt": "주간 시장",
            "Yoga": "요가",
            "kaffee": "커피 한 잔",
        ],
        "nl": [
            "Abendspaziergang": "Avondwandeling",
            "Brunch": "Brunch",
            "Brötchen zum Frühstück": "Broodjes voor ontbijt",
            "Code prüfen": "Code controleren",
            "Design-Abstimmung": "Designoverleg",
            "Filmabend": "Filmavond",
            "Fitnessstudio": "Sportschool",
            "Fußballabend": "Voetbalavond",
            "Grillabend": "Barbecueavond",
            "Kaffee": "Koffie",
            "Konzentriertes Arbeiten": "Geconcentreerd werken",
            "Konzert im Kiez": "Concert in de wijk",
            "Lauf im Wald": "Hardlopen in het bos",
            "Lesen": "Lezen",
            "Livemusik": "Livemuziek",
            "Mittagessen mit dem Team": "Lunch met het team",
            "Mittagspause": "Lunchpauze",
            "Morgenlauf": "Ochtendloop",
            "Nebenprojekt": "Zijproject",
            "Posteingang aufräumen": "Inbox opruimen",
            "Quartalsplanung mit dem Plattformteam und den Fachbereichen": "Kwartaalplanning platformteam en afdelingen",
            "Schwimmen im Strandbad": "Zwemmen in openluchtbad",
            "Suppe zum Mittag": "Soep voor de lunch",
            "Wocheneinkauf": "Weekboodschappen",
            "Wochenmarkt": "Weekmarkt",
            "Yoga": "Yoga",
            "kaffee": "koffie",
        ],
    ]

    private static let notesByLocale: [String: [String: String]] = [
        "el": [
            "Offline-Modus fertiggestellt": "Έτοιμη η λειτουργία offline",
        ],
        "fr": [
            "Offline-Modus fertiggestellt": "Mode hors ligne terminé",
        ],
        "it": [
            "Offline-Modus fertiggestellt": "Modalità offline completata",
        ],
        "ja": [
            "Offline-Modus fertiggestellt": "オフライン機能が完成",
        ],
        "ko": [
            "Offline-Modus fertiggestellt": "오프라인 모드 완성",
        ],
        "nl": [
            "Offline-Modus fertiggestellt": "Offlinemodus voltooid",
        ],
    ]

    private static let plannerByLocale: [String: [String]] = [
        "de": [
            "Entwürfe prüfen",
            "Zahnarzttermin buchen",
            "Unterlagen sortieren",
        ],
        "el": [
            "Έλεγχος σχεδίων",
            "Ραντεβού με οδοντίατρο",
            "Τακτοποίηση εγγράφων",
        ],
        "fr": [
            "Relire les brouillons",
            "Rendez-vous chez le dentiste",
            "Trier les papiers",
        ],
        "it": [
            "Rivedere le bozze",
            "Prenotare il dentista",
            "Sistemare i documenti",
        ],
        "ja": [
            "原稿を確認する",
            "歯医者の予約を取る",
            "書類を整理する",
        ],
        "ko": [
            "초안 검토하기",
            "치과 예약하기",
            "문서 정리하기",
        ],
        "nl": [
            "Concepten nalopen",
            "Tandartsafspraak maken",
            "Documenten sorteren",
        ],
    ]

    static func isDeckLocale(_ localeIdentifier: String) -> Bool {
        deckLocales.contains(localeIdentifier)
    }

    static func isPlannerLocale(_ localeIdentifier: String) -> Bool {
        plannerLocales.contains(localeIdentifier)
    }

    /// Maps German entry texts (fixture order) through this locale's
    /// folded texts, or nil when the locale has no fold (existing decks
    /// and `de` resolve elsewhere). Throws `deck-length-mismatch` —
    /// never a silent fallback — when any German key is unmapped/empty.
    static func mappedTexts(for localeIdentifier: String, germanTexts: [String]) throws -> [String]? {
        guard let dict = textsByLocale[localeIdentifier] else { return nil }
        return try germanTexts.map { german in
            guard let value = dict[german], !value.isEmpty else {
                throw ScreenshotRequestError(
                    code: "deck-length-mismatch",
                    detail: "Release-copy texts for \(localeIdentifier) lack a mapping for German key '\(german)'."
                )
            }
            return value
        }
    }

    /// The localized notes value for the German notes key, or nil when
    /// the locale has no fold.
    static func notesValue(for localeIdentifier: String) -> String? {
        notesByLocale[localeIdentifier]?[germanNotesKey]
    }

    /// The three planner titles for a planner locale (empty otherwise).
    static func plannerTitles(for localeIdentifier: String) -> [String] {
        plannerByLocale[localeIdentifier] ?? []
    }

    /// Folded draft-twin text (`germanDraftKey` mapping), if folded.
    static func draftText(for localeIdentifier: String) -> String? {
        textsByLocale[localeIdentifier]?[germanDraftKey]
    }

    /// Folded Add-entry sample text (`germanAddEntryKey` mapping).
    static func addEntryText(for localeIdentifier: String) -> String? {
        textsByLocale[localeIdentifier]?[germanAddEntryKey]
    }
}
#endif
