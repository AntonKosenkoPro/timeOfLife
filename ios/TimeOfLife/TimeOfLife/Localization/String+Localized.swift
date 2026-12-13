// This catalog keeps localization keys together and grows as strings are added.
// swiftlint:disable file_length

import Foundation

/// Compile-time-safe localization keys. Each case maps to a key in
/// `Localizable.strings` (every shipped locale). The single test in `LocalizationTests`
/// asserts every case resolves in every bundle.
enum L10n: String, CaseIterable {
    // App
    case appName = "app.name"

    // Welcome
    case welcomeTagline = "welcome.tagline"
    case welcomeContinueWithEmail = "welcome.continueWithEmail"

    // Auth gate (account-bound-local-data: required-voice launch gate)
    case authGateTitle = "authGate.title"

    // Guest use (optional-account-sync: account is optional, sync only)
    case welcomeGuestAction = "welcome.guestAction"
    case welcomeSyncOptionalNote = "welcome.syncOptionalNote"
    case profileEnableSync = "profile.enableSync"
    case profileGuestFooter = "profile.guestFooter"
    case syncEnrollmentTitle = "syncEnrollment.title"
    case syncEnrollmentMessage = "syncEnrollment.message"
    case syncEnrollmentPreparing = "syncEnrollment.preparing"
    case syncEnrollmentCancel = "syncEnrollment.cancel"
    case syncEnrollmentRetry = "syncEnrollment.retry"
    case syncEnrollmentErrorPreparation = "syncEnrollment.error.preparation"
    case syncEnrollmentErrorInProgress = "syncEnrollment.error.inProgress"
    case syncEnrollmentErrorNoDataset = "syncEnrollment.error.noDataset"
    case syncEnrollmentErrorCancelled = "syncEnrollment.error.cancelled"
    case syncEnrollmentErrorUnavailable = "syncEnrollment.error.unavailable"
    case trackResumeDormant = "track.resumeDormant"

    // Email entry (passwordless)
    case emailEntryTitle = "emailEntry.title"
    case emailEntryEmail = "emailEntry.email"
    case emailEntrySubtitle = "emailEntry.subtitle"
    case emailEntrySubmit = "emailEntry.submit"

    // OTP entry
    case otpTitle = "otp.title"
    case otpSentTo = "otp.sentTo"
    case otpResend = "otp.resend"
    case otpResendCountdown = "otp.resendCountdown"
    // OTP field VoiceOver copy (was hardcoded in `OtpCodeField`).
    case otpCodeLabel = "otp.codeLabel"
    case otpCodeHint = "otp.codeHint"

    // Apple sign in (overlay label — the native control is hidden
    // from the accessibility tree, so this carries the spoken title)
    case appleSignInTitle = "appleSignIn.title"
    case appleSignInError = "appleSignIn.error"

    // Timer (plain-text capture, remove-activities-layer)
    case timerStart = "timer.start"
    case timerStop = "timer.stop"
    case timerStopHint = "timer.stopHint"
    case timerIdlePrompt = "timer.idlePrompt"
    case timerNamePlaceholder = "timer.namePlaceholder"
    case timerSaved = "timer.saved"
    case timerSaving = "timer.saving"
    case timerRunning = "timer.running"
    case timerReady = "timer.ready"
    case timerChooserRecent = "timer.chooserRecent"
    case timerRecentsEmptyHint = "timer.recentsEmptyHint"
    case timerSelectActivity = "timer.selectActivity"
    case timerCompactStop = "timer.compactStop"
    case timerCompactRunning = "timer.compactRunning"
    case timerStartedAt = "timer.startedAt"
    case timerStartedYesterday = "timer.startedYesterday"
    case timerStartEditorTitle = "timer.startEditorTitle"
    case timerStartToday = "timer.startToday"
    case timerStartYesterday = "timer.startYesterday"
    case timerStartConfirm = "timer.startConfirm"
    case timerStartBack5 = "timer.startBack5"
    case timerStartForward5 = "timer.startForward5"
    case timerStartForward15 = "timer.startForward15"
    case timerStartForward30 = "timer.startForward30"

