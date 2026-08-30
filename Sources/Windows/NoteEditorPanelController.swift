import AppKit
import SwiftUI

@MainActor
final class NoteEditorPanelController: NSWindowController, NSWindowDelegate {
    private let onClose: () -> Void

    init(noteID: UUID, noteStore: NoteStore, onClose: @escaping () -> Void) {
        self.onClose = onClose

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 360),
            styleMask: [.titled, .closable, .resizable, .nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isMovableByWindowBackground = true
        panel.center()

        super.init(window: panel)
        panel.delegate = self

        let content = NoteEditorView(
            noteID: noteID,
            noteStore: noteStore,
            onClose: { [weak self] in self?.close() }
        )
        panel.contentView = NSHostingView(rootView: content)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func showAndFocus() {
        window?.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        onClose()
    }
}
