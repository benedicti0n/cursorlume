import Foundation
import AppKit

enum CursorStyle: String, Codable, CaseIterable, Identifiable {
    case arrow
    case dot
    case ring
    case crosshair

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .arrow: return "Arrow"
        case .dot: return "Dot"
        case .ring: return "Ring"
        case .crosshair: return "Crosshair"
        }
    }
}

struct CursorTheme: Identifiable, Codable, Equatable {
    let id: String
    var name: String
    var source: CursorRenderSource

    static let `default` = OwletCursorThemes.allThemes.first { $0.id == OwletCursorThemes.owletIdle.id } ?? BuiltInCursorThemes.classicWhite
}

extension CursorTheme {
    /// Convenience accessor for vector themes.
    var vector: VectorCursorTheme? {
        if case .vector(let vector) = source {
            return vector
        }
        return nil
    }

    /// Convenience accessor for sprite-sheet themes.
    var spriteSheet: SpriteSheetCursorTheme? {
        if case .spriteSheet(let sprite) = source {
            return sprite
        }
        return nil
    }

    /// The display size used by the UI.
    var size: Double {
        get {
            switch source {
            case .vector(let vector):
                return vector.size
            case .spriteSheet(let sprite):
                return Double(sprite.frameHeight * sprite.scale)
            }
        }
        set {
            switch source {
            case .vector(var vector):
                vector.size = newValue
                source = .vector(vector)
            case .spriteSheet(var sprite):
                // Sprite themes use a scale multiplier derived from height.
                sprite.scale = max(0.25, min(4.0, CGFloat(newValue) / sprite.frameHeight))
                source = .spriteSheet(sprite)
            }
        }
    }
}

extension VectorCursorTheme {
    var fillColor: NSColor {
        return ColorHex.color(from: fillColorHex)
    }

    var outlineColor: NSColor {
        return ColorHex.color(from: outlineColorHex)
    }
}
