import AppKit

@MainActor
final class DisplayManager {
    static let shared = DisplayManager()

    private init() {
        updateScreens()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleDisplayChange),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    private(set) var screens: [NSScreen] = []

    var allScreensFrame: NSRect {
        var union = NSRect.zero
        for screen in screens {
            union = union.union(screen.frame)
        }
        return union
    }

    func updateScreens() {
        screens = NSScreen.screens
        Logger.info("Screens updated: \(screens.count) display(s)")
    }

    func screenContaining(_ point: NSPoint) -> NSScreen? {
        for screen in screens {
            if screen.frame.contains(point) {
                return screen
            }
        }
        return NSScreen.main
    }

    func convertToScreen(_ point: NSPoint) -> NSPoint {
        guard let screen = screenContaining(point) else {
            return point
        }
        var result = point
        result.y = screen.frame.maxY - point.y
        return result
    }

    @objc private func handleDisplayChange() {
        updateScreens()
        NotificationCenter.default.post(name: .displayConfigurationChanged, object: nil)
    }
}

extension Notification.Name {
    static let displayConfigurationChanged = Notification.Name("displayConfigurationChanged")
}
