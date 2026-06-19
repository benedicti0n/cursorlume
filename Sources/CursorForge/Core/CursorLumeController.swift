import AppKit
import Combine

@MainActor
final class CursorLumeController: ObservableObject {
    static let shared = CursorLumeController()

    @Published var isEnabled = false

    private let visibilityManager = CursorVisibilityManager.shared
    private let mouseTracker = MouseTracker.shared
    private let overlayController = CursorOverlayWindowController()
    private let themeStore = CursorThemeStore.shared
    private let rehideGuard = CursorRehideGuard.shared
    private var cancellables = Set<AnyCancellable>()

    private var clickMonitor: Any?

    var settings: AppSettings { AppSettings.shared }

    private init() {
        bindThemeUpdates()
        bindMousePosition()
        bindDisplayChanges()

        if settings.enableOnLaunch {
            enable()
        }
    }

    func enable() {
        guard !isEnabled else { return }

        Logger.info("Enabling CursorLume")
        isEnabled = true

        overlayController.theme = themeStore.currentTheme
        overlayController.showRipple = settings.showClickEffects
        overlayController.show()

        mouseTracker.start()
        registerClickMonitor()

        // Start the re-hide guard early so any clicks that happen around the
        // enable transition are caught and the official cursor stays hidden.
        rehideGuard.start { [weak self] in
            self?.isEnabled == true
        }

        // CursorLume is a menu-bar / accessory app. Hiding the cursor via
        // NSCursor.hide() / CGDisplayHideCursor often requires the process
        // to be the active application. We briefly activate without showing
        // in the Dock, then hide the cursor on the next run-loop tick.
        // This keeps the UX lightweight while giving the OS the activation
        // state it expects for cursor visibility changes.
        NSApp.activate(ignoringOtherApps: true)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self else { return }
            self.logEnableDebugState()
            self.visibilityManager.hideSystemCursor(reason: "enable")
        }
    }

    func disable() {
        guard isEnabled else { return }

        Logger.info("Disabling CursorLume")
        isEnabled = false

        rehideGuard.stop()
        mouseTracker.stop()
        overlayController.hide()
        visibilityManager.showSystemCursor(reason: "disable")
        unregisterClickMonitor()

        logDisableDebugState()
    }

    func emergencyRestore() {
        Logger.info("Emergency restore triggered")
        isEnabled = false

        rehideGuard.stop()
        mouseTracker.stop()
        overlayController.hide()
        visibilityManager.forceRestoreSystemCursor(reason: "emergency restore")
        unregisterClickMonitor()
        showRestoredNotification()
        logDisableDebugState()
    }

    func toggle() {
        if isEnabled {
            disable()
        } else {
            enable()
        }
    }

    func quit() {
        Logger.info("Quitting CursorLume")
        disable()
        NSApp.terminate(nil)
    }

    // MARK: - Bindings

    private func bindThemeUpdates() {
        themeStore.$currentTheme
            .receive(on: DispatchQueue.main)
            .sink { [weak self] theme in
                self?.overlayController.theme = theme
            }
            .store(in: &cancellables)
    }

    private func bindMousePosition() {
        mouseTracker.positionSubject
            .receive(on: DispatchQueue.main)
            .sink { [weak self] position in
                self?.overlayController.updateCursorPosition(position)
            }
            .store(in: &cancellables)
    }

    private func bindDisplayChanges() {
        NotificationCenter.default.publisher(for: .displayConfigurationChanged)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.overlayController.refreshForDisplayChanges()
            }
            .store(in: &cancellables)
    }

    // MARK: - Click Effects

    private func registerClickMonitor() {
        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.overlayController.playClickAnimation()
                if self?.settings.showClickEffects == true {
                    self?.overlayController.triggerRipple()
                }
            }
        }
    }

    private func unregisterClickMonitor() {
        if let clickMonitor {
            NSEvent.removeMonitor(clickMonitor)
            self.clickMonitor = nil
        }
    }

    func updateClickEffectsSetting(_ enabled: Bool) {
        settings.showClickEffects = enabled
        overlayController.showRipple = enabled
    }

    // MARK: - Notification

    private func showRestoredNotification() {
        Logger.info("Cursor restored notification delivered")
        NSSound.beep()
    }

    // MARK: - Debug Logging

    private func logEnableDebugState() {
        let policy = NSApp.activationPolicy()
        let policyName: String
        switch policy {
        case .regular: policyName = "regular"
        case .accessory: policyName = "accessory"
        case .prohibited: policyName = "prohibited"
        @unknown default: policyName = "unknown(\(policy.rawValue))"
        }

        print("[CursorLume] enable debug state:")
        print("  activationPolicy: \(policyName)")
        print("  isActive: \(NSApp.isActive)")
        print("  overlay visible: \(overlayController.isShowing)")
        print("  mouse tracker running: \(mouseTracker.isRunning)")
        print("  cursor hidden by CursorLume: \(visibilityManager.isCursorHidden)")
    }

    private func logDisableDebugState() {
        print("[CursorLume] disable debug state:")
        print("  cursor hidden by CursorLume: \(visibilityManager.isCursorHidden)")
        print("  overlay visible: \(overlayController.isShowing)")
        print("  mouse tracker running: \(mouseTracker.isRunning)")
    }
}
