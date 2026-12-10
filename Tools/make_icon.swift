import AppKit

let size = 1024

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
) else {
    fatalError("Nie udało się utworzyć bitmapy")
}

guard let graphicsContext = NSGraphicsContext(bitmapImageRep: bitmap) else {
    fatalError("Nie udało się utworzyć kontekstu graficznego")
}

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = graphicsContext

let fullRect = NSRect(x: 0, y: 0, width: size, height: size)

let background = NSGradient(colors: [
    NSColor(calibratedRed: 0.23, green: 0.17, blue: 0.62, alpha: 1),
    NSColor(calibratedRed: 0.40, green: 0.28, blue: 0.90, alpha: 1),
    NSColor(calibratedRed: 0.62, green: 0.38, blue: 0.98, alpha: 1)
])!
background.draw(in: fullRect, angle: -55)

let glow = NSGradient(colors: [
    NSColor(white: 1, alpha: 0.30),
    NSColor(white: 1, alpha: 0)
])!
glow.draw(
    in: NSRect(x: -120, y: 520, width: 1264, height: 760),
    relativeCenterPosition: NSPoint(x: -0.3, y: 0.4)
)

if let symbol = NSImage(systemSymbolName: "square.stack.3d.up.fill", accessibilityDescription: nil) {
    let configuration = NSImage.SymbolConfiguration(pointSize: 380, weight: .semibold)
        .applying(NSImage.SymbolConfiguration(paletteColors: [.white]))

    if let configuredSymbol = symbol.withSymbolConfiguration(configuration) {
        let symbolSize = configuredSymbol.size
        let scale = min(540 / symbolSize.width, 540 / symbolSize.height)
        let drawSize = NSSize(width: symbolSize.width * scale, height: symbolSize.height * scale)
        let origin = NSPoint(
            x: (CGFloat(size) - drawSize.width) / 2,
            y: (CGFloat(size) - drawSize.height) / 2
        )
        configuredSymbol.draw(in: NSRect(origin: origin, size: drawSize))
    }
}

NSGraphicsContext.restoreGraphicsState()

guard let png = bitmap.representation(using: .png, properties: [:]) else {
    fatalError("Nie udało się zapisać PNG")
}

let outputPath = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : "AppIcon.png"

try png.write(to: URL(fileURLWithPath: outputPath))
print("Zapisano: \(outputPath)")
