import AppKit

/// Shared vector artwork for the menu bar template and the Finder icon.
/// Coordinates are bottom-left based. The glyph fits a 32 × 32 design grid.
enum DoubleRing {
    static func draw(in context: CGContext, rect: CGRect, small: Bool, ink: CGColor) {
        context.saveGState()
        defer { context.restoreGState() }
        context.translateBy(x: rect.midX, y: rect.midY)
        context.scaleBy(x: rect.width / 32, y: rect.height / 32)

        let offset: CGFloat = small ? 4.45 : 4.7
        let outer = 16 - offset
        let inner: CGFloat = small ? 7.20 : 7.04
        let gap: CGFloat = small ? 1.65 : 0.75
        let bottom = CGPoint(x: -offset, y: -offset)
        let top = CGPoint(x: offset, y: offset)
        func circle(_ center: CGPoint, radius: CGFloat) -> CGRect {
            CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius)
        }
        // Subtract a half-annulus at just one crossing. Each ring is filled
        // once, avoiding antialiasing seams on the diagonal through its centre.
        func ring(_ center: CGPoint, under other: CGPoint, from start: CGFloat) {
            context.saveGState()
            defer { context.restoreGState() }
            let cut = CGMutablePath()
            cut.addArc(center: other, radius: outer + gap, startAngle: start,
                       endAngle: start + .pi, clockwise: false)
            cut.addArc(center: other, radius: inner - gap, startAngle: start + .pi,
                       endAngle: start, clockwise: true)
            cut.closeSubpath()
            context.addRect(CGRect(x: -20, y: -20, width: 40, height: 40))
            context.addPath(cut)
            context.clip(using: .evenOdd)
            context.addEllipse(in: circle(center, radius: outer))
            context.addEllipse(in: circle(center, radius: inner))
            context.fillPath(using: .evenOdd)
        }
        context.setFillColor(ink)
        ring(top, under: bottom, from: .pi / 4)
        ring(bottom, under: top, from: .pi * 1.25)
    }

    @MainActor static let menuImage: NSImage = {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { bounds in
            guard let cg = NSGraphicsContext.current?.cgContext else { return false }
            draw(in: cg, rect: bounds.insetBy(dx: 0.5, dy: 0.5), small: true, ink: .black)
            return true
        }
        image.isTemplate = true
        return image
    }()
}
