#!/usr/bin/env swift
import AppKit
import CoreGraphics

let outputDir = "Resources/Cursors"

try? FileManager.default.createDirectory(atPath: outputDir, withIntermediateDirectories: true)

func drawPixelCat() -> NSImage {
    let frameW: CGFloat = 32
    let frameH: CGFloat = 32
    let frames = 4
    let size = NSSize(width: frameW * CGFloat(frames), height: frameH)
    let image = NSImage(size: size)

    image.lockFocus()
    NSColor.clear.setFill()
    NSRect(origin: .zero, size: size).fill()

    let colors: [NSColor] = [.systemPink, .systemOrange, .systemPurple, .systemTeal]

    for i in 0..<frames {
        let offset = CGFloat(i) * frameW
        let color = colors[i]

        // Simple cat body
        let body = NSRect(x: offset + 8, y: 10, width: 16, height: 14)
        color.setFill()
        NSBezierPath(ovalIn: body).fill()

        // Ears
        let leftEar = NSBezierPath()
        leftEar.move(to: NSPoint(x: offset + 8, y: 22))
        leftEar.line(to: NSPoint(x: offset + 5, y: 30))
        leftEar.line(to: NSPoint(x: offset + 12, y: 24))
        leftEar.close()
        leftEar.fill()

        let rightEar = NSBezierPath()
        rightEar.move(to: NSPoint(x: offset + 24, y: 22))
        rightEar.line(to: NSPoint(x: offset + 27, y: 30))
        rightEar.line(to: NSPoint(x: offset + 20, y: 24))
        rightEar.close()
        rightEar.fill()

        // Eyes
        NSColor.white.setFill()
        NSBezierPath(ovalIn: NSRect(x: offset + 11, y: 16, width: 3, height: 3)).fill()
        NSBezierPath(ovalIn: NSRect(x: offset + 18, y: 16, width: 3, height: 3)).fill()

        // Tail animation offset
        let tail = NSBezierPath()
        let tailY = CGFloat(12 + i * 2)
        tail.move(to: NSPoint(x: offset + 22, y: 14))
        tail.curve(to: NSPoint(x: offset + 30, y: tailY),
                   controlPoint1: NSPoint(x: offset + 26, y: 16),
                   controlPoint2: NSPoint(x: offset + 28, y: tailY - 2))
        tail.lineWidth = 3
        color.setStroke()
        tail.stroke()
    }

    image.unlockFocus()
    return image
}

func drawSparkleWand() -> NSImage {
    let frameW: CGFloat = 32
    let frameH: CGFloat = 32
    let frames = 6
    let size = NSSize(width: frameW * CGFloat(frames), height: frameH)
    let image = NSImage(size: size)

    image.lockFocus()
    NSColor.clear.setFill()
    NSRect(origin: .zero, size: size).fill()

    for i in 0..<frames {
        let offset = CGFloat(i) * frameW

        // Wand stick
        let stick = NSBezierPath()
        stick.move(to: NSPoint(x: offset + 6, y: 4))
        stick.line(to: NSPoint(x: offset + 26, y: 28))
        stick.lineWidth = 2
        NSColor.white.setStroke()
        stick.stroke()

        // Wand tip
        NSColor.systemYellow.setFill()
        NSBezierPath(ovalIn: NSRect(x: offset + 23, y: 25, width: 6, height: 6)).fill()

        // Sparkles
        let sparklePositions = [
            NSPoint(x: offset + 26 + CGFloat(i * 1), y: 28 + CGFloat(i % 2 * 2)),
            NSPoint(x: offset + 20, y: 30 - CGFloat(i)),
            NSPoint(x: offset + 28, y: 22 + CGFloat(i))
        ]

        NSColor.white.setFill()
        for pos in sparklePositions {
            NSBezierPath(ovalIn: NSRect(x: pos.x, y: pos.y, width: 2, height: 2)).fill()
        }
    }

    image.unlockFocus()
    return image
}

func drawPastelHeart() -> NSImage {
    let frameW: CGFloat = 32
    let frameH: CGFloat = 32
    let frames = 4
    let size = NSSize(width: frameW * CGFloat(frames), height: frameH)
    let image = NSImage(size: size)

    image.lockFocus()
    NSColor.clear.setFill()
    NSRect(origin: .zero, size: size).fill()

    let colors: [NSColor] = [
        NSColor(calibratedRed: 1.0, green: 0.71, blue: 0.76, alpha: 1.0),
        NSColor(calibratedRed: 1.0, green: 0.61, blue: 0.68, alpha: 1.0),
        NSColor(calibratedRed: 0.96, green: 0.71, blue: 0.82, alpha: 1.0),
        NSColor(calibratedRed: 1.0, green: 0.71, blue: 0.76, alpha: 1.0)
    ]

    for i in 0..<frames {
        let offset = CGFloat(i) * frameW
        let scale = 1.0 + CGFloat(i) * 0.08
        let color = colors[i]

        let heart = NSBezierPath()
        let centerX = offset + frameW / 2
        let centerY = frameH / 2
        let s: CGFloat = 10 * scale

        heart.move(to: NSPoint(x: centerX, y: centerY - s * 0.5))
        heart.curve(to: NSPoint(x: centerX - s, y: centerY + s * 0.4),
                    controlPoint1: NSPoint(x: centerX - s, y: centerY - s * 0.5),
                    controlPoint2: NSPoint(x: centerX - s, y: centerY))
        heart.curve(to: NSPoint(x: centerX, y: centerY + s),
                    controlPoint1: NSPoint(x: centerX - s, y: centerY + s * 0.8),
                    controlPoint2: NSPoint(x: centerX - s * 0.3, y: centerY + s))
        heart.curve(to: NSPoint(x: centerX + s, y: centerY + s * 0.4),
                    controlPoint1: NSPoint(x: centerX + s * 0.3, y: centerY + s),
                    controlPoint2: NSPoint(x: centerX + s, y: centerY + s * 0.8))
        heart.curve(to: NSPoint(x: centerX, y: centerY - s * 0.5),
                    controlPoint1: NSPoint(x: centerX + s, y: centerY),
                    controlPoint2: NSPoint(x: centerX + s, y: centerY - s * 0.5))
        heart.close()

        color.setFill()
        heart.fill()

        NSColor.white.setStroke()
        heart.lineWidth = 1
        heart.stroke()
    }

    image.unlockFocus()
    return image
}

func savePNG(_ image: NSImage, named name: String) {
    guard let tiff = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff),
          let data = bitmap.representation(using: .png, properties: [:]) else {
        print("Failed to generate PNG for \(name)")
        return
    }

    let path = "\(outputDir)/\(name).png"
    try? data.write(to: URL(fileURLWithPath: path))
    print("Generated \(path)")
}

savePNG(drawPixelCat(), named: "pixelCat")
savePNG(drawSparkleWand(), named: "sparkleWand")
savePNG(drawPastelHeart(), named: "pastelHeart")
