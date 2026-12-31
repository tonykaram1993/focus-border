import AppKit

/// A transparent, click-through window that holds only the outline.
final class BorderWindow: NSWindow {
    private let border = CALayer()

    init() {
        super.init(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        isReleasedWhenClosed = false
        animationBehavior = .none
        // .transient hides it in Mission Control; .fullScreenAuxiliary allows full-screen spaces.
        collectionBehavior = [.canJoinAllSpaces, .transient, .ignoresCycle, .fullScreenAuxiliary]

        let view = NSView()
        view.wantsLayer = true
        contentView = view
        border.cornerCurve = .continuous
        view.layer?.addSublayer(border)
    }

    /// Outlines `target` (AppKit coordinates). The stroke sits just outside the window edge.
    func outline(_ target: NSRect) {
        let t = Settings.thickness
        let overlap: CGFloat = 1  // covers the hairline gap at the window edge
        setFrame(target.insetBy(dx: overlap - t, dy: overlap - t), display: false)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        border.frame = NSRect(origin: .zero, size: frame.size)
        border.borderWidth = t
        border.borderColor = Settings.color.cgColor
        border.cornerRadius = Settings.radius > 0 ? Settings.radius + t - overlap : 0
        CATransaction.commit()
    }
}
