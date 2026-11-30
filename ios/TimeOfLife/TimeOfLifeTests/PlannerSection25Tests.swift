import Testing
import Foundation
import SwiftUI
@testable import TimeOfLife

/// Day-planner §25: chat mechanics — end-append with scroll-into-view,
/// restacked entry cluster, discrete composer swipe-down, create-mode
/// sheet, Liquid Glass. Reverses the §8/§12/§24 prepend deliberately
/// (spec §25): new tasks allocate after the last row and expand in at
/// the end, focusing the composer or submitting scrolls to the bottom.
///
/// Failing-first shape per task: the order tests below went red the
/// moment `submit()` appended (§25.2); the swipe-tick harness pins the
/// discrete resign (§25.3); create-mode parity pins the unified form's
/// gate minus delete (§25.4). Glass (§25.5) is view-chrome: the
/// `#available(iOS 26, *)` branches compile for the iOS 18 target
/// (the build is the gate test) and both appearances fall back to the
/// existing Theme chrome (verified on device, both appearances).
@MainActor
@Suite("Planner section 25 (chat mechanics: end-append, restack, swipe-down, create, glass)", .serialized)
struct PlannerSection25Tests {
    // MARK: - End-append + scroll target (25.2)

    @Test("submit appends after the last row and scrolls it into view")
    func submitAppendsAtEnd() async throws {
        let (vm, store, _) = await makeContext()
        await vm.loadIfNeeded()
        #expect(vm.scrollToTaskID == nil, "no scroll target before any submit")
        vm.draft = "First"
        await vm.submit()
        vm.draft = "Second"
        await vm.submit()
        #expect(vm.snapshot.tasks.map(\.name) == ["First", "Second"])
        // The scroll target is the newest row's id (the list consumes it
        // through `ScrollViewReader`, scrolling it into view above the
        // keyboard).
        let newest = try #require(vm.snapshot.tasks.last)
        #expect(newest.name == "Second")
        #expect(vm.scrollToTaskID == newest.id)
        #expect(try await store.plannerTasks().map(\.name) == ["First", "Second"])
    }