    // Live Activity end-card (renders in the widget extension from the
    // shared strings; the case exists so LocalizationTests pins the key
    // in both bundles).
    case activitySavedWithDuration = "activity.savedWithDuration"

    // App shell
    case tabTrack = "tab.track"
    case tabHistory = "tab.history"
    case tabInsights = "tab.insights"
    case profileTitle = "profile.title"
    case profileAccount = "profile.account"
    case profileSignOut = "profile.signOut"
    case profileSyncNow = "profile.syncNow"
    case profileSyncing = "profile.syncing"
    case profileSyncedSuccessfully = "profile.syncedSuccessfully"
    case profileLastSyncedAgo = "profile.lastSynced.ago"
    case profileLastSyncedJustNow = "profile.lastSynced.justNow"
    case profileSyncError = "profile.syncError"
    case profileCategories = "profile.categories"
    case profileOnDevice = "profile.onDevice"
    case profileOnDeviceFooter = "profile.onDeviceFooter"
    case profileEraseLocalData = "profile.eraseLocalData"
    case profileEraseLocalDataConfirmTitle = "profile.eraseLocalDataConfirmTitle"
    case profileEraseLocalDataConfirmMessage = "profile.eraseLocalDataConfirmMessage"
    case profileEraseConfirm = "profile.eraseConfirm"
    case profileEraseCancel = "profile.eraseCancel"
    case profileVersionDebugSuffix = "profile.versionDebugSuffix"
    case profileVersionInternalSuffix = "profile.versionInternalSuffix"

    // Destination empty states
    case historyEmptyTitle = "history.emptyTitle"
    case historyEmptySubtitle = "history.emptySubtitle"
    case insightsEmptyTitle = "insights.emptyTitle"
    case insightsEmptySubtitle = "insights.emptySubtitle"

    // History day groups (history-entry-list spec)
    case historyDayToday = "history.day.today"
    case historyDayYesterday = "history.day.yesterday"
    case historyInProgress = "history.inProgress"
    case historyTracked = "history.tracked"
    case historyHasNotes = "history.hasNotes"
    case historyMatching = "history.matching"
    case historyCopyName = "history.copyName"
    case historyCopyNotes = "history.copyNotes"

    // History search (history-search spec)
    case historySearchPrompt = "history.search.prompt"
    case historySearchNoResults = "history.search.noResults"
    case historySearchNoResultsSubtitle = "history.search.noResults.subtitle"
    case historySearchClear = "history.search.clear"
    case historySearchHint = "history.search.hint"
    case historySearchNotesLabel = "history.search.notesLabel"
    case historySearchSummary = "history.search.summary"
    case historySearchErrorUnknown = "history.search.error.unknown"
    case historySearchErrorScope = "history.search.error.scope"
    case historySearchErrorEmpty = "history.search.error.empty"
    case historySearchErrorQuote = "history.search.error.quote"
    case historySearchErrorDate = "history.search.error.date"
    case historySearchErrorRange = "history.search.error.range"
    case historySearchErrorOperator = "history.search.error.operator"
    case historySearchErrorHas = "history.search.error.has"
    case historySearchErrorTime = "history.search.error.time"
    case historySearchErrorDuration = "history.search.error.duration"

    // History pull-to-refresh (history-pull-to-sync change)
    case historyPullOffline = "history.pull.offline"
    case historySyncErrorTitle = "history.syncError.title"

    // Common
    case commonOk = "common.ok"
    case commonAnd = "common.and"

    // Validation (AuthValidator unified messages, Requirements U4)
    case validationEmailEmpty = "validation.emailEmpty"
    case validationEmailPrefix = "validation.email.prefix"
    case validationEmailRuleInvalid = "validation.email.rule.invalid"
    case validationEmailRuleTooLong = "validation.email.rule.tooLong"
    case validationOtpEmpty = "validation.otpEmpty"
    case validationOtpPrefix = "validation.otp.prefix"
    case validationOtpRuleInvalid = "validation.otp.rule.invalid"

    // Insights breakdown (insights-breakdown)
    case insightsPeriodToday = "insights.period.today"
    case insightsPeriodWeek = "insights.period.week"
    case insightsPeriodAll = "insights.period.all"
    case insightsLensCategory = "insights.lens.category"
    case insightsLensActivity = "insights.lens.activity"
    case insightsNoCategory = "insights.noCategory"
    case insightsFootnote = "insights.footnote"
    case insightsEmptyToday = "insights.empty.today"
    case insightsEmptyWeek = "insights.empty.week"

