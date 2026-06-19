import Foundation
import Combine

@MainActor
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let enableOnLaunch = "enableOnLaunch"
        static let showClickEffects = "showClickEffects"
        static let showCursorTrail = "showCursorTrail"
        static let reduceMotion = "reduceMotion"
    }

    @Published var enableOnLaunch: Bool {
        didSet { defaults.set(enableOnLaunch, forKey: Keys.enableOnLaunch) }
    }

    @Published var showClickEffects: Bool {
        didSet { defaults.set(showClickEffects, forKey: Keys.showClickEffects) }
    }

    @Published var showCursorTrail: Bool {
        didSet { defaults.set(showCursorTrail, forKey: Keys.showCursorTrail) }
    }

    @Published var reduceMotion: Bool {
        didSet { defaults.set(reduceMotion, forKey: Keys.reduceMotion) }
    }

    private init() {
        self.enableOnLaunch = defaults.bool(forKey: Keys.enableOnLaunch)
        self.showClickEffects = defaults.bool(forKey: Keys.showClickEffects)
        self.showCursorTrail = defaults.bool(forKey: Keys.showCursorTrail)
        self.reduceMotion = defaults.bool(forKey: Keys.reduceMotion)
    }
}
