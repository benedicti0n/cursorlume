import AppKit
import Combine

@MainActor
final class CursorTrailRenderer {
    private var trail: [NSPoint] = []
    private let maxTrailLength = 10

    func append(_ point: NSPoint) {
        trail.append(point)
        if trail.count > maxTrailLength {
            trail.removeFirst()
        }
    }

    func clear() {
        trail.removeAll()
    }
}
