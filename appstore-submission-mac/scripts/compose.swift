import AppKit

// compose <input.png> <output.jpg> <width> <height> [cropX cropY cropW cropH]
// Draws the (optionally cropped) input centered, aspect-fit, on an opaque light background.
let a = CommandLine.arguments
let input = NSImage(contentsOfFile: a[1])!
var cg = input.cgImage(forProposedRect: nil, context: nil, hints: nil)!
if a.count == 9 {
    let r = CGRect(x: Double(a[5])!, y: Double(a[6])!, width: Double(a[7])!, height: Double(a[8])!)
    cg = cg.cropping(to: r)!
}
let W = Int(a[3])!, H = Int(a[4])!
let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
ctx.setFillColor(CGColor(srgbRed: 0.93, green: 0.93, blue: 0.95, alpha: 1))
ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
let scale = min(Double(W) / Double(cg.width), Double(H) / Double(cg.height))
let w = Double(cg.width) * scale, h = Double(cg.height) * scale
ctx.interpolationQuality = .high
ctx.draw(cg, in: CGRect(x: (Double(W) - w) / 2, y: (Double(H) - h) / 2, width: w, height: h))
let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
try! rep.representation(using: .jpeg, properties: [.compressionFactor: 0.92])!.write(to: URL(fileURLWithPath: a[2]))
