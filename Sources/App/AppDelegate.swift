import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var pillControllers: [PillPanelController] = []
    private let noteStore = NoteStore.shared

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        rebuildPillPanels()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    @objc private func screensChanged() {
        rebuildPillPanels()
    }

    private func rebuildPillPanels() {
        pillControllers.forEach { $0.close() }
        pillControllers = NSScreen.screens.map { PillPanelController(screen: $0, noteStore: noteStore) }
        pillControllers.forEach { $0.showPill() }
    }
}
