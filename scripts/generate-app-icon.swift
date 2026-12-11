import AppKit
import CoreGraphics
import Foundation

let size = 1024
let output = URL(fileURLWithPath: "Assets.xcassets/AppIcon.appiconset/AppIcon.png")
try FileManager.default.createDirectory(
    at: output.deletingLastPathComponent(),
    withIntermediateDirectories: true
)

guard let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: size,
    pixelsHigh: size,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
), let graphics = NSGraphicsContext(bitmapImageRep: bitmap) else {
    fatalError("Could not create app icon bitmap")
}

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = graphics
let context = graphics.cgContext
context.setAllowsAntialiasing(true)
context.setShouldAntialias(true)

let bounds = CGRect(x: 0, y: 0, width: size, height: size)
let background = CGGradient(
    colorsSpace: CGColorSpaceCreateDeviceRGB(),
    colors: [
        NSColor(calibratedRed: 0.035, green: 0.025, blue: 0.105, alpha: 1).cgColor,
        NSColor(calibratedRed: 0.015, green: 0.012, blue: 0.045, alpha: 1).cgColor
    ] as CFArray,
    locations: [0, 1]
)!
context.drawLinearGradient(background, start: CGPoint(x: 0, y: size), end: CGPoint(x: size, y: 0), options: [])

let glow = CGRect(x: 80, y: 120, width: 864, height: 784)
context.saveGState()
context.addEllipse(in: glow)
context.clip()
let glowGradient = CGGradient(
    colorsSpace: CGColorSpaceCreateDeviceRGB(),
    colors: [
        NSColor(calibratedRed: 0.31, green: 0.16, blue: 0.78, alpha: 0.62).cgColor,
        NSColor(calibratedRed: 0.12, green: 0.06, blue: 0.38, alpha: 0.0).cgColor
    ] as CFArray,
    locations: [0, 1]
)!
context.drawRadialGradient(
    glowGradient,
    startCenter: CGPoint(x: 510, y: 560),
    startRadius: 10,
    endCenter: CGPoint(x: 510, y: 560),
    endRadius: 520,
    options: []
)
context.restoreGState()

let mark = CGMutablePath()
mark.move(to: CGPoint(x: 205, y: 610))
mark.addCurve(
    to: CGPoint(x: 512, y: 370),
    control1: CGPoint(x: 335, y: 620),
    control2: CGPoint(x: 390, y: 300)
)
mark.addCurve(
    to: CGPoint(x: 819, y: 610),
    control1: CGPoint(x: 634, y: 300),
    control2: CGPoint(x: 690, y: 620)
)

context.saveGState()
context.addPath(mark)
context.setLineWidth(116)
context.setLineCap(.round)
context.setLineJoin(.round)
context.replacePathWithStrokedPath()
context.clip()
let ribbon = CGGradient(
    colorsSpace: CGColorSpaceCreateDeviceRGB(),
    colors: [
        NSColor(calibratedRed: 0.91, green: 0.84, blue: 1.0, alpha: 1).cgColor,
        NSColor(calibratedRed: 0.66, green: 0.43, blue: 1.0, alpha: 1).cgColor,
        NSColor(calibratedRed: 0.38, green: 0.19, blue: 0.95, alpha: 1).cgColor
    ] as CFArray,
    locations: [0, 0.52, 1]
)!
context.drawLinearGradient(ribbon, start: CGPoint(x: 230, y: 690), end: CGPoint(x: 800, y: 300), options: [])
context.restoreGState()

context.saveGState()
context.addPath(mark)
context.setLineWidth(5)
context.setLineCap(.round)
context.setStrokeColor(NSColor.white.withAlphaComponent(0.34).cgColor)
context.strokePath()
context.restoreGState()

NSGraphicsContext.restoreGraphicsState()
guard let png = bitmap.representation(using: .png, properties: [:]) else {
    fatalError("Could not encode app icon")
}
try png.write(to: output)
print("Generated \(output.path)")
