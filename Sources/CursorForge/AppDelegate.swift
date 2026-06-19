import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var menuBarController: MenuBarController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        Logger.info("CursorLume launched")

        // Hide the app from the Dock and keep it as a menu bar app.
        NSApp.setActivationPolicy(.accessory)

        menuBarController = MenuBarController()

        // Register termination handler for safety.
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillTerminate),
            name: NSApplication.willTerminateNotification,
            object: nil
        )
    }

    func applicationWillTerminate(_ notification: Notification) {
        Logger.info("CursorLume terminating")
        CursorLumeController.shared.disable()
        CursorVisibilityManager.shared.forceRestoreSystemCursor(reason: "app termination")
    }
}