    // Log Time sheet (manual-entry spec)
    case logTimeTitle = "logTime.title"
    case logTimeCancel = "logTime.cancel"
    case logTimeStarts = "logTime.starts"
    case logTimeEnds = "logTime.ends"

    // Unified entry form (entry-editor spec: CREATE + EDIT modes)
    case entryEditTitle = "entry.editTitle"
    // Calendar-grammar icon buttons (fix-50-nav-buttons): VoiceOver labels
    // for the X dismiss (CREATE sheet) and the checkmark confirms.
    case entryDismissLabel = "entry.dismissLabel"
    case entryConfirmAddLabel = "entry.confirmAddLabel"
    case entryConfirmSaveLabel = "entry.confirmSaveLabel"
    case entryDeleteTitle = "entry.deleteTitle"
    case entryDeleteMessage = "entry.deleteMessage"
    case entryDeleteConfirm = "entry.deleteConfirm"
    case entryStaleError = "entry.staleError"
    case entryNameLabel = "entry.nameLabel"
    case entryNamePlaceholder = "entry.namePlaceholder"
    case entryDuration = "entry.duration"
    case entryInvalidInterval = "entry.invalidInterval"
    case entryCategoriesLabel = "entry.categoriesLabel"
    case entryNotesLabel = "entry.notesLabel"
    case entryNotesPlaceholder = "entry.notesPlaceholder"

    // History manual entry (add-manual-entry)
    case historyLogTime = "history.logTime"

    // Name picker (dedicated-name-picker: shared push page)
    case nameClear = "name.clear"
    case namePickerTitle = "name.pickerTitle"
    case namePickerNoMatchHint = "name.pickerNoMatchHint"
    // Notes editor live counter (extend-notes-limit: `<name> • <n>/2000`,
    // name omitted when empty)
    case notesEditorSubtitle = "notes.editorSubtitle"
    case notesEditorCounter = "notes.editorCounter"
    // Expanded notes editor empty-state placeholder (change-expanded-notes-placeholder):
    // warm free-writing prompt, distinct from the collapsed `entry.notesPlaceholder`.
    case notesEditorPlaceholder = "notes.editorPlaceholder"
    // Post-stop notes decision (preserve-running-notes-on-live-stop): the
    // retained unconfirmed running-notes text is reviewed before saving.
    case notesStopDecisionTitle = "notes.stopDecisionTitle"
    case notesStopDecisionMessage = "notes.stopDecisionMessage"
    case notesStopDecisionReview = "notes.stopDecisionReview"
    case notesStopDecisionDiscard = "notes.stopDecisionDiscard"

    // Starter categories (category-management spec, seed requirement)
    case categorySeedWork = "category.seed.work"
    case categorySeedHobby = "category.seed.hobby"
    case categorySeedSport = "category.seed.sport"
    case categorySeedEducation = "category.seed.education"
    case categorySeedRelax = "category.seed.relax"
    case categorySeedSleep = "category.seed.sleep"
    case categorySeedEntertainment = "category.seed.entertainment"
    case categorySeedFood = "category.seed.food"

    // Day planner (add-day-planner)
    case plannerTitle = "planner.title"
    case plannerProgressLabel = "planner.progressLabel"
    case plannerEmptyHint = "planner.emptyHint"
    case plannerComposerPlaceholder = "planner.composerPlaceholder"
    case plannerCreateTitle = "planner.createTitle"
    case plannerAdd = "planner.add"
    case plannerEditorTitle = "planner.editorTitle"
    case plannerSave = "planner.save"
    case plannerMarkDone = "planner.markDone"
    case plannerReopen = "planner.reopen"
    case plannerNoMatch = "planner.noMatch"
    case plannerBlockedStart = "planner.blockedStart"
    case plannerDeleteRunning = "planner.deleteRunning"
    case plannerNameTooLong = "planner.nameTooLong"
    case plannerInProgress = "planner.inProgress"
    case plannerReorder = "planner.reorder"

