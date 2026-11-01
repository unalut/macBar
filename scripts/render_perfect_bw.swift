import AppKit
import CoreGraphics
import CoreText

func renderPerfectBWSUMA(
    size: CGFloat,
    fontSize: CGFloat = 330,
    weight: NSFont.Weight = .black,
    pureBlackBg: Bool = true,
    rowGapScale: CGFloat = 1.0,
    colGapScale: CGFloat = 1.0
) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    guard let ctx = NSGraphicsContext.current?.cgContext else {
        image.unlockFocus()
        return image
    }
    
    let scale = size / 1024.0
    ctx.clear(CGRect(x: 0, y: 0, width: size, height: size))
    
    // Squircle specifications (macOS App Icon)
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
    
    // --- 1. macOS Drop Shadows (Pure Monochrome) ---
    ctx.saveGState()
    let deepShadow = NSColor.black.withAlphaComponent(0.65).cgColor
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
    
    // --- 2. Squircle Background: Pure Jet Black with Subtle Sheen ---
    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.clip()
    
    let colorSpace = CGColorSpaceCreateDeviceGray()
    let bgColors = [
        NSColor(white: 0.08, alpha: 1.0).cgColor,
        NSColor(white: 0.02, alpha: 1.0).cgColor,
        NSColor(white: 0.00, alpha: 1.0).cgColor
    ] as CFArray
    if let grad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 0.45, 1.0]) {
        ctx.drawLinearGradient(grad,
                               start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                               end: CGPoint(x: squircleRect.midX, y: squircleRect.minY),
                               options: [])
    }
    
    // Subtle top specular highlight (clean monochromatic glass reflection)
    let sheenColors = [
        NSColor(white: 1.0, alpha: 0.16).cgColor,
        NSColor(white: 1.0, alpha: 0.0).cgColor
    ] as CFArray
    if let sheenGrad = CGGradient(colorsSpace: colorSpace, colors: sheenColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(sheenGrad,
                               start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                               end: CGPoint(x: squircleRect.midX, y: squircleRect.maxY - 140 * scale),
                               options: [])
    }
    
    // Crisp inner stroke (pure white rim)
    ctx.setLineWidth(2.5 * scale)
    ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.22).cgColor)
    ctx.addPath(squirclePath)
    ctx.strokePath()
    
    // --- 3. Large, Bold, Ultra-Readable Letters: SU and MA ---
    let scaledFontSize = fontSize * scale
    let font = NSFont.systemFont(ofSize: scaledFontSize, weight: weight)
    
    func getGlyphPath(_ char: String) -> (CGPath, CGRect) {
        let astr = NSAttributedString(string: char, attributes: [.font: font])
        let line = CTLineCreateWithAttributedString(astr)
        let runs = CTLineGetGlyphRuns(line) as! [CTRun]
        let path = CGMutablePath()
        
        for run in runs {
            let glyphCount = CTRunGetGlyphCount(run)
            for i in 0..<glyphCount {
                var glyph = CGGlyph()
                CTRunGetGlyphs(run, CFRange(location: i, length: 1), &glyph)
                var pos = CGPoint.zero
                CTRunGetPositions(run, CFRange(location: i, length: 1), &pos)
                if let glyphPath = CTFontCreatePathForGlyph(font, glyph, nil) {
                    let t = CGAffineTransform(translationX: pos.x, y: pos.y)
                    path.addPath(glyphPath, transform: t)
                }
            }
        }
        return (path, path.boundingBoxOfPath)
    }
    
    let (sPath, sRect) = getGlyphPath("S")
    let (uPath, uRect) = getGlyphPath("U")
    let (mPath, mRect) = getGlyphPath("M")
    let (aPath, aRect) = getGlyphPath("A")
    
    // Notice:
    // To read clearly as:
    // ROW 1: "S  U"
    // ROW 2: "M  A"
    //
    // The letters in row 1 (S and U) must feel like a pair,
    // and row 2 (M and A) must feel like a pair.
    //
    // Let's set a cohesive letter gap:
    // M is wide (e.g. 260 pt), A is wide (235 pt).
    // Let gap between M and A be ~30 pt.
    // Then total width of MA = mRect.width + maGap + aRect.width.
    // S is ~200 pt, U is ~205 pt.
    // To make SU have the same total width as MA (flush square block):
    // suGap = (mRect.width + maGap + aRect.width) - (sRect.width + uRect.width).
    // This makes:
    // - Left edge of S flush with left edge of M!
    // - Right edge of U flush with right edge of A!
    // - Both rows form a solid, crisp square block!
    
    let baseMaGap: CGFloat = 32 * scale * colGapScale
    let totalRowWidth = mRect.width + baseMaGap + aRect.width
    let suGap = totalRowWidth - (sRect.width + uRect.width)
    
    let row1Height = max(sRect.height, uRect.height)
    let row2Height = max(mRect.height, aRect.height)
    
    // Row gap to make the entire 4-letter block a true 1:1 square:
    // totalHeight = row1Height + rowGap + row2Height = totalRowWidth
    let idealRowGap = max(24 * scale, (totalRowWidth - (row1Height + row2Height)) * rowGapScale)
    let totalBlockHeight = row1Height + idealRowGap + row2Height
    
    let blockOriginX = squircleRect.midX - totalRowWidth / 2.0
    let blockOriginY = squircleRect.midY - totalBlockHeight / 2.0
    
    // Coordinates:
    // Top row (SU):
    // S left edge = blockOriginX
    // U right edge = blockOriginX + totalRowWidth
    let sPosX = blockOriginX - sRect.minX
    let sPosY = blockOriginY + row2Height + idealRowGap - sRect.minY
    
    let uPosX = blockOriginX + sRect.width + suGap - uRect.minX
    let uPosY = blockOriginY + row2Height + idealRowGap - uRect.minY
    
    // Bottom row (MA):
    // M left edge = blockOriginX
    // A right edge = blockOriginX + totalRowWidth
    let mPosX = blockOriginX - mRect.minX
    let mPosY = blockOriginY - mRect.minY
    
    let aPosX = blockOriginX + mRect.width + baseMaGap - aRect.minX
    let aPosY = blockOriginY - aRect.minY
    
    // Draw pure solid white letters with subtle drop shadow for maximum crispness
    let drawGlyph = { (path: CGPath, dx: CGFloat, dy: CGFloat) in
        var t = CGAffineTransform(translationX: dx, y: dy)
        if let translated = path.copy(using: &t) {
            ctx.saveGState()
            // High-contrast shadow
            let shadow = NSColor.black.withAlphaComponent(0.8).cgColor
            ctx.setShadow(offset: CGSize(width: 0, height: -4 * scale), blur: 10 * scale, color: shadow)
            
            ctx.addPath(translated)
            ctx.setFillColor(NSColor.white.cgColor)
            ctx.fillPath()
            ctx.restoreGState()
        }
    }
    
    drawGlyph(sPath, sPosX, sPosY)
    drawGlyph(uPath, uPosX, uPosY)
    drawGlyph(mPath, mPosX, mPosY)
    drawGlyph(aPath, aPosX, aPosY)
    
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

// Variant 1: Bold (Heavy weight, font size 320) - Large, clean, balanced
let v1 = renderPerfectBWSUMA(size: 1024, fontSize: 320, weight: .heavy)
savePNG(v1, to: "Assets/SUMA_BW_FlushSquare_Heavy320.png")

// Variant 2: Ultra Bold (Black weight, font size 330) - Maximum readability and punch!
let v2 = renderPerfectBWSUMA(size: 1024, fontSize: 330, weight: .black)
savePNG(v2, to: "Assets/SUMA_BW_FlushSquare_Black330.png")

// Variant 3: Extra Large (Black weight, font size 355) - Dominant app icon
let v3 = renderPerfectBWSUMA(size: 1024, fontSize: 355, weight: .black)
savePNG(v3, to: "Assets/SUMA_BW_FlushSquare_Black355.png")
