// Render the porcelain tile using the same geometry as the menu bar template.
import AppKit
import Foundation
import SwiftUI

let rootURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let assetsURL = rootURL.appendingPathComponent(".tmp", isDirectory: true)

let masterPNGURL = assetsURL.appendingPathComponent("app-icon-1024.png")
let icnsURL = assetsURL.appendingPathComponent("AppIcon.icns")

let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!

func renderIcon(pixels: Int) -> Data {
    let scale = CGFloat(pixels) / 1024.0
    guard let ctx = CGContext(
        data: nil,
        width: pixels,
        height: pixels,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        fputs("Failed to create CGContext for \(pixels)px\n", stderr)
        exit(1)
    }

    ctx.interpolationQuality = .high
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.scaleBy(x: scale, y: scale)

    // macOS 11+ HIG icon grid: 824x824 continuous squircle centered at (100, 100).
    let tileRect = CGRect(x: 100, y: 100, width: 824, height: 824)
    let squircle = RoundedRectangle(cornerRadius: 185.4, style: .continuous)
        .path(in: tileRect)
        .cgPath

    // Soft downward drop shadow well inside the 100px outer margin (negative Y in CG coords).
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -12 * scale),
        blur: 24 * scale,
        color: CGColor(colorSpace: colorSpace, components: [17 / 255.0, 24 / 255.0, 39 / 255.0, 0.25])!
    )
    ctx.addPath(squircle)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [248 / 255.0, 248 / 255.0, 247 / 255.0, 1.0])!)
    ctx.fillPath()
    ctx.restoreGState()

    // Clip to squircle for opaque diagonal light gradient, centered mark, and subtle inner rim.
    ctx.saveGState()
    ctx.addPath(squircle)
    ctx.clip()

    let gradient = CGGradient(
        colorsSpace: colorSpace,
        colors: [
            CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 1.0, 1.0])!,
            CGColor(colorSpace: colorSpace, components: [0.91, 0.915, 0.93, 1.0])!,
        ] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        gradient,
        start: CGPoint(x: 375, y: 924),
        end: CGPoint(x: 620, y: 100),
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )

    DoubleRing.draw(
        in: ctx, rect: CGRect(x: 224, y: 224, width: 576, height: 576),
        small: pixels <= 48, ink: CGColor(red: 0.055, green: 0.055, blue: 0.06, alpha: 1)
    )

    // Subtle inner rim keeps the light tile distinct against light backgrounds (Finder / light Dock).
    ctx.addPath(squircle)
    ctx.setStrokeColor(CGColor(colorSpace: colorSpace, components: [1,1,1,0.72])!)
    ctx.setLineWidth(6)
    ctx.strokePath()
    ctx.restoreGState()

    guard let image = ctx.makeImage(),
          let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
        fputs("Failed to encode PNG for \(pixels)px\n", stderr)
        exit(1)
    }
    return png
}

let masterPNG = renderIcon(pixels: 1024)
try masterPNG.write(to: masterPNGURL)
try renderIcon(pixels: 256).write(to: assetsURL.appendingPathComponent("icon.png"))

func block(_ type:String,_ data:Data) -> Data {
    var length = UInt32(data.count + 8).bigEndian
    return Data(type.utf8) + withUnsafeBytes(of:&length) { Data($0) } + data
}
var icons = Data()
for (tag,px) in [("icp4",16),("icp5",32),("icp6",64),("ic07",128),("ic08",256),("ic09",512),("ic10",1024),("ic11",32),("ic12",64),("ic13",256),("ic14",512)] {
    icons += block(tag,renderIcon(pixels:px))
}
try block("icns",icons).write(to:icnsURL)