    // Undo (chip selection accessibility; the category UndoToast is gone —
    // deletions undo through the system Undo confirmation instead)
    case undoSelected = "undo.selected"
    case undoNotSelected = "undo.notSelected"
    case undoSelectedPosition = "undo.selectedPosition"

    // Manage categories (category-management D4)
    case manageCategoriesTitle = "manage.categories.title"
    case manageCategoriesAdd = "manage.categories.add"
    case manageCategoriesEmptyTitle = "manage.categories.emptyTitle"
    case manageCategoriesEmptySubtitle = "manage.categories.emptySubtitle"
    case manageCategoriesRowA11y = "manage.categories.rowA11y"
    case manageCategoriesEditHint = "manage.categories.editHint"
    case manageCategoriesLoading = "manage.categories.loading"
    case deleteCategoryTitle = "delete.category.title"
    case deleteCategoryMessage = "delete.category.message"
    case deleteCategoryConfirm = "delete.category.confirm"
    case errorCategoryExists = "error.categoryExists"
    case errorConflict = "error.conflict"
    case errorLocalPersistence = "error.localPersistence"

    // Category editor (category-management D4)
    case categoryEditorCreateTitle = "categoryEditor.createTitle"
    case categoryEditorEditTitle = "categoryEditor.editTitle"
    case categoryEditorNameLabel = "categoryEditor.nameLabel"
    case categoryEditorNamePlaceholder = "categoryEditor.namePlaceholder"
    case categoryEditorIconLabel = "categoryEditor.iconLabel"
    case categoryEditorIconUnavailable = "categoryEditor.iconUnavailable"
    case categoryEditorSave = "categoryEditor.save"
    case categoryEditorCancel = "categoryEditor.cancel"
    // Calendar-grammar icon buttons (unify-category-editor-chrome):
    // VoiceOver labels for the X dismiss and the checkmark save.
    case categoryEditorDismissLabel = "categoryEditor.dismissLabel"
    case categoryEditorConfirmSaveLabel = "categoryEditor.confirmSaveLabel"
    case categoryEditorDelete = "categoryEditor.delete"
    case categoryNameRequired = "category.nameRequired"
    case categoryNameTooLong = "category.nameTooLong"

    // Sign out confirmation
    case signOutCancel = "signOut.cancel"

    // Account (Profile → Account; app-shell + account-deletion specs)
    case accountTitle = "account.title"
    case accountIdentitySection = "account.identitySection"
    case accountIdentityFooter = "account.identityFooter"
    case accountThisDeviceSection = "account.thisDeviceSection"
    case accountThisDeviceFooter = "account.thisDeviceFooter"
    case accountDeleteLocalData = "account.deleteLocalData"
    case accountSignOutConfirmTitle = "account.signOutConfirmTitle"
    case accountSignOutConfirmMessage = "account.signOutConfirmMessage"
    case accountPermanentSection = "account.permanentSection"
    case accountPermanentFooter = "account.permanentFooter"
    case accountDeleteTitle = "account.deleteTitle"
    case accountDeleteMessage = "account.deleteMessage"
    case accountDeleteConfirm = "account.deleteConfirm"
    case accountDeletingProgress = "account.deletingProgress"
    case accountDeleteError = "account.deleteError"
    case accountDeleteFailedTitle = "account.deleteFailedTitle"
    case accountDeleteOffline = "account.deleteOffline"
    case accountDeleteOfflineTitle = "account.deleteOfflineTitle"
    case accountStillExists = "account.stillExists"
    case accountStillExistsTitle = "account.stillExistsTitle"
    case accountPendingAppleUnlink = "account.pendingAppleUnlink"
    case accountCleanupRetryTitle = "account.cleanupRetryTitle"
    case accountCleanupRetryMessage = "account.cleanupRetryMessage"
    case accountCleanupRetryConfirm = "account.cleanupRetryConfirm"

    // Guest local-only dataset (optional-account-sync guest erase)
    case guestDeleteLocalData = "guest.deleteLocalData"
    case guestDeleteLocalDataConfirmTitle = "guest.deleteLocalDataConfirmTitle"
    case guestDeleteLocalDataConfirmMessage = "guest.deleteLocalDataConfirmMessage"

