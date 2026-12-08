import AppKit
let size = 1024
let cs = CGColorSpaceCreateDeviceRGB()
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
// background gradient
let grad = CGGradient(colorsSpace: cs, colors: [CGColor(red: 0.10, green: 0.42, blue: 0.30, alpha: 1),
                                                 CGColor(red: 0.04, green: 0.20, blue: 0.16, alpha: 1)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: 1024), end: CGPoint(x: 1024, y: 0), options: [])
// subtle checker pattern
let cell = 128.0
for r in 0..<8 { for c in 0..<8 where (r + c) % 2 == 0 {
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.06))
    ctx.fill(CGRect(x: Double(c) * cell, y: Double(r) * cell, width: cell, height: cell))
}}
// knight glyph
let nsctx = NSGraphicsContext(cgContext: ctx, flipped: false)
NSGraphicsContext.current = nsctx
let shadow = NSShadow(); shadow.shadowColor = NSColor.black.withAlphaComponent(0.45)
shadow.shadowOffset = NSSize(width: 0, height: -16); shadow.shadowBlurRadius = 30
let para = NSMutableParagraphStyle(); para.alignment = .center
let attrs: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 760), .foregroundColor: NSColor.white, .shadow: shadow, .paragraphStyle: para]
let str = NSAttributedString(string: "♞\u{FE0E}", attributes: attrs)
let bounds = str.boundingRect(with: NSSize(width: 1024, height: 1024), options: [.usesLineFragmentOrigin])
str.draw(in: NSRect(x: 0, y: (1024 - bounds.height) / 2 - 30, width: 1024, height: bounds.height))
let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
