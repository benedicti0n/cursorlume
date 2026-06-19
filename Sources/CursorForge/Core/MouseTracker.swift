import AppKit
import Combine

@MainActor
final class MouseTracker {
    static let shared = MouseTracker()

    private var timer: Timer?
    private var isTracking = false

    let positionSubject = PassthroughSubject<NSPoint, Never>()

    private init() {}

    func start() {
        guard !isTracking else { return }
        isTracking = true

        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
        Logger.info("Mouse tracking started")
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        isTracking = false
        Logger.info("Mouse tracking stopped")
    }

    private func tick() {
        let location = NSEvent.mouseLocation
        positionSubject.send(location)
    }

    func currentPosition() -> NSPoint {
        return NSEvent.mouseLocation
    }

    var isRunning: Bool {
        return isTracking
    }
}
