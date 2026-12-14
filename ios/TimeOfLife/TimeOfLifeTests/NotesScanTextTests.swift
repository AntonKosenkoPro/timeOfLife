import Testing
@testable import TimeOfLife

@Suite("Notes Scan Text")
struct NotesScanTextTests {
    @Test("scan button shows only when input is enabled and system can scan")
    func visibilityGate() {
        #expect(NotesEditorTextView.shouldShowScan(isInputDisabled: false, canPerformScan: true))
        #expect(!NotesEditorTextView.shouldShowScan(isInputDisabled: true, canPerformScan: true))
        #expect(!NotesEditorTextView.shouldShowScan(isInputDisabled: false, canPerformScan: false))
        #expect(!NotesEditorTextView.shouldShowScan(isInputDisabled: true, canPerformScan: false))
    }

    @Test("provisional marked text never publishes to the draft")
    func markedTextIsProvisional() {
        #expect(!NotesEditorTextView.shouldPublishText(hasMarkedText: true))
        #expect(NotesEditorTextView.shouldPublishText(hasMarkedText: false))
    }

    @Test("external text never overwrites an active scan composition")
    func externalTextRespectsComposition() {
        #expect(!NotesEditorTextView.shouldApplyExternalText(hasMarkedText: true, current: "a", incoming: "b"))
        #expect(!NotesEditorTextView.shouldApplyExternalText(hasMarkedText: false, current: "a", incoming: "a"))
        #expect(NotesEditorTextView.shouldApplyExternalText(hasMarkedText: false, current: "a", incoming: "b"))
    }
}
