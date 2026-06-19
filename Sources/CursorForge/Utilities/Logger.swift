import Foundation
import OSLog

enum Logger {
    private static let log = os.Logger(subsystem: "com.cursorlume.app", category: "CursorLume")

    static func debug(_ message: String) {
        log.debug("\(message)")
    }

    static func info(_ message: String) {
        log.info("\(message)")
    }

    static func warning(_ message: String) {
        log.warning("\(message)")
    }

    static func error(_ message: String) {
        log.error("\(message)")
    }
}
