import AppKit
import QuartzCore

/// Renders a single animated sprite-sheet cursor.
@MainActor
final class SpriteSheetCursorRenderer {
    private var theme: SpriteSheetCursorTheme
    private var image: NSImage?
    private var startTime: CFTimeInterval = CACurrentMediaTime()

    init(theme: SpriteSheetCursorTheme) {
        self.theme = theme
        self.image = SpriteSheetLoader.shared.loadImage(theme: theme)
    }

    func updateTheme(_ theme: SpriteSheetCursorTheme) {
        self.theme = theme
        self.image = SpriteSheetLoader.shared.loadImage(theme: theme)
        self.startTime = CACurrentMediaTime()
    }

    func draw(at mousePosition: CGPoint, in dirtyRect: NSRect) {
        guard let image else {
            drawPlaceholder(at: mousePosition)
            return
        }

        let elapsed = CACurrentMediaTime() - startTime
        let frameIndex = currentFrameIndex(elapsed: elapsed)

        let sourceRect = NSRect(
            x: CGFloat(frameIndex) * theme.frameWidth,
            y: 0,
            width: theme.frameWidth,
            height: theme.frameHeight
        )

        let drawWidth = theme.frameWidth * theme.scale
        let drawHeight = theme.frameHeight * theme.scale

        let drawRect = NSRect(
            x: mousePosition.x - theme.hotspotX * theme.scale,
            y: mousePosition.y - theme.hotspotY * theme.scale,
            width: drawWidth,
            height: drawHeight
        )

        image.draw(
            in: drawRect,
            from: sourceRect,
            operation: .sourceOver,
            fraction: 1.0,
            respectFlipped: true,
            hints: [
                .interpolation: NSImageInterpolation.none
            ]
        )
    }

    /// Restart animation from the first frame.
    func restartAnimation() {
        startTime = CACurrentMediaTime()
    }

    // MARK: - Private

    private func currentFrameIndex(elapsed: CFTimeInterval) -> Int {
        guard theme.frameCount > 0 else { return 0 }

        let rawFrame = Int(elapsed * theme.framesPerSecond)

        switch theme.animationMode {
        case .loop:
            return rawFrame % theme.frameCount
        case .once:
            return min(rawFrame, theme.frameCount - 1)
        case .pingPong:
            guard theme.frameCount > 1 else { return 0 }
            let cycleLength = theme.frameCount * 2 - 2
            let cycleIndex = rawFrame % cycleLength
            if cycleIndex < theme.frameCount {
                return cycleIndex
            } else {
                return cycleLength - cycleIndex
            }
        }
    }

    private func drawPlaceholder(at mousePosition: CGPoint) {
        let size = theme.frameHeight * theme.scale
        let rect = NSRect(
            x: mousePosition.x - size / 2,
            y: mousePosition.y - size / 2,
            width: size,
            height: size
        )

        let path = NSBezierPath(rect: rect)
        NSColor.systemOrange.setFill()
        path.fill()
        NSColor.white.setStroke()
        path.stroke()
    }
}
