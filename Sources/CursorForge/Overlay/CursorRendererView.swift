import AppKit

@MainActor
final class CursorRendererView: NSView {
    var theme: CursorTheme = .default {
        didSet {
            if theme.source != oldValue.source {
                rebuildSpriteRenderer()
            }
            invalidateCursorRegion()
        }
    }

    var cursorPosition: NSPoint = .zero {
        didSet {
            invalidateCursorRegion(oldPosition: oldValue)
        }
    }

    var showRipple: Bool = false
    private var ripples: [Ripple] = []
    private var rippleTimer: Timer?
    private var animationTimer: Timer?
    private var spriteRenderer: SpriteSheetCursorRenderer?
    private var clickAnimationTimer: Timer?

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        guard let context = NSGraphicsContext.current?.cgContext else { return }

        drawRipples(in: context)
        drawCursor(in: dirtyRect)
    }

    func startAnimationTimer() {
        animationTimer?.invalidate()
        animationTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.invalidateCursorRegion()
            }
        }
    }

    func stopAnimationTimer() {
        animationTimer?.invalidate()
        animationTimer = nil
    }

    func playClickAnimation() {
        guard case .spriteSheet(let currentSprite) = theme.source,
              isOwletTheme(currentSprite) else {
            return
        }

        let attackTheme = CursorTheme(
            id: OwletCursorThemes.owletAttack.id,
            name: OwletCursorThemes.owletAttack.name,
            source: .spriteSheet(OwletCursorThemes.owletAttack)
        )

        clickAnimationTimer?.invalidate()
        theme = attackTheme

        let duration = Double(OwletCursorThemes.owletAttack.frameCount) / OwletCursorThemes.owletAttack.framesPerSecond
        clickAnimationTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.restoreThemeAfterClick()
            }
        }
    }

    private func restoreThemeAfterClick() {
        clickAnimationTimer?.invalidate()
        clickAnimationTimer = nil

        // Return to the user's selected owlet theme. We restore the idle theme
        // by default; the controller/theme store will update us if the user
        // selected walk/run explicitly.
        if theme.id == OwletCursorThemes.owletAttack.id {
            theme = CursorThemeStore.shared.currentTheme
        }
    }

    private func isOwletTheme(_ sprite: SpriteSheetCursorTheme) -> Bool {
        return OwletCursorThemes.allSpriteSheets.contains { $0.id == sprite.id }
    }

    private func rebuildSpriteRenderer() {
        spriteRenderer = nil

        if case .spriteSheet(let spriteTheme) = theme.source {
            spriteRenderer = SpriteSheetCursorRenderer(theme: spriteTheme)
        }
    }

    private func invalidateCursorRegion(oldPosition: NSPoint? = nil) {
        let size = CGFloat(theme.size) * 2.5
        if let oldPosition {
            let oldRect = NSRect(
                x: oldPosition.x - size / 2,
                y: oldPosition.y - size / 2,
                width: size,
                height: size
            )
            setNeedsDisplay(oldRect)
        }
        let newRect = NSRect(
            x: cursorPosition.x - size / 2,
            y: cursorPosition.y - size / 2,
            width: size,
            height: size
        )
        setNeedsDisplay(newRect)
    }

    private func drawCursor(in dirtyRect: NSRect) {
        switch theme.source {
        case .vector(let vectorTheme):
            drawVectorCursor(theme: vectorTheme)
        case .spriteSheet:
            spriteRenderer?.draw(at: cursorPosition, in: dirtyRect)
        }
    }

    private func drawVectorCursor(theme: VectorCursorTheme) {
        let size = CGFloat(theme.size)

        if theme.shadowEnabled {
            let context = NSGraphicsContext.current?.cgContext
            context?.setShadow(offset: CGSize(width: 1, height: 1), blur: 3, color: NSColor.black.withAlphaComponent(0.5).cgColor)
        }

        if theme.glowEnabled {
            let context = NSGraphicsContext.current?.cgContext
            context?.setShadow(offset: .zero, blur: 8, color: theme.fillColor.withAlphaComponent(0.6).cgColor)
        }

        let path: NSBezierPath
        switch theme.style {
        case .arrow:
            path = arrowPath(at: cursorPosition, size: size)
        case .dot:
            path = dotPath(at: cursorPosition, size: size)
        case .ring:
            path = ringPath(at: cursorPosition, size: size)
        case .crosshair:
            path = crosshairPath(at: cursorPosition, size: size)
        }

        theme.fillColor.setFill()
        path.fill()

        if theme.outlineWidth > 0 {
            theme.outlineColor.setStroke()
            path.lineWidth = CGFloat(theme.outlineWidth)
            path.stroke()
        }
    }

    private func arrowPath(at point: NSPoint, size: CGFloat) -> NSBezierPath {
        let path = NSBezierPath()
        path.move(to: NSPoint(x: point.x, y: point.y))
        path.line(to: NSPoint(x: point.x + size * 0.75, y: point.y + size * 0.55))
        path.line(to: NSPoint(x: point.x + size * 0.35, y: point.y + size * 0.55))
        path.line(to: NSPoint(x: point.x + size * 0.35, y: point.y + size))
        path.line(to: NSPoint(x: point.x + size * 0.15, y: point.y + size * 0.75))
        path.line(to: NSPoint(x: point.x, y: point.y + size * 0.9))
        path.close()
        return path
    }

    private func dotPath(at point: NSPoint, size: CGFloat) -> NSBezierPath {
        let rect = NSRect(x: point.x - size / 2, y: point.y - size / 2, width: size, height: size)
        return NSBezierPath(ovalIn: rect)
    }

    private func ringPath(at point: NSPoint, size: CGFloat) -> NSBezierPath {
        let rect = NSRect(x: point.x - size / 2, y: point.y - size / 2, width: size, height: size)
        return NSBezierPath(ovalIn: rect)
    }

    private func crosshairPath(at point: NSPoint, size: CGFloat) -> NSBezierPath {
        let path = NSBezierPath()
        let half = size / 2
        let thickness: CGFloat = max(1, size / 10)

        path.move(to: NSPoint(x: point.x - half, y: point.y))
        path.line(to: NSPoint(x: point.x + half, y: point.y))
        path.move(to: NSPoint(x: point.x, y: point.y - half))
        path.line(to: NSPoint(x: point.x, y: point.y + half))

        path.lineWidth = thickness
        path.lineCapStyle = .round
        return path
    }

    // MARK: - Ripples

    func addRipple() {
        let ripple = Ripple(position: cursorPosition, startTime: Date())
        ripples.append(ripple)

        if rippleTimer == nil {
            rippleTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.updateRipples()
                }
            }
        }
        invalidateCursorRegion()
    }

    private func updateRipples() {
        let now = Date()
        ripples.removeAll { now.timeIntervalSince($0.startTime) > 0.5 }

        if ripples.isEmpty {
            rippleTimer?.invalidate()
            rippleTimer = nil
        }

        invalidateCursorRegion()
    }

    private func drawRipples(in context: CGContext) {
        guard showRipple else { return }

        let now = Date()
        for ripple in ripples {
            let elapsed = now.timeIntervalSince(ripple.startTime)
            let progress = min(1.0, elapsed / 0.5)
            let radius = CGFloat(theme.size) * (0.5 + progress * 2.0)
            let alpha = 1.0 - progress

            context.saveGState()
            context.setStrokeColor(theme.vector?.fillColor.withAlphaComponent(alpha).cgColor ?? NSColor.white.withAlphaComponent(alpha).cgColor)
            context.setLineWidth(2.0)
            context.addEllipse(in: CGRect(
                x: ripple.position.x - radius,
                y: ripple.position.y - radius,
                width: radius * 2,
                height: radius * 2
            ))
            context.strokePath()
            context.restoreGState()
        }
    }
}

private struct Ripple {
    let position: NSPoint
    let startTime: Date
}
