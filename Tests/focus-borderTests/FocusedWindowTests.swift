import AppKit
import Testing
@testable import focus_border

private func window(_ id: Int, pid: pid_t, layer: Int = 0, alpha: Double = 1,
                    _ rect: CGRect = CGRect(x: 10, y: 40, width: 800, height: 600)) -> [String: Any] {
    [kCGWindowNumber as String: id, kCGWindowOwnerPID as String: pid,
     kCGWindowLayer as String: layer, kCGWindowAlpha as String: alpha,
     kCGWindowBounds as String: rect.dictionaryRepresentation]
}

private let screen = CGRect(x: 0, y: 0, width: 1600, height: 1000)

private func pick(_ list: [[String: Any]],
                  screens: [NSRect] = [screen]) -> (window: FocusedWindow, borderIsInFront: Bool)? {
    FocusedWindow.pick(from: list, pid: 1, borderID: 99, primaryHeight: 1000, screens: screens)
}

@Test func picksTheFrontWindowOfTheFocusedApp() {
    let found = pick([window(5, pid: 2), window(6, pid: 1), window(7, pid: 1)])
    #expect(found?.window.id == 6)
    #expect(found?.borderIsInFront == false)
}

@Test func flipsToAppKitCoordinates() {
    #expect(pick([window(6, pid: 1)])?.window.frame == NSRect(x: 10, y: 360, width: 800, height: 600))
}

@Test func skipsPanelsInvisibleAndTinyWindows() {
    let found = pick([window(3, pid: 1, layer: 25), window(4, pid: 1, alpha: 0),
                      window(5, pid: 1, CGRect(x: 0, y: 0, width: 40, height: 20)), window(6, pid: 1)])
    #expect(found?.window.id == 6)
}

@Test func knowsWhenTheBorderIsDirectlyInFront() {
    #expect(pick([window(99, pid: 3), window(6, pid: 1)])?.borderIsInFront == true)
    #expect(pick([window(99, pid: 3), window(5, pid: 2), window(6, pid: 1)])?.borderIsInFront == false)
}

@Test func findsNothingWhenTheAppHasNoWindows() {
    #expect(pick([window(5, pid: 2)]) == nil)
}

@Test func findsNothingInFullScreen() {
    #expect(pick([window(6, pid: 1, screen)]) == nil)
}

@Test func findsNothingWhenAToolbarOrDialogIsInFrontOfAFullScreenWindow() {
    let toolbar = window(5, pid: 1, CGRect(x: 0, y: 0, width: 1600, height: 90))
    #expect(pick([toolbar, window(6, pid: 1, screen)]) == nil)
    #expect(pick([window(5, pid: 1), window(6, pid: 1, screen)]) == nil)
}

@Test func skipsWindowsOffEveryDisplay() {
    let above = window(5, pid: 1, CGRect(x: 0, y: -90, width: 1600, height: 90))
    #expect(pick([above, window(6, pid: 1)])?.window.id == 6)
    #expect(pick([above, window(6, pid: 1, screen)]) == nil)
}

@Test func ignoresAnotherAppsFullScreenWindow() {
    #expect(pick([window(6, pid: 1), window(7, pid: 2, screen)])?.window.id == 6)
}

@Test func keepsMaximizedWindowsBelowTheMenuBar() {
    #expect(pick([window(6, pid: 1, CGRect(x: 0, y: 30, width: 1600, height: 970))])?.window.id == 6)
}

@Test func keepsSplitViewWindows() {
    let left = window(6, pid: 1, CGRect(x: 0, y: 0, width: 795, height: 1000))
    let right = window(7, pid: 2, CGRect(x: 805, y: 0, width: 795, height: 1000))
    #expect(pick([left, right])?.window.id == 6)
}

@Test func checksEachDisplaySeparately() {
    // A second display to the right, level with the top of the main one and 200 points shorter.
    let screens = [screen, NSRect(x: 1600, y: 200, width: 1280, height: 800)]
    let fullScreen = window(7, pid: 1, CGRect(x: 1600, y: 0, width: 1280, height: 800))
    #expect(pick([fullScreen], screens: screens) == nil)
    #expect(pick([window(6, pid: 1), fullScreen], screens: screens)?.window.id == 6)
    let overhanging = window(6, pid: 1, CGRect(x: 900, y: 40, width: 800, height: 600))
    #expect(pick([overhanging, fullScreen], screens: screens)?.window.id == 6)
}

@Test func fullScreenStopsBelowTheNotch() {
    let area = FocusedWindow.fullScreenArea(of: screen, notch: 32)
    let belowNotch = window(6, pid: 1, CGRect(x: 0, y: 32, width: 1600, height: 968))
    let belowMenuBar = window(6, pid: 1, CGRect(x: 0, y: 33, width: 1600, height: 967))
    #expect(pick([belowNotch], screens: [area]) == nil)
    #expect(pick([window(6, pid: 1, screen)], screens: [area]) == nil)
    #expect(pick([belowMenuBar], screens: [area])?.window.id == 6)
}