    @Test("create-mode save appends at the end and scrolls into view")
    func createSheetAppendsAtEnd() async throws {
        let (vm, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        vm.beginCreate()
        vm.sheetName = "B"
        #expect(await vm.saveSheet())
        #expect(vm.snapshot.tasks.map(\.name) == ["A", "B"])
        #expect(vm.scrollToTaskID == vm.snapshot.tasks.last?.id)
    }

    // MARK: - Create mode (25.4)

    @Test("beginCreate opens a blank form with no delete and a closed edit")
    func beginCreateBlankForm() async throws {
        let (vm, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.beginCreate()
        #expect(vm.isCreatingTask)
        #expect(vm.editingTask == nil)
        #expect(vm.sheetName.isEmpty)
        #expect(vm.sheetCategoryIDs.isEmpty)
        #expect(vm.sheetNotes.isEmpty)
        #expect(vm.isSheetSaveEnabled == false, "blank name disables save")
    }

    @Test("create and edit are mutually exclusive")
    func createEditMutualExclusion() async throws {
        let (vm, _, _) = await makeContext()
        await vm.loadIfNeeded()
        vm.draft = "A"
        await vm.submit()
        let task = try #require(vm.snapshot.tasks.first)
        vm.beginCreate()
        vm.beginEdit(task)
        #expect(vm.isCreatingTask == false, "beginEdit closes create mode")
        #expect(vm.editingTask?.id == task.id)
        vm.beginCreate()
        #expect(vm.isCreatingTask)
        #expect(vm.editingTask == nil, "beginCreate closes the edit")
    }

    @Test("create-mode save validates like the unified form")
    func createSheetValidationParity() async throws {
        let (vm, store, _) = await makeContext()
        await vm.loadIfNeeded()
        let before = try await store.outboxRowCount()
        vm.beginCreate()
        // Empty name: gate closed, save refuses, sheet stays open.
        vm.sheetName = "   "
        #expect(vm.isSheetSaveEnabled == false)
        #expect(await vm.saveSheet() == false)
        #expect(vm.isCreatingTask, "failed create keeps the sheet open")
        #expect(try await store.outboxRowCount() == before)
        // Over-limit notes: same refusal.
        vm.sheetName = "B"
        vm.sheetNotes = String(repeating: "я", count: 2001)
        #expect(vm.isSheetSaveEnabled == false)
        #expect(await vm.saveSheet() == false)
        #expect(vm.isCreatingTask)
        // Valid form saves and closes.
        vm.sheetNotes = ""
        #expect(vm.isSheetSaveEnabled)
        #expect(await vm.saveSheet())
        #expect(vm.isCreatingTask == false, "successful create closes the sheet")
        #expect(vm.snapshot.tasks.map(\.name) == ["B"])
    }

    @Test("create carries categories and notes without a delete path")
    func createSheetCarriesSetAndNotes() async throws {
        let (vm, store, recorded) = await makeContext(categories: [("c1", "Work")])
        await vm.loadIfNeeded()
        vm.beginCreate()
        vm.sheetName = "B"
        vm.sheetCategoryIDs = ["c1"]
        vm.sheetNotes = "chapter 9"
        #expect(await vm.saveSheet())
        let created = try #require(vm.snapshot.tasks.first)
        #expect(created.categoryIDs == ["c1"])
        #expect(created.notes == "chapter 9")
        // Two field intents: create carries name + set, notes rides its
        // own intent (no wire-shape change — the create payload has no
        // notes leg).
        let intents = try await store.outboxRows().compactMap { row -> String? in
            guard let payload = row.payload?.data(using: .utf8) else { return nil }
            return try? JSONDecoder().decode(PlannerOperationPayload.self, from: payload).intent
        }
        #expect(intents.sorted() == [PlannerIntent.create.rawValue, PlannerIntent.notes.rawValue])
        // No linked run can exist for a task that did not exist: the
        // running-task delete path is unreachable in create mode, and no
        // haptic fires on the sheet path (composer submits own the
        // success haptic).
        #expect(vm.isEditingRunningTask == false)
        #expect(await vm.attemptDeleteEditingTask() == false)
        #expect(recorded.events.isEmpty)
    }

    @Test("beginCreate seeds the sheet from the draft and staged set")
    func beginCreateSeedsDraftAndStagedSet() async throws {
        let (vm, store, _) = await makeContext(categories: [("c1", "Work"), ("c2", "Gym")])
        await vm.loadIfNeeded()
        let outboxBefore = try await store.outboxRowCount()
        // Plain typed input: name only, no submit, draft intact.
        vm.draft = "Read"
        vm.beginCreate()
        #expect(vm.isCreatingTask)
        #expect(vm.sheetName == "Read")
        #expect(vm.sheetCategoryIDs.isEmpty)
        #expect(vm.sheetNotes.isEmpty)
        #expect(vm.isSheetSaveEnabled)
        #expect(vm.snapshot.tasks.isEmpty)
        #expect(try await store.outboxRowCount() == outboxBefore)
        vm.cancelEdit()
        #expect(vm.draft == "Read", "cancel keeps the inline draft")
        // Edited after selection: edited name plus the staged ordered set.
        vm.fillFromChip(RecentEntry(activityText: "Gym", categoryIDs: ["c1", "c2"], startedAt: Date()))
        vm.draft = "Gym hard"
        vm.beginCreate()
        #expect(vm.sheetName == "Gym hard")
        #expect(vm.sheetCategoryIDs == ["c1", "c2"])
        #expect(vm.sheetNotes.isEmpty)
        #expect(await vm.saveSheet())
        let created = try #require(vm.snapshot.tasks.first)
        #expect(created.name == "Gym hard")
        #expect(created.categoryIDs == ["c1", "c2"])
        #expect(vm.draft.isEmpty, "a successful create consumes the draft")
    }

    // MARK: - Swipe-down verdict (25.3)

    @Test("a downward drag verdict dismisses while other drags do not")
    func swipeDownVerdictResignsAndSticks() {
        // Pure verdict (the `shouldResignOnReturn` precedent): the field
        // feeds live touch coordinates; only a dominantly downward drag
        // past touch slop counts as a dismiss. The Hold swipe test drives
        // the real touch path end to end.
        #expect(PlannerComposerField.isDownwardDismissDrag(from: .zero, to: CGPoint(x: 0, y: 100)))
        #expect(PlannerComposerField.isDownwardDismissDrag(from: .zero, to: CGPoint(x: 10, y: 100)))
        #expect(!PlannerComposerField.isDownwardDismissDrag(from: .zero, to: CGPoint(x: 0, y: 10)))
        #expect(!PlannerComposerField.isDownwardDismissDrag(from: .zero, to: CGPoint(x: 0, y: -100)))
        #expect(!PlannerComposerField.isDownwardDismissDrag(from: .zero, to: CGPoint(x: 100, y: 0)))
        #expect(!PlannerComposerField.isDownwardDismissDrag(from: .zero, to: CGPoint(x: 40, y: 30)))
    }

    // MARK: - Refocus after genuine resign (25.1/25.3)

    @Test("the user can refocus after an empty-Return dismiss")
    func refocusAfterEmptyReturnReacquires() async throws {
        let ctx = try await makeHostedPlanner()
        #expect(ctx.field.isFirstResponder, "composer must hold focus")
        // Record the echo continuously from here: begin/end notifications
        // deliver synchronously on resign/focus, so the log reads ground
        // truth at each assert below.
        let echo = EchoRecorder()
        let center = NotificationCenter.default
        let tokens = [
            center.addObserver(forName: UITextField.textDidBeginEditingNotification, object: ctx.field, queue: nil) { _ in echo.append(true) },
            center.addObserver(forName: UITextField.textDidEndEditingNotification, object: ctx.field, queue: nil) { _ in echo.append(false) },
        ]
        defer { tokens.forEach { NotificationCenter.default.removeObserver($0) } }
        // Real empty-Return dispatch: explicit resign, no submit.
        let verdict = ctx.field.delegate?.textFieldShouldReturn?(ctx.field) ?? true
        #expect(verdict == false, "empty-draft Return resigns explicitly (handled, no default)")
        _ = ctx.field.resignFirstResponder()
        try? await Task.sleep(nanoseconds: 200_000_000)
        #expect(!ctx.field.isFirstResponder, "empty Return must resign")
        #expect(echo.last == false, "the end-echo must report not-focused")
        // The user taps back: a genuine begin must re-acquire (the end-echo
        // gate unlatches ONLY on real focus — this is the "until the user
        // refocuses" half of the contract).
        #expect(ctx.field.becomeFirstResponder(), "user refocus must re-acquire first responder")
        try? await Task.sleep(nanoseconds: 200_000_000)
        #expect(ctx.field.isFirstResponder, "composer must hold focus after refocus")
        #expect(echo.last == true, "the begin-echo must report focused")
    }

    // MARK: - Structural pins (SwiftUI rendering is not unit-testable)

    @Test("the list scrolls by id through a ScrollViewReader")
    func listScrollsByID() throws {
        let source = try featureSource(named: "PlannerView.swift")
        #expect(source.contains("ScrollViewReader"), "the list needs a scroll proxy (§25.2)")
        #expect(source.contains("vm.scrollToTaskID"), "the list must consume the scroll target (§25.2)")
        #expect(source.contains(".scrollTo("), "the proxy must scroll to the new/bottom row (§25.2)")
        #expect(source.contains("keyboardDidShowNotification"), "the focus scroll re-fires after the keyboard animation commits — the settle alone races slow presentations (§25.6)")
        #expect(source.contains(".id(task.id)"), "rows need explicit identity for scrollTo (§25.2)")
    }

    @Test("the composer swipe-down path is discrete and VoiceOver-safe")
    func composerSwipeDownWiring() throws {
        let field = try featureSource(named: "PlannerComposerField.swift")
        #expect(field.contains("isDownwardDismissDrag"), "the verdict helper must own the downward-drag rule")
        #expect(field.contains("onDownwardDrag"), "the field must surface downward drags without a recognizer")
        #expect(field.contains("isVoiceOverRunning"), "the swipe must stand down under VoiceOver")
        #expect(!field.contains("UIPanGestureRecognizer"), "no recognizer arbitration on the composer")
        #expect(!field.contains("UIGestureRecognizerDelegate"), "no recognizer delegate on the composer")
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(!row.contains("DragGesture"), "no SwiftUI drag on the composer")
    }

    @Test("the entry cluster carries the create affordance and glass")
    func entryClusterChrome() throws {
        let row = try featureSource(named: "PlannerComposerRow.swift")
        #expect(row.contains("PlannerCreateButton"), "the create button lives left of the composer (§25.4)")
        #expect(row.contains("plannerGlass"), "the composer card takes the glass surface (§25.5)")
        let view = try featureSource(named: "PlannerView.swift")
        #expect(view.contains("PlannerChipGlass"), "chips take the glass surface (§25.5)")
        #expect(!row.contains("accessibilityHidden"), "the decorative plus is gone — the create button is the only plus (§17.5 superseded)")
    }

    // MARK: - Helpers

    /// A haptic recorder standing in for the generators (day-planner 17.3
    /// precedent).
    private final class HapticRecorder {
        var events: [PlannerHaptic] = []
    }

    private func makeContext(
        categories: [(id: String, name: String)] = []
    ) async -> (vm: PlannerViewModel, store: LocalStore, recorded: HapticRecorder) {
        // swiftlint:disable:next force_try
        let store = try! LocalStore(url: temporaryStoreURL())
        for (id, name) in categories {
            _ = try? await store.createCategory(Category(id: id, name: name, icon: CatalogIcon.tag.rawValue))
        }
        let recorded = HapticRecorder()
        let vm = PlannerViewModel(
            store: store,
            undoBuffer: UndoBufferStore(store: store),
            timer: TimerService(store: store)
        ) { recorded.events.append($0) }
        return (vm, store, recorded)
    }

    private func temporaryStoreURL() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent(LocalStore.databaseFileName(userID: "planner-s25"))
    }
    /// Reads a view source file for the structural tripwires (the §18
    /// precedent): resolved from this file's own path, so a move of any
    /// file fails loudly instead of passing vacuously.
    private func featureSource(named file: String) throws -> String {
        let testsDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let url = testsDir
            .deletingLastPathComponent()
            .appendingPathComponent("TimeOfLife/Features/Planner/Views/\(file)")
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// A hosted composer: the REAL `PlannerView` in a key window, field
    /// focused, so dispatch and mounting run the true paths (the §18
    /// `makeHostedPlanner` precedent). Echo state below comes from UIKit
    /// notifications instead of an editing mirror.
    private func makeHostedPlanner() async throws -> HostedPlanner {
        let (vm, store, _) = await makeContext()
        for window in Self.retiredWindows { window.isHidden = true }
        let sync = SyncController(
            store: store,
            remote: MockCatalogRepository(),
            connectivity: MockConnectivity(connected: true)
        ) { "u1" }
        await vm.loadIfNeeded()
        let host = UIHostingController(rootView: PlannerView(vm: vm).environmentObject(sync))
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        let field = try #require(
            await composerField(in: host.view),
            "composer UITextField never materialized"
        )
        try? await Task.sleep(nanoseconds: 300_000_000)
        #expect(field.becomeFirstResponder())
        try? await Task.sleep(nanoseconds: 100_000_000)
        #expect(field.isFirstResponder, "composer must hold focus")
        Self.retiredWindows.append(window)
        return HostedPlanner(vm: vm, field: field, window: window, host: host)
    }

    /// Windows retired by earlier hosted tests, hidden before a new host
    /// goes key (pool-drain timing outlives the context; the §18 precedent).
    private static var retiredWindows: [UIWindow] = []

    /// Lock-guarded echo log (the 7.1 EventCounter precedent: `NSLock`
    /// + `@unchecked Sendable` stays warning-free under complete checking).
    private final class EchoRecorder: @unchecked Sendable {
        private let lock = NSLock()
        private var logged: [Bool] = []
        func append(_ value: Bool) {
            lock.lock()
            logged.append(value)
            lock.unlock()
        }
        var last: Bool? {
            lock.lock()
            defer { lock.unlock() }
            return logged.last
        }
    }

    /// Polls the hosted hierarchy for the composer `UITextField` (day-planner
    /// 7.1 probe precedent): SwiftUI materializes it asynchronously after
    /// the window goes key.
    private func composerField(in root: UIView) async -> UITextField? {
        let deadline = Date().addingTimeInterval(5)
        while Date() < deadline {
            if let found = findComposerField(in: root) { return found }
            try? await Task.sleep(nanoseconds: 50_000_000)
            root.setNeedsLayout()
            root.layoutIfNeeded()
        }
        return nil
    }

    private func findComposerField(in view: UIView) -> UITextField? {
        if let field = view as? UITextField,
           field.accessibilityIdentifier == "PlannerComposerField" {
            return field
        }
        for subview in view.subviews {
            if let found = findComposerField(in: subview) { return found }
        }
        return nil
    }
}

/// Hosted composer keeping its window alive for the test's duration.
private struct HostedPlanner {
    var vm: PlannerViewModel
    var field: UITextField
    var window: UIWindow
    var host: UIViewController
}
