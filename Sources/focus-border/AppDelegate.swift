import AppKit
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let border = BorderWindow()
    private var statusItem: NSStatusItem!
    private var timer: Timer?
    private var current: FocusedWindow?
    private var fastUntil = Date.distantPast

    func applicationDidFinishLaunching(_ notification: Notification) {
        Settings.register()

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "macwindow",
                                           accessibilityDescription: "Focus Border")
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        let center = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didActivateApplicationNotification,
                     NSWorkspace.activeSpaceDidChangeNotification,
                     NSWorkspace.didHideApplicationNotification] {
            center.addObserver(self, selector: #selector(wake), name: name, object: nil)
        }
        // Clicks and drags usually mean focus or position is about to change.
        NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .leftMouseDragged, .leftMouseUp]) {
            [weak self] _ in MainActor.assumeIsolated { self?.wake() }
        }
        wake()
    }

    /// Checks now, then at 60 Hz until things have been still for a moment.
    @objc private func wake() {
        let wasFast = fastUntil > Date()
        fastUntil = Date().addingTimeInterval(0.5)
        if !wasFast { tick() }
    }

    private func tick() {
        timer?.invalidate()
        timer = nil
        guard Settings.enabled else {
            current = nil
            border.orderOut(nil)
            return
        }

        let found = FocusedWindow.find(borderID: border.windowNumber)
        if found?.window != current {
            current = found?.window
            fastUntil = Date().addingTimeInterval(0.5)
            if let current { border.outline(current.frame) } else { border.orderOut(nil) }
        }
        if let found, !found.borderIsInFront {
            border.order(.above, relativeTo: found.window.id)
        }

        let interval = fastUntil > Date() ? 1.0 / 60 : 1.0 / 8
        let next = Timer(timeInterval: interval, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        next.tolerance = interval / 10
        RunLoop.main.add(next, forMode: .common)
        timer = next
    }

    private func redraw() {
        current = nil
        fastUntil = .distantPast
        wake()
    }

    // MARK: Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        add("Show Border", to: menu, #selector(toggleEnabled), on: Settings.enabled)
        menu.addItem(.separator())
        addChoices("Thickness", to: menu, #selector(setThickness(_:)), current: Settings.thickness,
                   [("Thin", 2), ("Medium", 4), ("Thick", 6), ("Extra thick", 10)])
        addChoices("Corners", to: menu, #selector(setRadius(_:)), current: Settings.radius,
                   [("Square", 0), ("Slightly rounded", 10), ("Rounded", 16), ("Very rounded", 26)])
        menu.addItem(.separator())
        add("Start at Login", to: menu, #selector(toggleLogin), on: SMAppService.mainApp.status == .enabled)
        menu.addItem(withTitle: "Quit Focus Border", action: #selector(NSApplication.terminate(_:)),
                     keyEquivalent: "q")
    }

    private func add(_ title: String, to menu: NSMenu, _ action: Selector, on: Bool, value: Double? = nil) {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        item.state = on ? .on : .off
        item.representedObject = value
        menu.addItem(item)
    }

    private func addChoices(_ title: String, to menu: NSMenu, _ action: Selector, current: CGFloat,
                            _ choices: [(String, Double)]) {
        let submenu = NSMenu()
        for (name, value) in choices {
            add(name, to: submenu, action, on: value == Double(current), value: value)
        }
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.submenu = submenu
        menu.addItem(item)
    }

    @objc private func toggleEnabled() { Settings.enabled.toggle(); redraw() }
    @objc private func setThickness(_ item: NSMenuItem) {
        Settings.thickness = item.representedObject as? Double ?? 4
        redraw()
    }
    @objc private func setRadius(_ item: NSMenuItem) {
        Settings.radius = item.representedObject as? Double ?? 16
        redraw()
    }
    @objc private func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSApp.activate()
            NSAlert(error: error).runModal()
        }
    }
}