    /// Resolves the key via `NSLocalizedString` against `Localizable.strings`.
    /// In Screenshot builds an active capture override (`ScreenshotLocale`,
    /// set from the request before the shell mounts) resolves first so
    /// chrome matches the request in the same launch; otherwise identical
    /// to shipping behavior. Explicit-bundle helpers below are unchanged.
    var text: String {
        #if SCREENSHOT_CAPTURE
        if let override = ScreenshotLocale.localizedString(key: rawValue) {
            return override
        }
        #endif
        return NSLocalizedString(rawValue, comment: "")
    }

}

extension String {
    /// Convenience for ad-hoc keys not enumerated in `L10n` (e.g. server error
    /// codes). Falls back to the key itself if missing. Same capture
    /// override as `L10n.text` (see above).
    static func localized(_ key: String) -> String {
        #if SCREENSHOT_CAPTURE
        if let override = ScreenshotLocale.localizedString(key: key) {
            return override
        }
        #endif
        return NSLocalizedString(key, comment: "")
    }

    /// The eight localized starter category names in creation order (the
    /// single source for seeding; used by `RootView` and `TrackViewModel`).
    static var starterCategoryNames: [String] {
        [
            L10n.categorySeedWork.text,
            L10n.categorySeedHobby.text,
            L10n.categorySeedSport.text,
            L10n.categorySeedEducation.text,
            L10n.categorySeedRelax.text,
            L10n.categorySeedSleep.text,
            L10n.categorySeedEntertainment.text,
            L10n.categorySeedFood.text,
        ]
    }
}

/// Maps an `APIError` to a localized user-facing string via its error `code`.
/// `L10n.text` expects the *bare* code and prepends `error.` itself — passing
/// a full key here misses every lookup and collapses all specific messages
/// to `error.unknown` (issue #279: a 401 `invalid_otp` showed the generic
/// banner).
enum ErrorLocalization {
    static func message(for error: APIError) -> String {
        switch error {
        case .offline: return L10n.text(in: .default, code: "offline")
        case let .server(code, _, _): return L10n.text(in: .default, code: code)
        case let .authenticationRejected(code, _, _): return L10n.text(in: .default, code: code)
        case .unauthorized: return L10n.text(in: .default, code: "unauthorized")
        case .storage: return L10n.text(in: .default, code: "localPersistence")
        default: return L10n.text(in: .default, code: "unknown")
        }
    }

    /// Code-level failure label for auth logs: the stable server `code` when
    /// the envelope carried one, otherwise the local error category. Never
    /// includes PII (no email, code, tokens, or server free-text).
    static func logLabel(for error: APIError) -> String {
        switch error {
        case let .server(code, _, _), let .authenticationRejected(code, _, _):
            return code
        case .offline: return "offline"
        case .transport: return "transport"
        case .decoding: return "decoding"
        case .storage: return "storage"
        case .invalidRequest: return "invalid_request"
        case .unauthorized: return "unauthorized"
        case .unexpected: return "unexpected"
        }
    }
}

extension L10n {
    /// Localized VoiceOver names for the closed CatalogIcon set. The dynamic
    /// key keeps the enum focused on user-facing copy while still requiring
    /// every supported symbol to have accessibility text in every shipped
    /// locale.
    static func catalogIconName(_ icon: CatalogIcon, in bundle: Bundle = .main) -> String {
        let key = "catalogIcon.\(icon.rawValue)"
        let value = NSLocalizedString(key, bundle: bundle, comment: "")
        return value == key ? icon.rawValue : value
    }

    /// Looks up a server-error-style key (`error.<code>`) with fallback to
    /// `error.unknown`. Shared by view models and tests.
    static func text(in bundle: BundleProvider, code: String) -> String {
        let key = "error.\(code)"
        let value = NSLocalizedString(key, bundle: bundle.bundle, comment: "")
        return value == key ? NSLocalizedString("error.unknown", bundle: bundle.bundle, comment: "") : value
    }
}

/// Indirection over `Bundle` so tests can swap bundles for the localization
/// parity check.
struct BundleProvider {
    let bundle: Bundle
    static var `default`: BundleProvider { BundleProvider(bundle: .main) }
}
