import AppKit
import ImageIO
import UniformTypeIdentifiers

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let sourceURL = root.appendingPathComponent("menu-updated.jpg")
let outputURL = root.appendingPathComponent("menu-prices-nov30.jpg")
let source = CGImageSourceCreateWithURL(sourceURL as CFURL, nil)!
let original = CGImageSourceCreateImageAtIndex(source, 0, nil)!
let width = original.width
let photoEnd = 959
let bandHeight = 240
let height = original.height + bandHeight
let top = original.cropping(to: CGRect(x: 0, y: 0, width: width, height: photoEnd))!
let bottomHeight = original.height - photoEnd
let bottom = original.cropping(to: CGRect(x: 0, y: photoEnd, width: width, height: bottomHeight))!
let plum = NSColor(calibratedRed: 0.30, green: 0.098, blue: 0.231, alpha: 1)
let paper = NSColor(calibratedRed: 0.972, green: 0.953, blue: 0.918, alpha: 1)
let serif = NSFont(name: "Didot", size: 36) ?? NSFont.systemFont(ofSize: 36)
let labelFont = NSFont(name: "AvenirNext-Medium", size: 23) ?? NSFont.systemFont(ofSize: 23)
let priceFont = NSFont(name: "Didot", size: 49) ?? NSFont.systemFont(ofSize: 49)

let result = NSImage(size: NSSize(width: width, height: height), flipped: true) { _ in
    paper.setFill()
    NSBezierPath(rect: NSRect(x: 0, y: 0, width: width, height: height)).fill()
    NSImage(cgImage: top, size: NSSize(width: width, height: photoEnd)).draw(
        in: NSRect(x: 0, y: 0, width: width, height: photoEnd),
        from: .zero, operation: .copy, fraction: 1, respectFlipped: true, hints: nil)
    NSImage(cgImage: bottom, size: NSSize(width: width, height: bottomHeight)).draw(
        in: NSRect(x: 0, y: photoEnd + bandHeight, width: width, height: bottomHeight),
        from: .zero, operation: .copy, fraction: 1, respectFlipped: true, hints: nil)

    let bandY = CGFloat(photoEnd)
    NSAttributedString(string: "Mini boxes & brownies", attributes: [
        .font: serif, .foregroundColor: plum
    ]).draw(in: NSRect(x: 44, y: bandY + 25, width: 966, height: 52))

    let items = [("Mini box of 8", "550 LE"), ("Box of 16", "950 LE"), ("Calendar brownies", "600 LE")]
    let columns: [CGFloat] = [44, 388, 732]
    for (index, item) in items.enumerated() {
        NSAttributedString(string: item.0, attributes: [
            .font: labelFont, .foregroundColor: plum
        ]).draw(in: NSRect(x: columns[index], y: bandY + 92, width: 278, height: 40))
        NSAttributedString(string: item.1, attributes: [
            .font: priceFont, .foregroundColor: plum
        ]).draw(in: NSRect(x: columns[index], y: bandY + 130, width: 278, height: 70))
    }
    plum.withAlphaComponent(0.55).setStroke()
    let separators = NSBezierPath()
    separators.lineWidth = 0.7
    for x: CGFloat in [355, 699] {
        separators.move(to: NSPoint(x: x, y: bandY + 91))
        separators.line(to: NSPoint(x: x, y: bandY + 192))
    }
    separators.move(to: NSPoint(x: 44, y: bandY + 222))
    separators.line(to: NSPoint(x: 1010, y: bandY + 222))
    separators.stroke()
    return true
}

let bitmap = NSBitmapImageRep(data: result.tiffRepresentation!)!
let jpeg = bitmap.representation(using: .jpeg, properties: [.compressionFactor: 0.97])!
try jpeg.write(to: outputURL, options: .atomic)
print("Updated menu: \(bitmap.pixelsWide) × \(bitmap.pixelsHigh) — \(outputURL.path)")
