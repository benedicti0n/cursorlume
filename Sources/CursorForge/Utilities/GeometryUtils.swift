import AppKit

enum GeometryUtils {
    static func flipY(_ point: NSPoint, in rect: NSRect) -> NSPoint {
        return NSPoint(x: point.x, y: rect.height - point.y)
    }

    static func insetRect(_ rect: NSRect, by amount: CGFloat) -> NSRect {
        return rect.insetBy(dx: amount, dy: amount)
    }
}
