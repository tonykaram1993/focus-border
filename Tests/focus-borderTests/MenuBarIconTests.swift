import AppKit
import Testing
@testable import focus_border

@MainActor
private func draw(enabled: Bool, _ appearance: NSAppearance.Name) throws -> NSBitmapImageRep {
    let image = MenuBarIcon.image(enabled: enabled)
    let bitmap = try #require(NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: Int(image.size.width) * 2, pixelsHigh: Int(image.size.height) * 2,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0))
    bitmap.size = image.size
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    try #require(NSAppearance(named: appearance)).performAsCurrentDrawingAppearance {
        image.draw(in: NSRect(origin: .zero, size: image.size))
    }
    return bitmap
}

/// The most opaque pixel on the middle row, inside the border: the window's side.
private func windowPixel(_ bitmap: NSBitmapImageRep) -> NSColor? {
    let y = bitmap.pixelsHigh / 2
    return (6..<(bitmap.pixelsWide / 2)).compactMap { bitmap.colorAt(x: $0, y: y) }
        .max { $0.alphaComponent < $1.alphaComponent }
}

@MainActor @Test(arguments: [true, false])
func iconBorderShowsWhetherTheBorderIsOn(enabled: Bool) throws {
    let bitmap = try draw(enabled: enabled, .darkAqua)
    let pixel = try #require(bitmap.colorAt(x: 2, y: bitmap.pixelsHigh / 2))
    let expected = enabled ? Settings.color : Settings.offColor
    #expect(abs(pixel.redComponent - expected.redComponent) < 0.02)
    #expect(abs(pixel.greenComponent - expected.greenComponent) < 0.02)
    #expect(abs(pixel.blueComponent - expected.blueComponent) < 0.02)
}

@MainActor @Test func iconFitsASquareStatusItem() {
    let size = MenuBarIcon.image(enabled: true).size
    #expect(size.width <= NSStatusBar.system.thickness)
    #expect(size.height <= NSStatusBar.system.thickness)
}

@MainActor @Test func iconWindowFollowsLightAndDarkMenuBars() throws {
    let dark = try #require(windowPixel(draw(enabled: true, .darkAqua)))
    let light = try #require(windowPixel(draw(enabled: true, .aqua)))
    #expect(dark.redComponent > 0.9 && dark.alphaComponent > 0.9)
    #expect(light.redComponent < 0.1 && light.alphaComponent > 0.9)
}
