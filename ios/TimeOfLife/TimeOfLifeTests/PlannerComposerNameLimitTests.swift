import Testing
import Foundation
@testable import TimeOfLife

/// Planner follow-ups: an overlong composer draft surfaces a persistent
/// inline error (Return, Add action, and create button share it) instead of
/// failing silently; blank stays the error-free dismiss path; the
/// blocked-Start copy is short enough for compact rows. The editor's Save
/// stays a disabled gate for overlong names with drafts intact (no new
/// editor logic — the picker shows no length correction, so the
/// composer-seeded overlong draft is caught at the composer instead).
@MainActor
@Suite("Planner composer name limit + short blocked copy", .serialized)
struct PlannerComposerNameLimitTests {
    // MARK: - Overlong submit (Return and Add share vm.submit)

    @Test("an overlong submit sets the inline error and keeps the draft")
    func overlongSubmitShowsInlineError() async throws {
        let (vm, _, _, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = String(repeating: "a", count: ActivityName.maxLength + 1)
        await vm.submit()
        #expect(vm.snapshot.tasks.isEmpty, "overlong must not append")
        #expect(vm.draft.count == ActivityName.maxLength + 1, "draft kept")
        // Pinned through the explicit `en` bundle (the §19 `enString`
        // precedent): building the expectation from `L10n` in the
        // test-runner locale is identical-by-construction with the
        // production formatting, so a copy regression would stay green.
        #expect(vm.composerError == String(
            format: try enString(for: "planner.nameTooLong"),
            locale: Locale(identifier: "en"),
            ActivityName.maxLength
        ))
        #expect(recorded.events == [.reject])
        #expect(vm.scrollToTaskID == nil, "no reveal for an invalid submit")
    }

    @Test("blank submit stays silent and error-free (the dismiss path)")
    func blankSubmitStaysSilent() async throws {
        let (vm, _, _, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "   "
        await vm.submit()
        #expect(vm.snapshot.tasks.isEmpty)
        #expect(vm.draft == "   ", "draft kept")
        #expect(vm.composerError == nil, "blank is a dismiss, never a rejection")
        #expect(recorded.events.isEmpty, "blank plays no haptic")
    }

    @Test("boundary: maxLength submits, maxLength+1 errors")
    func nameLengthBoundary() async throws {
        let (vm, _, _, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = String(repeating: "b", count: ActivityName.maxLength)
        await vm.submit()
        #expect(vm.snapshot.tasks.map(\.name) == [String(repeating: "b", count: ActivityName.maxLength)])
        #expect(vm.draft.isEmpty, "valid submit consumes the draft")
        #expect(vm.composerError == nil)
        #expect(recorded.events == [.success])
        vm.draft = String(repeating: "c", count: ActivityName.maxLength + 1)
        await vm.submit()
        #expect(vm.snapshot.tasks.count == 1, "overlong appends nothing")
        #expect(vm.composerError != nil)
        #expect(recorded.events == [.success, .reject])
    }

    @Test("the error clears the moment the draft stops being too long")
    func errorClearsWhenDraftShortens() async throws {
        let (vm, _, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = String(repeating: "a", count: ActivityName.maxLength + 1)
        await vm.submit()
        #expect(vm.composerError != nil)
        // Shortening below the limit clears it (persistent validation —
        // no 5s timer hides feedback while the draft is still invalid).
        vm.draft = "short enough"
        #expect(vm.composerError == nil)
        vm.draft = String(repeating: "a", count: ActivityName.maxLength + 1)
        await vm.submit()
        #expect(vm.composerError != nil)
        // Clearing the draft clears it too (blank is not an error).
        vm.draft = ""
        #expect(vm.composerError == nil)
    }

    @Test("Return dispatch never resigns for overlong (keyboard stays)")
    func overlongReturnKeepsKeyboard() {
        #expect(
            PlannerComposerField.shouldResignOnReturn(
                text: String(repeating: "a", count: ActivityName.maxLength + 1)
            ) == false,
            "overlong runs the submit path — the field declines the resign"
        )
        #expect(
            PlannerComposerField.shouldResignOnReturn(text: "   ") == true,
            "blank keeps the sole dismiss path"
        )
    }

    // MARK: - Composer-seeded create path

    @Test("create with an overlong draft shows the error and opens nothing")
    func overlongCreateShowsError() async throws {
        let (vm, _, _, recorded) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = String(repeating: "a", count: ActivityName.maxLength + 1)
        vm.beginCreate()
        #expect(vm.isCreatingTask == false, "no sheet with a silently-gated Save")
        #expect(vm.composerError != nil)
        #expect(recorded.events == [.reject])
        #expect(vm.draft.count == ActivityName.maxLength + 1, "draft kept")
    }

    // MARK: - Editor gates (no new editor logic)

    @Test("editor Save gates overlong names with drafts intact")
    func editorGatesOverlongNames() async throws {
        let (vm, _, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "Valid"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        // Edit mode: Save disables and the save round-trip refuses with
        // the sheet open and drafts intact.
        vm.beginEdit(task)
        vm.sheetName = String(repeating: "a", count: ActivityName.maxLength + 1)
        #expect(vm.isSheetSaveEnabled == false)
        #expect(await vm.saveSheet() == false)
        #expect(vm.editingTask?.id == task.id, "sheet stays open")
        #expect(vm.sheetName.count == ActivityName.maxLength + 1, "draft intact")
        // Create mode: same gate (the sheet's Save never writes invalid).
        vm.cancelEdit()
        vm.draft = "Valid"
        vm.beginCreate()
        vm.sheetName = String(repeating: "a", count: ActivityName.maxLength + 1)
        #expect(vm.isSheetSaveEnabled == false)
        #expect(await vm.saveSheet() == false)
        #expect(vm.isCreatingTask == true, "sheet stays open")
    }

    // MARK: - Helpers

    /// A haptic recorder standing in for the generators (day-planner 17.3
    /// precedent): the injected `playHaptic` seam appends here instead of
    /// firing.
    private final class HapticRecorder {
        var events: [PlannerHaptic] = []
    }

    private func makeContext() async -> (
        vm: PlannerViewModel, store: LocalStore, undoBuffer: UndoBufferStore, recorded: HapticRecorder
    ) {
        // swiftlint:disable:next force_try
        let store = try! LocalStore(url: temporaryStoreURL())
        let undoBuffer = UndoBufferStore(store: store)
        let recorded = HapticRecorder()
        let vm = PlannerViewModel(
            store: store,
            undoBuffer: undoBuffer,
            timer: TimerService(store: store)
        ) { recorded.events.append($0) }
        return (vm, store, undoBuffer, recorded)
    }

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "planner-namelimit"))
    }

    /// Resolves a key through the explicit `en` bundle (the §19
    /// `enString` precedent): exact-copy assertions that hold in any
    /// test-runner locale.
    private func enString(for key: String) throws -> String {
        let path = try #require(
            Bundle.main.path(forResource: "en", ofType: "lproj"),
            "en.lproj missing in main bundle"
        )
        let bundle = try #require(Bundle(path: path))
        return NSLocalizedString(key, bundle: bundle, comment: "")
    }

}
