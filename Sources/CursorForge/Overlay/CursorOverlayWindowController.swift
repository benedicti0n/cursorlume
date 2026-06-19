import AppKit
import Combine

@MainActor
final class CursorOverlayWindowController {
    private var overlayWindows: [CursorOverlayWindow] = []
    private var cancellables = Set<AnyCancellable>()

    var theme: CursorTheme = .default {
        didSet {
            for window in overlayWindows {
                window.renderer.theme = theme
            }
        }
    }

    var showRipple: Bool = false {
        didSet {
            for window in overlayWindows {
                window.renderer.showRipple = showRipple
            }
        }
    }

    var isShowing: Bool { !overlayWindows.isEmpty }

    func show() {
        guard overlayWindows.isEmpty else { return }

        DisplayManager.shared.updateScreens()
        let screens = DisplayManager.shared.screens

        for screen in screens {
            let window = CursorOverlayWindow(screen: screen)
            window.renderer.theme = theme
            window.renderer.showRipple = showRipple
            window.renderer.startAnimationTimer()
            window.orderFrontRegardless()
            overlayWindows.append(window)
        }

        Logger.info("Overlays shown on \(overlayWindows.count) screen(s)")
    }

    func hide() {
        for window in overlayWindows {
            window.renderer.stopAnimationTimer()
            window.orderOut(nil)
        }
        overlayWindows.removeAll()
        Logger.info("Overlays hidden")
    }

    func updateCursorPosition(_ globalPoint: NSPoint) {
        for window in overlayWindows {
            window.updateCursorPosition(globalPoint)
        }
    }

    func triggerRipple() {
        for window in overlayWindows {
            window.triggerRipple()
        }
    }

    func playClickAnimation() {
        for window in overlayWindows {
            window.renderer.playClickAnimation()
        }
    }

    func refreshForDisplayChanges() {
        guard isShowing else { return }
        hide()
        show()
    }
}
