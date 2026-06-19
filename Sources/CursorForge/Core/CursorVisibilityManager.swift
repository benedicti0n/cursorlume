import AppKit
import CoreGraphics

/// Manages system cursor visibility using both AppKit and CoreGraphics APIs.
///
/// This is the only class in the app that should call cursor hide/show APIs.
/// It tracks whether CursorLume itself hid the cursor so it never makes
/// unbalanced hide/unhide calls.
@MainActor
final class CursorVisibilityManager {
    static let shared = CursorVisibilityManager()

    private var isHiddenByCursorLume = false
    private var debugEnabled = true

    private init() {}

    /// Hide the official macOS cursor globally.
    func hideSystemCursor(reason: String = "unknown") {
        guard !isHiddenByCursorLume else {
            log("hide skipped, already hidden. reason=\(reason)")
            return
        }

        NSCursor.hide()
        let cgResult = CGDisplayHideCursor(CGMainDisplayID())

        isHiddenByCursorLume = true
        log("hideSystemCursor reason=\(reason), cgResult=\(cgResult.rawValue)")
    }

    /// Re-hide the cursor after macOS/AppKit has revealed it.
    ///
    /// This is used by the re-hide guard after mouse down/up/move events.
    /// It only works while CursorLume believes the cursor should be hidden.
    func rehideSystemCursorAfterSystemReveal(reason: String = "system reveal") {
        guard isHiddenByCursorLume else {
            log("rehide skipped, CursorLume does not think cursor is hidden. reason=\(reason)")
            return
        }

        // macOS/AppKit may visually reveal the system cursor after mouse events.
        // We intentionally call hide again while CursorLume is enabled.
        let cgResult = CGDisplayHideCursor(CGMainDisplayID())
        log("rehideSystemCursorAfterSystemReveal reason=\(reason), cgResult=\(cgResult.rawValue)")
    }

    /// Show the official macOS cursor globally.
    func showSystemCursor(reason: String = "unknown") {
        guard isHiddenByCursorLume else {
            log("show skipped, not hidden by CursorLume. reason=\(reason)")
            return
        }

        NSCursor.unhide()
        let cgResult = CGDisplayShowCursor(CGMainDisplayID())

        isHiddenByCursorLume = false
        log("showSystemCursor reason=\(reason), cgResult=\(cgResult.rawValue)")
    }

    /// Force the cursor to become visible, regardless of internal state.
    ///
    /// Only use this for emergency restore and app termination cleanup.
    func forceRestoreSystemCursor(reason: String = "force restore") {
        NSCursor.unhide()
        _ = CGDisplayShowCursor(CGMainDisplayID())

        isHiddenByCursorLume = false
        log("forceRestoreSystemCursor reason=\(reason)")
    }

    var isCursorHidden: Bool {
        return isHiddenByCursorLume
    }

    private func log(_ message: String) {
        guard debugEnabled else { return }
        print("[CursorLume][CursorVisibility] \(message)")
    }
}
