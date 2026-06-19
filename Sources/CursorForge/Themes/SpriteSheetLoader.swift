import AppKit

@MainActor
final class SpriteSheetLoader {
    static let shared = SpriteSheetLoader()

    private var cache: [String: NSImage] = [:]

    private init() {}

    func loadImage(theme: SpriteSheetCursorTheme) -> NSImage? {
        let cacheKey = "\(theme.folderName)/\(theme.imageName)"

        if let cached = cache[cacheKey] {
            return cached
        }

        let candidates = [
            Bundle.main.url(forResource: theme.imageName, withExtension: "png", subdirectory: theme.folderName),
            Bundle.main.url(forResource: theme.imageName, withExtension: "png", subdirectory: "Cursors/owlet"),
            Bundle.main.url(forResource: theme.imageName, withExtension: "png"),
            Bundle.module.url(forResource: theme.imageName, withExtension: "png", subdirectory: theme.folderName),
            Bundle.module.url(forResource: theme.imageName, withExtension: "png", subdirectory: "Cursors/owlet"),
            Bundle.module.url(forResource: theme.imageName, withExtension: "png")
        ]

        for url in candidates {
            guard let url else { continue }
            if let image = NSImage(contentsOf: url) {
                cache[cacheKey] = image
                print("[CursorLume] Loaded sprite sheet: \(url.lastPathComponent) from \(url.path)")
                return image
            }
        }

        print("[CursorLume] Failed to load sprite sheet: \(cacheKey).png")
        print("[CursorLume] Bundle resource URL: \(Bundle.main.resourceURL?.absoluteString ?? "nil")")
        print("[CursorLume] Module resource URL: \(Bundle.module.resourceURL?.absoluteString ?? "nil")")
        return nil
    }

    func clearCache() {
        cache.removeAll()
    }
}
