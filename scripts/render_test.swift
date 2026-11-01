import AppKit
import CoreGraphics
import CoreText

func renderSUMALogo(size: CGFloat) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    guard let ctx = NSGraphicsContext.current?.cgContext else {
        image.unlockFocus()
        return image
    }
    
    let scale = size / 1024.0
    
    // Clear background
    ctx.clear(CGRect(x: 0, y: 0, width: size, height: size))
    
    // Squircle Dimensions (Standard macOS Big Sur+ Icon Grid)
    // 824x824 centered in 1024x1024
    let squircleSize: CGFloat = 824 * scale
    let squircleOrigin = (size - squircleSize) / 2.0
    let squircleRect = CGRect(x: squircleOrigin, y: squircleOrigin, width: squircleSize, height: squircleSize)
    let cornerRadius: CGFloat = 185 * scale
    
    // Drop shadow
    ctx.saveGState()
    let shadowColor = NSColor.black.withAlphaComponent(0.35).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -18 * scale), blur: 32 * scale, color: shadowColor)
    
    let squirclePath = CGPath(roundedRect: squircleRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)
    ctx.addPath(squirclePath)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()
    
    // Ambient subtle shadow
    ctx.saveGState()
    let ambientColor = NSColor.black.withAlphaComponent(0.2).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -4 * scale), blur: 10 * scale, color: ambientColor)
    ctx.addPath(squirclePath)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()
    
    // Background Gradient: Premium deep carbon / midnight slate
    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.clip()
    
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bgColors = [
        NSColor(red: 0.14, green: 0.16, blue: 0.22, alpha: 1.0).cgColor,  // Top-left: subtle indigo obsidian
        NSColor(red: 0.08, green: 0.09, blue: 0.13, alpha: 1.0).cgColor,  // Middle
        NSColor(red: 0.04, green: 0.04, blue: 0.06, alpha: 1.0).cgColor   // Bottom: deep carbon
    ] as CFArray
    let bgLocations: [CGFloat] = [0.0, 0.55, 1.0]
    if let bgGradient = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: bgLocations) {
        ctx.drawLinearGradient(
            bgGradient,
            start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
            end: CGPoint(x: squircleRect.midX, y: squircleRect.minY),
            options: []
        )
    }
    
    // Subtle top specular highlight / radial sheen
    let sheenColors = [
        NSColor(white: 1.0, alpha: 0.12).cgColor,
        NSColor(white: 1.0, alpha: 0.0).cgColor
    ] as CFArray
    if let sheenGradient = CGGradient(colorsSpace: colorSpace, colors: sheenColors, locations: [0.0, 1.0]) {
        ctx.drawRadialGradient(
            sheenGradient,
            startCenter: CGPoint(x: squircleRect.midX, y: squircleRect.maxY - 40 * scale),
            startRadius: 10 * scale,
            endCenter: CGPoint(x: squircleRect.midX, y: squircleRect.maxY - 40 * scale),
            endRadius: squircleSize * 0.75,
            options: []
        )
    }
    
    // Inner fine border / rim light
    ctx.setLineWidth(2.5 * scale)
    ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.16).cgColor)
    ctx.addPath(squirclePath)
    ctx.strokePath()
    
    // Now draw the SUMA letters:
    // S U
    // M A
    // in a clean, balanced square arrangement
    let fontSize: CGFloat = 260 * scale
    let font = NSFont.systemFont(ofSize: fontSize, weight: .heavy)
    
    let textAttributes: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: NSColor.white
    ]
    
    // We want the 4 letters to sit inside a square grid centered in squircleRect
    // Let's measure each letter
    let letters = ["S", "U", "M", "A"]
    var letterSizes: [String: CGSize] = [:]
    for l in letters {
        let str = NSAttributedString(string: l, attributes: textAttributes)
        letterSizes[l] = str.size()
    }
    
    // Distance between columns and rows
    let colGap: CGFloat = 45 * scale
    let rowGap: CGFloat = 32 * scale
    
    // Let's compute quadrant centers relative to center
    let centerX = squircleRect.midX
    let centerY = squircleRect.midY
    
    // Measure bounding boxes
    let sSize = letterSizes["S"]!
    let uSize = letterSizes["U"]!
    let mSize = letterSizes["M"]!
    let aSize = letterSizes["A"]!
    
    let leftColWidth = max(sSize.width, mSize.width)
    let rightColWidth = max(uSize.width, aSize.width)
    let totalTextWidth = leftColWidth + colGap + rightColWidth
    
    let topRowHeight = max(sSize.height, uSize.height)
    let bottomRowHeight = max(mSize.height, aSize.height)
    let totalTextHeight = topRowHeight + rowGap + bottomRowHeight
    
    let startX = centerX - totalTextWidth / 2.0
    let startY = centerY - totalTextHeight / 2.0
    
    // In CoreGraphics flipped or standard AppKit: lockFocus has origin at bottom-left
    // Bottom row: M (left), A (right)
    // Top row: S (left), U (right)
    
    let mOrigin = CGPoint(
        x: startX + (leftColWidth - mSize.width) / 2.0,
        y: startY
    )
    let aOrigin = CGPoint(
        x: startX + leftColWidth + colGap + (rightColWidth - aSize.width) / 2.0,
        y: startY
    )
    let sOrigin = CGPoint(
        x: startX + (leftColWidth - sSize.width) / 2.0,
        y: startY + bottomRowHeight + rowGap
    )
    let uOrigin = CGPoint(
        x: startX + leftColWidth + colGap + (rightColWidth - uSize.width) / 2.0,
        y: startY + bottomRowHeight + rowGap
    )
    
    // Draw letters with subtle soft glow / shadow for depth
    ctx.saveGState()
    let letterGlow = NSColor(red: 0.35, green: 0.6, blue: 1.0, alpha: 0.3).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -2 * scale), blur: 12 * scale, color: letterGlow)
    
    // We can render letters with a clean crisp gradient: pure white to slight silver/cool white
    let drawLetter = { (letter: String, origin: CGPoint) in
        let astr = NSAttributedString(string: letter, attributes: textAttributes)
        astr.draw(at: origin)
    }
    
    drawLetter("S", sOrigin)
    drawLetter("U", uOrigin)
    drawLetter("M", mOrigin)
    drawLetter("A", aOrigin)
    ctx.restoreGState()
    
    ctx.restoreGState() // restore squircle clip
    
    image.unlockFocus()
    return image
}

let img = renderSUMALogo(size: 1024)
if let tiff = img.tiffRepresentation,
   let rep = NSBitmapImageRep(data: tiff),
   let pngData = rep.representation(using: .png, properties: [:]) {
    let outUrl = URL(fileURLWithPath: "Assets/SUMA_preview.png")
    try? pngData.write(to: outUrl)
    print("Rendered Assets/SUMA_preview.png")
}
