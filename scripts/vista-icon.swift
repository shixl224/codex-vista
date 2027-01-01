#!/usr/bin/env swift
// Render the menu-bar chart glyph and its gradient tile locally.
import AppKit
import Foundation
import SwiftUI

let scriptURL = URL(fileURLWithPath: CommandLine.arguments[0]).standardizedFileURL
let rootURL = scriptURL.deletingLastPathComponent().deletingLastPathComponent()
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
            CGColor(colorSpace: colorSpace, components: [0.07, 0.72, 0.97, 1.0])!,
            CGColor(colorSpace: colorSpace, components: [0.31, 0.13, 0.84, 1.0])!,
        ] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        gradient,
        start: CGPoint(x: 100, y: 924),
        end: CGPoint(x: 924, y: 100),
        options: []
    )

    ctx.setShadow(offset:CGSize(width:0,height:-10*scale),blur:20*scale,color: CGColor(red:0,green:0.08,blue:0.4,alpha:0.2))
    for (i,h) in [225,430,325].enumerated() {
        let rect = CGRect(x:250+184*i,y:320,width:148,height:h)
        ctx.addPath(CGPath(roundedRect:rect,cornerWidth:60,cornerHeight:60,transform:nil))
        ctx.setFillColor(CGColor(red:1,green:1,blue:1,alpha:[0.72,1,0.9][i]))
        ctx.fillPath()
    }
    ctx.setShadow(offset:.zero,blur:0,color:nil)
    ctx.setFillColor(CGColor(red:1,green:1,blue:1,alpha:0.68))
    ctx.addPath(CGPath(roundedRect:CGRect(x:239,y:230,width:546,height:42),cornerWidth:21,cornerHeight:21,transform:nil))
    ctx.fillPath()

    // Subtle inner rim keeps the light tile distinct against light backgrounds (Finder / light Dock).
    ctx.addPath(squircle)
    ctx.setStrokeColor(CGColor(colorSpace: colorSpace, components: [1,1,1,0.24])!)
    ctx.setLineWidth(8)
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

func block(_ type:String,_ data:Data) -> Data {
    var length = UInt32(data.count + 8).bigEndian
    return Data(type.utf8) + withUnsafeBytes(of:&length) { Data($0) } + data
}
var icons = Data()
for (tag,px) in [("icp4",16),("icp5",32),("icp6",64),("ic07",128),("ic08",256),("ic09",512),("ic10",1024),("ic11",32),("ic12",64),("ic13",256),("ic14",512)] {
    icons += block(tag,renderIcon(pixels:px))
}
try block("icns",icons).write(to:icnsURL)
