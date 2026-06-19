import AppKit
import Carbon

@MainActor
final class HotkeyManager {
    static let shared = HotkeyManager()

    private var globalHotkey: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?

    private init() {}

    func registerEmergencyShortcut(action: @escaping () -> Void) -> Bool {
        // Global hotkey registration requires Input Monitoring / Accessibility permission.
        // For MVP, we provide a menu item shortcut instead.
        Logger.info("Global hotkey registration skipped (use menu item for MVP)")
        return false
    }

    func unregister() {
        if let globalHotkey {
            UnregisterEventHotKey(globalHotkey)
            self.globalHotkey = nil
        }
        if let eventHandler {
            RemoveEventHandler(eventHandler)
            self.eventHandler = nil
        }
    }
}
