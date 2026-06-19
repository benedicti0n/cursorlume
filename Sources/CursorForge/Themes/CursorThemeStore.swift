import Foundation
import Combine

@MainActor
final class CursorThemeStore: ObservableObject {
    static let shared = CursorThemeStore()

    private let defaults = UserDefaults.standard
    private let selectedThemeKey = "selectedThemeId"

    @Published var currentTheme: CursorTheme {
        didSet {
            if currentTheme != oldValue {
                saveCurrentTheme()
            }
        }
    }

    let builtInThemes: [CursorTheme] = BuiltInCursorThemes.all + BuiltInSpriteCursorThemes.allThemes + OwletCursorThemes.allThemes

    private init() {
        let savedId = defaults.string(forKey: selectedThemeKey)
        if let savedId,
           let theme = builtInThemes.first(where: { $0.id == savedId }) {
            currentTheme = theme
        } else {
            currentTheme = .default
        }
    }

    func selectTheme(id: String) {
        if let theme = builtInThemes.first(where: { $0.id == id }) {
            currentTheme = theme
        }
    }

    func updateSize(_ size: Double) {
        currentTheme.size = max(8.0, min(128.0, size))
    }

    private func saveCurrentTheme() {
        defaults.set(currentTheme.id, forKey: selectedThemeKey)
    }
}
