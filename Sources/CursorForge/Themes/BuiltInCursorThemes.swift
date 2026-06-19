import Foundation

enum BuiltInCursorThemes {
    static let classicWhite = CursorTheme(
        id: "classic-white",
        name: "Classic White",
        source: .vector(VectorCursorTheme(
            style: .arrow,
            size: 24.0,
            fillColorHex: "FFFFFF",
            outlineColorHex: "000000",
            outlineWidth: 1.0,
            shadowEnabled: true,
            glowEnabled: false
        ))
    )

    static let classicBlack = CursorTheme(
        id: "classic-black",
        name: "Classic Black",
        source: .vector(VectorCursorTheme(
            style: .arrow,
            size: 24.0,
            fillColorHex: "000000",
            outlineColorHex: "FFFFFF",
            outlineWidth: 1.0,
            shadowEnabled: true,
            glowEnabled: false
        ))
    )

    static let neonBlue = CursorTheme(
        id: "neon-blue",
        name: "Neon Blue",
        source: .vector(VectorCursorTheme(
            style: .arrow,
            size: 28.0,
            fillColorHex: "00D2FF",
            outlineColorHex: "FFFFFF",
            outlineWidth: 1.5,
            shadowEnabled: true,
            glowEnabled: true
        ))
    )

    static let neonPurple = CursorTheme(
        id: "neon-purple",
        name: "Neon Purple",
        source: .vector(VectorCursorTheme(
            style: .arrow,
            size: 28.0,
            fillColorHex: "BD00FF",
            outlineColorHex: "FFFFFF",
            outlineWidth: 1.5,
            shadowEnabled: true,
            glowEnabled: true
        ))
    )

    static let minimalDot = CursorTheme(
        id: "minimal-dot",
        name: "Minimal Dot",
        source: .vector(VectorCursorTheme(
            style: .dot,
            size: 12.0,
            fillColorHex: "FF3B30",
            outlineColorHex: "FFFFFF",
            outlineWidth: 2.0,
            shadowEnabled: false,
            glowEnabled: false
        ))
    )

    static let largeAccessibility = CursorTheme(
        id: "large-accessibility",
        name: "Large Accessibility",
        source: .vector(VectorCursorTheme(
            style: .arrow,
            size: 48.0,
            fillColorHex: "FFD60A",
            outlineColorHex: "000000",
            outlineWidth: 2.0,
            shadowEnabled: true,
            glowEnabled: false
        ))
    )

    static var all: [CursorTheme] {
        [
            classicWhite,
            classicBlack,
            neonBlue,
            neonPurple,
            minimalDot,
            largeAccessibility
        ]
    }
}
