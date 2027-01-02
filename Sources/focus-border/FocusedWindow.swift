import AppKit

/// The focused window, found in the window server's list of on-screen windows.
///
/// Reading that list needs no Accessibility or Screen Recording permission, because only window
/// positions are used, never titles or contents.
struct FocusedWindow: Equatable {
    let id: Int
    let frame: NSRect

    /// Returns the focused window, and whether the border already sits directly in front of it.
    /// Returns nil when there is nothing to outline, such as in full screen.
    static func find(borderID: Int) -> (window: FocusedWindow, borderIsInFront: Bool)? {
        guard let app = NSWorkspace.shared.frontmostApplication,
              let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                                    kCGNullWindowID) as? [[String: Any]],
              let primaryHeight = NSScreen.screens.first?.frame.height
        else { return nil }
        let screens = NSScreen.screens.map { fullScreenArea(of: $0.frame, notch: $0.safeAreaInsets.top) }
        return pick(from: list, pid: app.processIdentifier, borderID: borderID,
                    primaryHeight: primaryHeight, screens: screens)
    }

    /// The part of a display that a full-screen window fills: everything below the notch, if it has one.
    static func fullScreenArea(of screen: NSRect, notch: CGFloat) -> NSRect {
        NSRect(x: screen.minX, y: screen.minY, width: screen.width, height: screen.height - notch)
    }

    /// Picks the first normal window of `pid`, unless that app is full screen on the window's display.
    /// `list` is ordered front to back, and `screens` holds each display's full-screen area.
    static func pick(from list: [[String: Any]], pid: pid_t, borderID: Int, primaryHeight: CGFloat,
                     screens: [NSRect]) -> (window: FocusedWindow, borderIsInFront: Bool)? {
        var found: (window: FocusedWindow, borderIsInFront: Bool)?
        var display = NSRect.zero
        var previousID: Int?
        for info in list {
            guard let id = info[kCGWindowNumber as String] as? Int else { continue }
            defer { previousID = id }
            guard info[kCGWindowOwnerPID as String] as? pid_t == pid,
                  info[kCGWindowLayer as String] as? Int == 0,
                  (info[kCGWindowAlpha as String] as? Double ?? 1) > 0,
                  let bounds = info[kCGWindowBounds as String] as? NSDictionary,
                  let rect = CGRect(dictionaryRepresentation: bounds),
                  rect.width >= 80, rect.height >= 60  // skip tooltips and helper windows
            else { continue }
            // The window server measures from the top left of the main display, AppKit from the bottom left.
            let frame = NSRect(x: rect.minX, y: primaryHeight - rect.maxY,
                               width: rect.width, height: rect.height)
            if found == nil {
                guard let screen = mostCovered(screens, by: frame) else { continue }  // off every display
                display = screen
                found = (FocusedWindow(id: id, frame: frame), previousID == borderID)
            }
            // Keep looking behind the first window: a toolbar or dialog can be in front of a full-screen one.
            if frame.contains(display) { return nil }
        }
        return found
    }

    /// The display that `frame` covers most of, or nil if it is off every display.
    private static func mostCovered(_ screens: [NSRect], by frame: NSRect) -> NSRect? {
        func area(_ screen: NSRect) -> CGFloat {
            let shared = screen.intersection(frame)
            return shared.width * shared.height
        }
        return screens.filter { area($0) > 0 }.max { area($0) < area($1) }
    }
}
