import Foundation
import AppKit

enum BuiltInSpriteCursorThemes {
    static let pixelCat = SpriteSheetCursorTheme(
        id: "sprite-pixel-cat",
        name: "Pixel Cat",
        folderName: "Cursors",
        imageName: "pixelCat",
        frameWidth: 32,
        frameHeight: 32,
        frameCount: 4,
        framesPerSecond: 8,
        hotspotX: 2,
        hotspotY: 2,
        scale: 1.5,
        animationMode: .loop
    )

    static let sparkleWand = SpriteSheetCursorTheme(
        id: "sprite-sparkle-wand",
        name: "Sparkle Wand",
        folderName: "Cursors",
        imageName: "sparkleWand",
        frameWidth: 32,
        frameHeight: 32,
        frameCount: 6,
        framesPerSecond: 12,
        hotspotX: 2,
        hotspotY: 30,
        scale: 1.5,
        animationMode: .loop
    )

    static let pastelHeart = SpriteSheetCursorTheme(
        id: "sprite-pastel-heart",
        name: "Pastel Heart",
        folderName: "Cursors",
        imageName: "pastelHeart",
        frameWidth: 32,
        frameHeight: 32,
        frameCount: 4,
        framesPerSecond: 8,
        hotspotX: 16,
        hotspotY: 16,
        scale: 1.5,
        animationMode: .pingPong
    )

    static var allThemes: [CursorTheme] {
        [
            CursorTheme(id: pixelCat.id, name: pixelCat.name, source: .spriteSheet(pixelCat)),
            CursorTheme(id: sparkleWand.id, name: sparkleWand.name, source: .spriteSheet(sparkleWand)),
            CursorTheme(id: pastelHeart.id, name: pastelHeart.name, source: .spriteSheet(pastelHeart))
        ]
    }

    static var allSpriteSheets: [SpriteSheetCursorTheme] {
        [pixelCat, sparkleWand, pastelHeart]
    }
}
