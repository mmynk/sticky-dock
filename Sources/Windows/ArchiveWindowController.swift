import AppKit
import SwiftUI

@MainActor
final class ArchiveWindowController: NSWindowController {
    static let shared = ArchiveWindowController()

    private init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 360, height: 420),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Archived Notes"
        window.isReleasedWhenClosed = false
        window.center()

        super.init(window: window)

        let content = ArchiveView(noteStore: NoteStore.shared)
        window.contentView = NSHostingView(rootView: content)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func showAndFocus() {
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
