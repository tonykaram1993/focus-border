import AppKit
import ServiceManagement

// `focus-border --start-at-login on|off` changes the login setting and exits, without the menu.
if let i = CommandLine.arguments.firstIndex(of: "--start-at-login") {
    let service = SMAppService.mainApp
    do {
        switch CommandLine.arguments.dropFirst(i + 1).first {
        case "on": try service.register()
        case "off": try service.unregister()
        default:
            print("usage: focus-border --start-at-login on|off")
            exit(2)
        }
    } catch {
        print("Could not change Start at Login: \(error.localizedDescription)")
        exit(1)
    }
    switch service.status {
    case .enabled: print("Start at Login is on")
    case .requiresApproval: print("Allow Focus Border in System Settings > General > Login Items")
    default: print("Start at Login is off")
    }
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)  // menu bar only, no Dock icon
app.run()
