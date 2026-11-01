import AppKit
import CoreGraphics
import CoreText

func renderCohesiveBWSUMA(
    size: CGFloat,
    fontSize: CGFloat = 310,
    weight: NSFont.Weight = .black,
    pureBlack: Bool = true,
    includeTileGuides: Bool = false
) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    guard let ctx = NSGraphicsContext.current?.cgContext else {
        image.unlockFocus()
        return image
    }
    
    let scale = size / 1024.0
    ctx.clear(CGRect(x: 0, y: 0, width: size, height: size))
    
    // macOS Squircle
    let squircleSize: CGFloat = 824 * scale
    let squircleOrigin = (size - squircleSize) / 2.0
    let squircleRect = CGRect(x: squircleOrigin, y: squircleOrigin, width: squircleSize, height: squircleSize)
    let cornerRadius: CGFloat = 185 * scale
    
    let squirclePath = CGPath(
        roundedRect: squircleRect,
        cornerWidth: cornerRadius,
        cornerHeight: cornerRadius,
        transform: nil
    )
    
    // 1. Drop shadows
    ctx.saveGState()
    let deepShadow = NSColor.black.withAlphaComponent(0.6).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -22 * scale), blur: 36 * scale, color: deepShadow)
    ctx.addPath(squirclePath)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()
    
    ctx.saveGState()
    let ambientShadow = NSColor.black.withAlphaComponent(0.35).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -6 * scale), blur: 14 * scale, color: ambientShadow)
    ctx.addPath(squirclePath)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()
    
    // 2. Background
    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.clip()
    
    let colorSpace = CGColorSpaceCreateDeviceGray()
    let bgColors = [
        NSColor(white: 0.07, alpha: 1.0).cgColor,
        NSColor(white: 0.01, alpha: 1.0).cgColor
    ] as CFArray
    if let grad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(grad,
                               start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                               end: CGPoint(x: squircleRect.midX, y: squircleRect.minY),
                               options: [])
    }
    
    // Top specular rim
    let sheenColors = [
        NSColor(white: 1.0, alpha: 0.15).cgColor,
        NSColor(white: 1.0, alpha: 0.0).cgColor
    ] as CFArray
    if let sheenGrad = CGGradient(colorsSpace: colorSpace, colors: sheenColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(sheenGrad,
                               start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                               end: CGPoint(x: squircleRect.midX, y: squircleRect.maxY - 120 * scale),
                               options: [])
    }
    
    // Squircle border
    ctx.setLineWidth(2.5 * scale)
    ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.22).cgColor)
    ctx.addPath(squirclePath)
    ctx.strokePath()
    
    // 3. Typography: SU and MA
    let scaledFontSize = fontSize * scale
    let font = NSFont.systemFont(ofSize: scaledFontSize, weight: weight)
    
    func createLine(_ text: String, kerning: CGFloat = 0) -> (CTLine, CGRect) {
        var attrs: [NSAttributedString.Key: Any] = [.font: font]
        if kerning != 0 {
            attrs[.kern] = kerning * scale
        }
        let astr = NSAttributedString(string: text, attributes: attrs)
        let line = CTLineCreateWithAttributedString(astr)
        let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        return (line, bounds)
    }
    
    // Measure natural "MA"
    let (maLineRaw, maBoundsRaw) = createLine("MA", kerning: 6)
    let maWidth = maBoundsRaw.width
    let capHeight = font.capHeight
    
    // We adjust kerning of "SU" so that its visual width closely matches "MA"
    // S + U width without extra kerning:
    let (_, suBoundsRaw) = createLine("SU", kerning: 0)
    let extraKernForSU = (maWidth - suBoundsRaw.width) / scale
    let (suLine, suBounds) = createLine("SU", kerning: max(10, extraKernForSU))
    let (maLine, maBounds) = (maLineRaw, maBoundsRaw)
    
    let targetWidth = max(suBounds.width, maBounds.width)
    
    // Desired row gap to make total height = targetWidth (Square block!)
    // Total height = topRow.height + rowGap + bottomRow.height
    let topHeight = suBounds.height
    let bottomHeight = maBounds.height
    let calculatedRowGap = max(18 * scale, targetWidth - (topHeight + bottomHeight))
    let totalHeight = topHeight + calculatedRowGap + bottomHeight
    
    let blockOriginX = squircleRect.midX - targetWidth / 2.0
    let blockOriginY = squircleRect.midY - totalHeight / 2.0
    
    // Bottom row: MA
    // Top row: SU
    let maOriginX = squircleRect.midX - maBounds.width / 2.0 - maBounds.minX
    let maOriginY = blockOriginY - maBounds.minY
    
    let suOriginX = squircleRect.midX - suBounds.width / 2.0 - suBounds.minX
    let suOriginY = blockOriginY + bottomHeight + calculatedRowGap - suBounds.minY
    
    // Optional subtle square badge container or separator
    if includeTileGuides {
        let badgePadding: CGFloat = 30 * scale
        let badgeRect = CGRect(x: blockOriginX - badgePadding,
                               y: blockOriginY - badgePadding,
                               width: targetWidth + badgePadding * 2,
                               height: totalHeight + badgePadding * 2)
        let badgePath = CGPath(roundedRect: badgeRect, cornerWidth: 28 * scale, cornerHeight: 28 * scale, transform: nil)
        ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.12).cgColor)
        ctx.setLineWidth(2.0 * scale)
        ctx.addPath(badgePath)
        ctx.strokePath()
    }
    
    // Render lines with high-contrast pure white
    let drawLine = { (line: CTLine, origin: CGPoint) in
        ctx.saveGState()
        // Sharp black drop shadow
        ctx.setShadow(offset: CGSize(width: 0, height: -4 * scale), blur: 10 * scale, color: NSColor.black.withAlphaComponent(0.7).cgColor)
        
        ctx.textPosition = origin
        // Draw pure white
        ctx.setFillColor(NSColor.white.cgColor)
        CTLineDraw(line, ctx)
        ctx.restoreGState()
    }
    
    drawLine(suLine, CGPoint(x: suOriginX, y: suOriginY))
    drawLine(maLine, CGPoint(x: maOriginX, y: maOriginY))
    
    ctx.restoreGState() // squircle clip
    
    image.unlockFocus()
    return image
}

func savePNG(_ img: NSImage, to path: String) {
    if let tiff = img.tiffRepresentation,
       let rep = NSBitmapImageRep(data: tiff),
       let pngData = rep.representation(using: .png, properties: [:]) {
        try? pngData.write(to: URL(fileURLWithPath: path))
        print("Saved \(path)")
    }
}

// 1. Bold 320 (Large, high readability, pure black & white)
let img1 = renderCohesiveBWSUMA(size: 1024, fontSize: 320, weight: .heavy)
savePNG(img1, to: "Assets/SUMA_BW_Cohesive_Heavy320.png")

// 2. Black 320 (Ultra bold, maximum punch, pure black & white)
let img2 = renderCohesiveBWSUMA(size: 1024, fontSize: 320, weight: .black)
savePNG(img2, to: "Assets/SUMA_BW_Cohesive_Black320.png")

// 3. Black 350 (Extra large, dominant typography)
let img3 = renderCohesiveBWSUMA(size: 1024, fontSize: 350, weight: .black)
savePNG(img3, to: "Assets/SUMA_BW_Cohesive_Black350.png")

// 4. Black 320 with subtle square frame
let img4 = renderCohesiveBWSUMA(size: 1024, fontSize: 320, weight: .black, includeTileGuides: true)
savePNG(img4, to: "Assets/SUMA_BW_Framed_Square.png")
