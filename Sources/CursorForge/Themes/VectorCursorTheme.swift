import Foundation

struct VectorCursorTheme: Codable, Equatable {
    var style: CursorStyle
    var size: Double
    var fillColorHex: String
    var outlineColorHex: String
    var outlineWidth: Double
    var shadowEnabled: Bool
    var glowEnabled: Bool
}
