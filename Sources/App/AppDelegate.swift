import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var pillControllers: [PillPanelController] = []
    private let noteStore = NoteStore.shared
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setUpStatusItem()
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

    private func setUpStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "note.text", accessibilityDescription: "StickyDock")

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Archived Notes…", action: #selector(showArchive), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit StickyDock", action: #selector(quit), keyEquivalent: "q"))
        item.menu = menu

        statusItem = item
    }

    @objc private func showArchive() {
        ArchiveWindowController.shared.showAndFocus()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
