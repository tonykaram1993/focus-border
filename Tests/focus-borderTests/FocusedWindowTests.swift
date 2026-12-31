import AppKit
import Testing
@testable import focus_border

private func window(_ id: Int, pid: pid_t, layer: Int = 0, alpha: Double = 1,
                    _ rect: CGRect = CGRect(x: 10, y: 40, width: 800, height: 600)) -> [String: Any] {
    [kCGWindowNumber as String: id, kCGWindowOwnerPID as String: pid,
     kCGWindowLayer as String: layer, kCGWindowAlpha as String: alpha,
     kCGWindowBounds as String: rect.dictionaryRepresentation]
}

private func pick(_ list: [[String: Any]]) -> (window: FocusedWindow, borderIsInFront: Bool)? {
    FocusedWindow.pick(from: list, pid: 1, borderID: 99, primaryHeight: 1000)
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
