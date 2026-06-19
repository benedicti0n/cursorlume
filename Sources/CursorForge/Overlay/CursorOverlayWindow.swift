import AppKit

@MainActor
final class CursorOverlayWindow: NSWindow {
    let renderer = CursorRendererView()

    init(screen: NSScreen) {
        let frame = screen.frame
        super.init(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        self.isOpaque = false
        self.backgroundColor = .clear
        self.ignoresMouseEvents = true
        self.level = .screenSaver
        self.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .stationary,
            .ignoresCycle
        ]
        self.hasShadow = false
        self.isReleasedWhenClosed = false
        self.isMovableByWindowBackground = false

        self.contentView = renderer
        renderer.frame = NSRect(origin: .zero, size: frame.size)
        renderer.autoresizingMask = [.width, .height]
    }

    func updateCursorPosition(_ globalPoint: NSPoint) {
        let localPoint = convertToLocalCoordinates(globalPoint)
        renderer.cursorPosition = localPoint
    }

    func triggerRipple() {
        renderer.addRipple()
    }

    private func convertToLocalCoordinates(_ globalPoint: NSPoint) -> NSPoint {
        guard let screen = self.screen else { return globalPoint }
        let localX = globalPoint.x - screen.frame.minX
        let localY = globalPoint.y - screen.frame.minY
        return NSPoint(x: localX, y: localY)
    }
}
