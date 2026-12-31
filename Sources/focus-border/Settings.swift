import AppKit

@MainActor
enum Settings {
    static let defaults = UserDefaults.standard

    static func register() {
        defaults.register(defaults: ["enabled": true, "thickness": 4.0, "radius": 16.0])
    }
    static var enabled: Bool {
        get { defaults.bool(forKey: "enabled") }
        set { defaults.set(newValue, forKey: "enabled") }
    }
    static var thickness: CGFloat {
        get { defaults.double(forKey: "thickness") }
        set { defaults.set(Double(newValue), forKey: "thickness") }
    }
    /// Corner radius of the outlined window. macOS has no public API for this and it varies by app.
    static var radius: CGFloat {
        get { defaults.double(forKey: "radius") }
        set { defaults.set(Double(newValue), forKey: "radius") }
    }
    static let color = NSColor(srgbRed: 0.16, green: 0.86, blue: 0.35, alpha: 1)
    /// The menu bar icon's border while the border is off.
    static let offColor = NSColor(srgbRed: 0.08, green: 0.45, blue: 0.19, alpha: 1)
}
