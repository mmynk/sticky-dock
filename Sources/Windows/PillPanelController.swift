import AppKit
import SwiftUI

@MainActor
final class PillPanelController: NSWindowController {
    init(screen: NSScreen, noteStore: NoteStore) {
        let panel = NSPanel(
            contentRect: PillPanelController.frame(for: screen),
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false,
            screen: screen
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        panel.hasShadow = false
        panel.backgroundColor = .clear
        panel.isOpaque = false

        super.init(window: panel)

        let content = PillStackView(noteStore: noteStore) { noteID in
            NoteEditorWindowManager.shared.open(noteID: noteID, noteStore: noteStore)
        }
        panel.contentView = NSHostingView(rootView: content)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func showPill() {
        window?.orderFrontRegardless()
    }

    private static func frame(for screen: NSScreen) -> NSRect {
        let width: CGFloat = 220
        let height: CGFloat = 420
        let x = screen.frame.maxX - width
        let y = screen.frame.midY - height / 2
        return NSRect(x: x, y: y, width: width, height: height)
    }
}
