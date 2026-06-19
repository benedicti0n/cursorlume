import AppKit

enum ColorHex {
    static func color(from hex: String) -> NSColor {
        let sanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard let value = UInt64(sanitized, radix: 16) else {
            return .white
        }

        let length = sanitized.count
        let r, g, b, a: CGFloat

        switch length {
        case 6:
            r = CGFloat((value & 0xFF0000) >> 16) / 255.0
            g = CGFloat((value & 0x00FF00) >> 8) / 255.0
            b = CGFloat(value & 0x0000FF) / 255.0
            a = 1.0
        case 8:
            r = CGFloat((value & 0xFF000000) >> 24) / 255.0
            g = CGFloat((value & 0x00FF0000) >> 16) / 255.0
            b = CGFloat((value & 0x0000FF00) >> 8) / 255.0
            a = CGFloat(value & 0x000000FF) / 255.0
        default:
            return .white
        }

        return NSColor(red: r, green: g, blue: b, alpha: a)
    }

    static func hex(from color: NSColor) -> String {
        guard let converted = color.usingColorSpace(.sRGB) else {
            return "FFFFFF"
        }
        let r = Int(converted.redComponent * 255.0)
        let g = Int(converted.greenComponent * 255.0)
        let b = Int(converted.blueComponent * 255.0)
        return String(format: "%02X%02X%02X", r, g, b)
    }
}

extension NSColor {
    var hexString: String {
        return ColorHex.hex(from: self)
    }
}
