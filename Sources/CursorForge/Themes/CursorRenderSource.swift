import Foundation

enum CursorRenderSource: Codable, Equatable {
    case vector(VectorCursorTheme)
    case spriteSheet(SpriteSheetCursorTheme)
}
