import AppKit

/// Watches for mouse events while CursorLume is enabled and re-hides the
/// official macOS cursor if macOS/AppKit reveals it after click/move events.
@MainActor
final class CursorRehideGuard {
    static let shared = CursorRehideGuard()

    private var monitors: [Any] = []
    private var isRunning = false
    private var watchdogTimer: Timer?

    private let useWatchdog = true

    private init() {}

    func start(isCursorLumeEnabled: @escaping @MainActor () -> Bool) {
        guard !isRunning else { return }
        isRunning = true

        let eventMask: NSEvent.EventTypeMask = [
            .leftMouseDown,
            .leftMouseUp,
            .rightMouseDown,
            .rightMouseUp,
            .otherMouseDown,
            .otherMouseUp,
            .mouseMoved,
            .leftMouseDragged,
            .rightMouseDragged,
            .otherMouseDragged
        ]

        if let localMonitor = NSEvent.addLocalMonitorForEvents(matching: eventMask, handler: { [weak self] event in
            self?.rehideTwice(reason: "local \(event.type)", isCursorLumeEnabled: isCursorLumeEnabled)
            return event
        }) {
            monitors.append(localMonitor)
        }

        let globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: eventMask) { [weak self] event in
            self?.rehideTwice(reason: "global \(event.type)", isCursorLumeEnabled: isCursorLumeEnabled)
        }

        if let globalMonitor {
            monitors.append(globalMonitor)
        }

        if useWatchdog {
            watchdogTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { _ in
                Task { @MainActor in
                    guard isCursorLumeEnabled() else { return }
                    CursorVisibilityManager.shared.rehideSystemCursorAfterSystemReveal(reason: "watchdog")
                }
            }
        }

        print("[CursorLume] CursorRehideGuard started")
    }

    func stop() {
        for monitor in monitors {
            NSEvent.removeMonitor(monitor)
        }
        monitors.removeAll()

        watchdogTimer?.invalidate()
        watchdogTimer = nil

        isRunning = false

        print("[CursorLume] CursorRehideGuard stopped")
    }

    private func rehideTwice(reason: String, isCursorLumeEnabled: @escaping @MainActor () -> Bool) {
        Task { @MainActor in
            guard isCursorLumeEnabled() else { return }

            CursorVisibilityManager.shared.rehideSystemCursorAfterSystemReveal(reason: "\(reason) immediate")

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.03) {
                Task { @MainActor in
                    guard isCursorLumeEnabled() else { return }
                    CursorVisibilityManager.shared.rehideSystemCursorAfterSystemReveal(reason: "\(reason) delayed")
                }
            }
        }
    }
}
