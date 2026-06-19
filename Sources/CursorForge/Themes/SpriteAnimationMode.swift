import Foundation

enum SpriteAnimationMode: String, Codable, CaseIterable, Identifiable {
    case loop
    case pingPong
    case once

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .loop: return "Loop"
        case .pingPong: return "Ping Pong"
        case .once: return "Once"
        }
    }
}
