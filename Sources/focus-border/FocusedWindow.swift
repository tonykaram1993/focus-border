import AppKit

/// The focused window, found in the window server's list of on-screen windows.
///
/// Reading that list needs no Accessibility or Screen Recording permission, because only window
/// positions are used, never titles or contents.
struct FocusedWindow: Equatable {
    let id: Int
    let frame: NSRect

    /// Returns the focused window, and whether the border already sits directly in front of it.
    static func find(borderID: Int) -> (window: FocusedWindow, borderIsInFront: Bool)? {
        guard let app = NSWorkspace.shared.frontmostApplication,
              let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                                    kCGNullWindowID) as? [[String: Any]],
              let primaryHeight = NSScreen.screens.first?.frame.height
        else { return nil }
        return pick(from: list, pid: app.processIdentifier, borderID: borderID, primaryHeight: primaryHeight)
    }

    /// Picks the first normal window of `pid`. `list` is ordered front to back.
    static func pick(from list: [[String: Any]], pid: pid_t, borderID: Int,
                     primaryHeight: CGFloat) -> (window: FocusedWindow, borderIsInFront: Bool)? {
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
            return (FocusedWindow(id: id, frame: frame), previousID == borderID)
        }
        return nil
    }
}
