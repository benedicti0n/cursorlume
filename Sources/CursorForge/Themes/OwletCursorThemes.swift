import Foundation

enum OwletCursorThemes {
    static let owletIdle = SpriteSheetCursorTheme(
        id: "owlet-idle",
        name: "Owlet Idle",
        folderName: "Cursors/owlet",
        imageName: "Owlet_Monster_Idle_4",
        frameWidth: 32,
        frameHeight: 32,
        frameCount: 4,
        framesPerSecond: 8,
        hotspotX: 16,
        hotspotY: 16,
        scale: 2.0,
        animationMode: .loop
    )

    static let owletWalk = SpriteSheetCursorTheme(
        id: "owlet-walk",
        name: "Owlet Walk",
        folderName: "Cursors/owlet",
        imageName: "Owlet_Monster_Walk_6",
        frameWidth: 32,
        frameHeight: 32,
        frameCount: 6,
        framesPerSecond: 12,
        hotspotX: 16,
        hotspotY: 16,
        scale: 2.0,
        animationMode: .loop
    )

    static let owletRun = SpriteSheetCursorTheme(
        id: "owlet-run",
        name: "Owlet Run",
        folderName: "Cursors/owlet",
        imageName: "Owlet_Monster_Run_6",
        frameWidth: 32,
        frameHeight: 32,
        frameCount: 6,
        framesPerSecond: 14,
        hotspotX: 16,
        hotspotY: 16,
        scale: 2.0,
        animationMode: .loop
    )

    static let owletAttack = SpriteSheetCursorTheme(
        id: "owlet-attack",
        name: "Owlet Click",
        folderName: "Cursors/owlet",
        imageName: "Owlet_Monster_Attack1_4",
        frameWidth: 32,
        frameHeight: 32,
        frameCount: 4,
        framesPerSecond: 16,
        hotspotX: 16,
        hotspotY: 16,
        scale: 2.0,
        animationMode: .once
    )

    static var allThemes: [CursorTheme] {
        [
            CursorTheme(id: owletIdle.id, name: owletIdle.name, source: .spriteSheet(owletIdle)),
            CursorTheme(id: owletWalk.id, name: owletWalk.name, source: .spriteSheet(owletWalk)),
            CursorTheme(id: owletRun.id, name: owletRun.name, source: .spriteSheet(owletRun)),
            CursorTheme(id: owletAttack.id, name: owletAttack.name, source: .spriteSheet(owletAttack))
        ]
    }

    static var allSpriteSheets: [SpriteSheetCursorTheme] {
        [owletIdle, owletWalk, owletRun, owletAttack]
    }
}
