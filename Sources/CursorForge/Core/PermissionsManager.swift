import AppKit
import CoreGraphics
import ApplicationServices

@MainActor
final class PermissionsManager {
    static let shared = PermissionsManager()

    private let trustedCheckOptionPrompt = "AXTrustedCheckOptionPrompt"

    private init() {}

    var hasInputMonitoringPermission: Bool {
        let options = [trustedCheckOptionPrompt: false] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    func requestInputMonitoringPermission() {
        let options = [trustedCheckOptionPrompt: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    func openSystemSettingsPrivacy() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
            return
        }
        NSWorkspace.shared.open(url)
    }
}
