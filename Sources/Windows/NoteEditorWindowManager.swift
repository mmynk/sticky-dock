import Foundation

@MainActor
final class NoteEditorWindowManager {
    static let shared = NoteEditorWindowManager()

    private var openControllers: [UUID: NoteEditorPanelController] = [:]

    private init() {}

    func open(noteID: UUID, noteStore: NoteStore) {
        if let existing = openControllers[noteID] {
            existing.showAndFocus()
            return
        }
        let controller = NoteEditorPanelController(noteID: noteID, noteStore: noteStore) { [weak self] in
            self?.openControllers.removeValue(forKey: noteID)
        }
        openControllers[noteID] = controller
        controller.showAndFocus()
    }
}
