import AppKit

/// The menu bar icon: a window with the focus border around it, dark green while the border is off.
@MainActor
enum MenuBarIcon {
    static func image(enabled: Bool) -> NSImage {
        let border = enabled ? Settings.color : Settings.offColor
        // .textColor is resolved on each draw, so the window follows light and dark menu bars.
        let style = NSImage.SymbolConfiguration(pointSize: 11, weight: .regular)
            .applying(.init(paletteColors: [.textColor]))
        let window = NSImage(systemSymbolName: "macwindow", accessibilityDescription: nil)?
            .withSymbolConfiguration(style)

        // A square status item is 22 points wide and cuts off anything wider.
        // @Sendable because AppKit may draw an image on any thread.
        let image = NSImage(size: NSSize(width: 22, height: 18), flipped: false) { @Sendable rect in
            if let window {
                window.draw(in: NSRect(x: rect.midX - window.size.width / 2,
                                       y: rect.midY - window.size.height / 2,
                                       width: window.size.width, height: window.size.height))
            }
            let path = NSBezierPath(roundedRect: rect.insetBy(dx: 1, dy: 1), xRadius: 4.5, yRadius: 4.5)
            path.lineWidth = 2
            border.setStroke()
            path.stroke()
            return true
        }
        image.accessibilityDescription = "Focus Border"
        return image
    }
}
