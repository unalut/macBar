import AppKit
import CoreGraphics
import CoreText

func renderBlackWhiteSUMA(
    size: CGFloat,
    fontSize: CGFloat = 310,
    weight: NSFont.Weight = .black,
    pureBlackBg: Bool = true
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
    
    // --- 1. macOS Drop Shadows (Monochrome black) ---
    ctx.saveGState()
    let deepShadow = NSColor.black.withAlphaComponent(0.55).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -22 * scale), blur: 36 * scale, color: deepShadow)
    ctx.addPath(squirclePath)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()
    
    ctx.saveGState()
    let ambientShadow = NSColor.black.withAlphaComponent(0.3).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -5 * scale), blur: 12 * scale, color: ambientShadow)
    ctx.addPath(squirclePath)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()
    
    // --- 2. Squircle Clip & Pure Black Monochrome Background ---
    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.clip()
    
    let colorSpace = CGColorSpaceCreateDeviceGray()
    
    if pureBlackBg {
        // Deep pure black (#050505 to #000000) for highest possible contrast
        let colors = [
            NSColor(white: 0.08, alpha: 1.0).cgColor,
            NSColor(white: 0.02, alpha: 1.0).cgColor,
            NSColor(white: 0.0, alpha: 1.0).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 0.45, 1.0]) {
            ctx.drawLinearGradient(grad,
                                   start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                                   end: CGPoint(x: squircleRect.midX, y: squircleRect.minY),
                                   options: [])
        }
    } else {
        // Dark Carbon Black with subtle sheen
        let colors = [
            NSColor(white: 0.12, alpha: 1.0).cgColor,
            NSColor(white: 0.04, alpha: 1.0).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0]) {
            ctx.drawLinearGradient(grad,
                                   start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                                   end: CGPoint(x: squircleRect.midX, y: squircleRect.minY),
                                   options: [])
        }
    }
    
    // Subtle top monochrome specular highlight (clean glass edge)
    let sheenColors = [
        NSColor(white: 1.0, alpha: 0.14).cgColor,
        NSColor(white: 1.0, alpha: 0.0).cgColor
    ] as CFArray
    if let sheenGrad = CGGradient(colorsSpace: colorSpace, colors: sheenColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(sheenGrad,
                               start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                               end: CGPoint(x: squircleRect.midX, y: squircleRect.maxY - 140 * scale),
                               options: [])
    }
    
    // Inner crisp stroke (monochrome white 20% opacity)
    ctx.setLineWidth(2.5 * scale)
    ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.22).cgColor)
    ctx.addPath(squirclePath)
    ctx.strokePath()
    
    // --- 3. Render Large, Ultra-Bold SUMA Letters ---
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
    
    let leftWidth = max(sRect.width, mRect.width)
    let rightWidth = max(uRect.width, aRect.width)
    let topHeight = max(sRect.height, uRect.height)
    let bottomHeight = max(mRect.height, aRect.height)
    
    // Gap between columns and rows - tightly calibrated for maximum readability & square feel
    let colGap: CGFloat = 36 * scale
    let totalBlockWidth = leftWidth + colGap + rightWidth
    
    // To make the outer shape a balanced square:
    let rowGap: CGFloat = max(20 * scale, totalBlockWidth - (topHeight + bottomHeight))
    let totalBlockHeight = topHeight + rowGap + bottomHeight
    
    let blockOriginX = squircleRect.midX - totalBlockWidth / 2.0
    let blockOriginY = squircleRect.midY - totalBlockHeight / 2.0
    
    let leftColCenterX = blockOriginX + leftWidth / 2.0
    let rightColCenterX = blockOriginX + leftWidth + colGap + rightWidth / 2.0
    
    let sPosX = leftColCenterX - sRect.midX
    let sPosY = blockOriginY + bottomHeight + rowGap + (topHeight - sRect.height) / 2.0 - sRect.minY
    
    let uPosX = rightColCenterX - uRect.midX
    let uPosY = blockOriginY + bottomHeight + rowGap + (topHeight - uRect.height) / 2.0 - uRect.minY
    
    let mPosX = leftColCenterX - mRect.midX
    let mPosY = blockOriginY + (bottomHeight - mRect.height) / 2.0 - mRect.minY
    
    let aPosX = rightColCenterX - aRect.midX
    let aPosY = blockOriginY + (bottomHeight - aRect.height) / 2.0 - aRect.minY
    
    // Render crisp pure white letters
    let renderLetter = { (path: CGPath, dx: CGFloat, dy: CGFloat) in
        var t = CGAffineTransform(translationX: dx, y: dy)
        if let translated = path.copy(using: &t) {
            // Subtle crisp drop shadow behind letters for depth on dark background
            ctx.saveGState()
            let shadow = NSColor.black.withAlphaComponent(0.6).cgColor
            ctx.setShadow(offset: CGSize(width: 0, height: -4 * scale), blur: 8 * scale, color: shadow)
            
            ctx.addPath(translated)
            ctx.setFillColor(NSColor.white.cgColor)
            ctx.fillPath()
            ctx.restoreGState()
        }
    }
    
    renderLetter(sPath, sPosX, sPosY)
    renderLetter(uPath, uPosX, uPosY)
    renderLetter(mPath, mPosX, mPosY)
    renderLetter(aPath, aPosX, aPosY)
    
    ctx.restoreGState() // restore squircle clip
    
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

// Option A: Bold / Heavy at fontSize 310 (Very bold, crisp)
let optA = renderBlackWhiteSUMA(size: 1024, fontSize: 310, weight: .heavy)
savePNG(optA, to: "Assets/SUMA_BW_Heavy_310.png")

// Option B: Black weight at fontSize 310 (Ultra bold, maximum punch & readability)
let optB = renderBlackWhiteSUMA(size: 1024, fontSize: 310, weight: .black)
savePNG(optB, to: "Assets/SUMA_BW_Black_310.png")

// Option C: Ultra-large fontSize 335 (Fills the squircle, maximum visibility even at tiny sizes)
let optC = renderBlackWhiteSUMA(size: 1024, fontSize: 335, weight: .black)
savePNG(optC, to: "Assets/SUMA_BW_Ultra_335.png")
