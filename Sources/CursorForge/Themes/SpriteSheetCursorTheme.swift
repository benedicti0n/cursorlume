import Foundation
import AppKit

struct SpriteSheetCursorTheme: Identifiable, Codable, Equatable {
    let id: String
    var name: String

    var folderName: String
    var imageName: String

    var frameWidth: CGFloat
    var frameHeight: CGFloat
    var frameCount: Int
    var framesPerSecond: Double

    var hotspotX: CGFloat
    var hotspotY: CGFloat

    var scale: CGFloat
    var animationMode: SpriteAnimationMode
}
