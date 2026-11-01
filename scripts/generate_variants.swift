import AppKit
import CoreGraphics
import CoreText

enum DesignStyle {
    case obsidianGlow     // Deep midnight graphite, subtle blue/cyan rim & letter glow
    case titaniumMono     // Apple space gray titanium, pure crisp white letters
    case vibrantGradient  // Deep indigo/violet gradient, crisp white letters
    case frostedSquareTile// Subtle 2x2 soft quadrant tiles inside squircle
}

func createSUMALogo(
    size: CGFloat,
    style: DesignStyle,
    useRoundedFont: Bool = false
) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    guard let ctx = NSGraphicsContext.current?.cgContext else {
        image.unlockFocus()
        return image
    }
    
    let scale = size / 1024.0
    ctx.clear(CGRect(x: 0, y: 0, width: size, height: size))
    
    // Squircle specifications (standard macOS App Icon)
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
    
    // --- 1. macOS Drop Shadows ---
    ctx.saveGState()
    let deepShadow = NSColor.black.withAlphaComponent(0.42).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -22 * scale), blur: 36 * scale, color: deepShadow)
    ctx.addPath(squirclePath)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()
    
    ctx.saveGState()
    let ambientShadow = NSColor.black.withAlphaComponent(0.25).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -5 * scale), blur: 12 * scale, color: ambientShadow)
    ctx.addPath(squirclePath)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()
    
    // --- 2. Squircle Clip & Background Gradient ---
    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.clip()
    
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    
    switch style {
    case .obsidianGlow:
        // Ultra-luxurious Obsidian Slate
        let colors = [
            NSColor(red: 0.13, green: 0.15, blue: 0.20, alpha: 1.0).cgColor,
            NSColor(red: 0.08, green: 0.09, blue: 0.13, alpha: 1.0).cgColor,
            NSColor(red: 0.04, green: 0.04, blue: 0.06, alpha: 1.0).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 0.5, 1.0]) {
            ctx.drawLinearGradient(grad,
                                   start: CGPoint(x: squircleRect.minX, y: squircleRect.maxY),
                                   end: CGPoint(x: squircleRect.maxX, y: squircleRect.minY),
                                   options: [])
        }
        
        // Subtle ambient radial glow behind letters
        let radialColors = [
            NSColor(red: 0.25, green: 0.45, blue: 0.95, alpha: 0.16).cgColor,
            NSColor(red: 0.1, green: 0.2, blue: 0.5, alpha: 0.0).cgColor
        ] as CFArray
        if let radGrad = CGGradient(colorsSpace: colorSpace, colors: radialColors, locations: [0.0, 1.0]) {
            ctx.drawRadialGradient(radGrad,
                                   startCenter: CGPoint(x: squircleRect.midX, y: squircleRect.midY),
                                   startRadius: 20 * scale,
                                   endCenter: CGPoint(x: squircleRect.midX, y: squircleRect.midY),
                                   endRadius: 400 * scale,
                                   options: [])
        }

    case .titaniumMono:
        // Space Black / Titanium Minimal
        let colors = [
            NSColor(red: 0.16, green: 0.16, blue: 0.18, alpha: 1.0).cgColor,
            NSColor(red: 0.09, green: 0.09, blue: 0.10, alpha: 1.0).cgColor,
            NSColor(red: 0.05, green: 0.05, blue: 0.05, alpha: 1.0).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 0.6, 1.0]) {
            ctx.drawLinearGradient(grad,
                                   start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                                   end: CGPoint(x: squircleRect.midX, y: squircleRect.minY),
                                   options: [])
        }

    case .vibrantGradient:
        // Apple Pro Dark Indigo to Deep Violet
        let colors = [
            NSColor(red: 0.18, green: 0.14, blue: 0.32, alpha: 1.0).cgColor,
            NSColor(red: 0.10, green: 0.09, blue: 0.22, alpha: 1.0).cgColor,
            NSColor(red: 0.04, green: 0.04, blue: 0.10, alpha: 1.0).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 0.55, 1.0]) {
            ctx.drawLinearGradient(grad,
                                   start: CGPoint(x: squircleRect.minX, y: squircleRect.maxY),
                                   end: CGPoint(x: squircleRect.maxX, y: squircleRect.minY),
                                   options: [])
        }
        
    case .frostedSquareTile:
        // Obsidian background with subtle 2x2 frosted square grid
        let colors = [
            NSColor(red: 0.12, green: 0.14, blue: 0.18, alpha: 1.0).cgColor,
            NSColor(red: 0.06, green: 0.07, blue: 0.10, alpha: 1.0).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0]) {
            ctx.drawLinearGradient(grad,
                                   start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                                   end: CGPoint(x: squircleRect.midX, y: squircleRect.minY),
                                   options: [])
        }
    }
    
    // Top specular sheen
    let sheenColors = [
        NSColor(white: 1.0, alpha: 0.14).cgColor,
        NSColor(white: 1.0, alpha: 0.0).cgColor
    ] as CFArray
    if let sheenGrad = CGGradient(colorsSpace: colorSpace, colors: sheenColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(sheenGrad,
                               start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                               end: CGPoint(x: squircleRect.midX, y: squircleRect.maxY - 120 * scale),
                               options: [])
    }
    
    // --- 3. Inner border / rim ---
    ctx.setLineWidth(2.0 * scale)
    ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.18).cgColor)
    ctx.addPath(squirclePath)
    ctx.strokePath()
    
    // --- 4. Render SUMA Letters in a True Square Block ---
    // Typography setup
    let baseFontSize: CGFloat = 230 * scale
    let font: NSFont
    if useRoundedFont,
       let desc = NSFont.systemFont(ofSize: baseFontSize, weight: .bold).fontDescriptor.withDesign(.rounded),
       let rFont = NSFont(descriptor: desc, size: baseFontSize) {
        font = rFont
    } else {
        font = NSFont.systemFont(ofSize: baseFontSize, weight: .heavy)
    }
    
    func getGlyphPath(_ char: String) -> (CGPath, CGRect) {
        let astr = NSAttributedString(string: char, attributes: [.font: font])
        let line = CTLineCreateWithAttributedString(astr)
        let runs = CTLineGetGlyphRuns(line) as! [CTRun]
        let path = CGMutablePath()
        var fullRect = CGRect.null
        
        for run in runs {
            let glyphCount = CTRunGetGlyphCount(run)
            for i in 0..<glyphCount {
                var glyph = CGGlyph()
                CTRunGetGlyphs(run, CFRange(location: i, length: 1), &glyph)
                var pos = CGPoint.zero
                CTRunGetPositions(run, CFRange(location: i, length: 1), &pos)
                if let glyphPath = CTFontCreatePathForGlyph(font, glyph, nil) {
                    var t = CGAffineTransform(translationX: pos.x, y: pos.y)
                    path.addPath(glyphPath, transform: t)
                }
            }
        }
        fullRect = path.boundingBoxOfPath
        return (path, fullRect)
    }
    
    let (sPath, sRect) = getGlyphPath("S")
    let (uPath, uRect) = getGlyphPath("U")
    let (mPath, mRect) = getGlyphPath("M")
    let (aPath, aRect) = getGlyphPath("A")
    
    // We want to construct a square 2x2 layout:
    // Left column: S (top), M (bottom)
    // Right column: U (top), A (bottom)
    //
    // Let's create an ideal square bounding box:
    // Width = Height = targetSquareSize
    let targetSquareSize: CGFloat = 490 * scale
    
    // Left col width: max(sRect.width, mRect.width)
    // Right col width: max(uRect.width, aRect.width)
    let leftWidth = max(sRect.width, mRect.width)
    let rightWidth = max(uRect.width, aRect.width)
    
    // Top row height: max(sRect.height, uRect.height)
    // Bottom row height: max(mRect.height, aRect.height)
    let topHeight = max(sRect.height, uRect.height)
    let bottomHeight = max(mRect.height, aRect.height)
    
    // Column gap to make total width = targetSquareSize
    let colGap = max(30 * scale, targetSquareSize - (leftWidth + rightWidth))
    let totalBlockWidth = leftWidth + colGap + rightWidth
    
    // Row gap to make total height = totalBlockWidth (1:1 square!)
    let rowGap = max(24 * scale, totalBlockWidth - (topHeight + bottomHeight))
    let totalBlockHeight = topHeight + rowGap + bottomHeight
    
    let blockOriginX = squircleRect.midX - totalBlockWidth / 2.0
    let blockOriginY = squircleRect.midY - totalBlockHeight / 2.0
    
    // Positions:
    // Bottom row: M & A (y = blockOriginY)
    // Top row: S & U (y = blockOriginY + bottomHeight + rowGap)
    
    // Left column: center S horizontally over left column, center M horizontally
    // Or left-align them nicely:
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
    
    // Optional: Draw subtle soft rounded tile background for each quadrant if style is frostedSquareTile
    if style == .frostedSquareTile {
        let tilePad: CGFloat = 16 * scale
        let tileRadius: CGFloat = 20 * scale
        let tiles = [
            CGRect(x: blockOriginX - tilePad, y: blockOriginY + bottomHeight + rowGap - tilePad, width: leftWidth + tilePad * 2, height: topHeight + tilePad * 2),
            CGRect(x: blockOriginX + leftWidth + colGap - tilePad, y: blockOriginY + bottomHeight + rowGap - tilePad, width: rightWidth + tilePad * 2, height: topHeight + tilePad * 2),
            CGRect(x: blockOriginX - tilePad, y: blockOriginY - tilePad, width: leftWidth + tilePad * 2, height: bottomHeight + tilePad * 2),
            CGRect(x: blockOriginX + leftWidth + colGap - tilePad, y: blockOriginY - tilePad, width: rightWidth + tilePad * 2, height: bottomHeight + tilePad * 2)
        ]
        for tile in tiles {
            let tp = CGPath(roundedRect: tile, cornerWidth: tileRadius, cornerHeight: tileRadius, transform: nil)
            ctx.setFillColor(NSColor(white: 1.0, alpha: 0.05).cgColor)
            ctx.addPath(tp)
            ctx.fillPath()
            ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.08).cgColor)
            ctx.setLineWidth(1.5 * scale)
            ctx.addPath(tp)
            ctx.strokePath()
        }
    }
    
    // Draw letters with high-end dual-layer lighting
    let renderLetterPath = { (path: CGPath, dx: CGFloat, dy: CGFloat) in
        var t = CGAffineTransform(translationX: dx, y: dy)
        if let translated = path.copy(using: &t) {
            // Letter shadow / depth
            ctx.saveGState()
            let letterShadow = NSColor.black.withAlphaComponent(0.45).cgColor
            ctx.setShadow(offset: CGSize(width: 0, height: -3 * scale), blur: 8 * scale, color: letterShadow)
            
            // Draw crisp white letter
            ctx.addPath(translated)
            ctx.setFillColor(NSColor(white: 0.98, alpha: 1.0).cgColor)
            ctx.fillPath()
            ctx.restoreGState()
            
            // Letter subtle vertical gradient sheen
            ctx.saveGState()
            ctx.addPath(translated)
            ctx.clip()
            let letColors = [
                NSColor(white: 1.0, alpha: 1.0).cgColor,
                NSColor(white: 0.90, alpha: 1.0).cgColor
            ] as CFArray
            if let lgrad = CGGradient(colorsSpace: colorSpace, colors: letColors, locations: [0.0, 1.0]) {
                let bounds = translated.boundingBoxOfPath
                ctx.drawLinearGradient(lgrad,
                                       start: CGPoint(x: bounds.midX, y: bounds.maxY),
                                       end: CGPoint(x: bounds.midX, y: bounds.minY),
                                       options: [])
            }
            ctx.restoreGState()
        }
    }
    
    renderLetterPath(sPath, sPosX, sPosY)
    renderLetterPath(uPath, uPosX, uPosY)
    renderLetterPath(mPath, mPosX, mPosY)
    renderLetterPath(aPath, aPosX, aPosY)
    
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

// Generate the variants
let v1 = createSUMALogo(size: 1024, style: .obsidianGlow, useRoundedFont: false)
savePNG(v1, to: "Assets/SUMA_obsidian_bold.png")

let v2 = createSUMALogo(size: 1024, style: .obsidianGlow, useRoundedFont: true)
savePNG(v2, to: "Assets/SUMA_obsidian_rounded.png")

let v3 = createSUMALogo(size: 1024, style: .titaniumMono, useRoundedFont: false)
savePNG(v3, to: "Assets/SUMA_titanium_mono.png")

let v4 = createSUMALogo(size: 1024, style: .vibrantGradient, useRoundedFont: false)
savePNG(v4, to: "Assets/SUMA_electric_indigo.png")
