import AppKit
import CoreGraphics

enum TargetStyle {
    case lightMode // White background, Black graphics, Red center dot
    case darkMode  // Black background, White graphics, Red center dot
}

func renderTargetIcon(
    size: CGFloat,
    style: TargetStyle,
    targetScale: CGFloat = 1.0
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
    
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    
    // --- 1. macOS Drop Shadows ---
    ctx.saveGState()
    if style == .lightMode {
        let deepShadow = NSColor.black.withAlphaComponent(0.22).cgColor
        ctx.setShadow(offset: CGSize(width: 0, height: -20 * scale), blur: 32 * scale, color: deepShadow)
    } else {
        let deepShadow = NSColor.black.withAlphaComponent(0.65).cgColor
        ctx.setShadow(offset: CGSize(width: 0, height: -22 * scale), blur: 36 * scale, color: deepShadow)
    }
    ctx.addPath(squirclePath)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()
    
    ctx.saveGState()
    let ambientShadow = NSColor.black.withAlphaComponent(style == .lightMode ? 0.10 : 0.35).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: -5 * scale), blur: 12 * scale, color: ambientShadow)
    ctx.addPath(squirclePath)
    ctx.setFillColor(NSColor.black.cgColor)
    ctx.fillPath()
    ctx.restoreGState()
    
    // --- 2. Squircle Background ---
    ctx.saveGState()
    ctx.addPath(squirclePath)
    ctx.clip()
    
    if style == .lightMode {
        // High-end Apple Ceramic White / Pure White with delicate subtle gradient
        let bgColors = [
            NSColor(white: 1.0, alpha: 1.0).cgColor,
            NSColor(red: 0.97, green: 0.97, blue: 0.98, alpha: 1.0).cgColor,
            NSColor(red: 0.93, green: 0.93, blue: 0.95, alpha: 1.0).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 0.55, 1.0]) {
            ctx.drawLinearGradient(grad,
                                   start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                                   end: CGPoint(x: squircleRect.midX, y: squircleRect.minY),
                                   options: [])
        }
        
        // Fine rim border for light mode
        ctx.setLineWidth(2.5 * scale)
        ctx.setStrokeColor(NSColor(white: 0.0, alpha: 0.09).cgColor)
        ctx.addPath(squirclePath)
        ctx.strokePath()
    } else {
        // Pure deep obsidian / jet black gradient
        let bgColors = [
            NSColor(red: 0.12, green: 0.13, blue: 0.16, alpha: 1.0).cgColor,
            NSColor(red: 0.06, green: 0.07, blue: 0.09, alpha: 1.0).cgColor,
            NSColor(red: 0.01, green: 0.01, blue: 0.02, alpha: 1.0).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 0.45, 1.0]) {
            ctx.drawLinearGradient(grad,
                                   start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                                   end: CGPoint(x: squircleRect.midX, y: squircleRect.minY),
                                   options: [])
        }
        
        // Top glass sheen
        let sheenColors = [
            NSColor(white: 1.0, alpha: 0.16).cgColor,
            NSColor(white: 1.0, alpha: 0.0).cgColor
        ] as CFArray
        if let sheenGrad = CGGradient(colorsSpace: colorSpace, colors: sheenColors, locations: [0.0, 1.0]) {
            ctx.drawLinearGradient(sheenGrad,
                                   start: CGPoint(x: squircleRect.midX, y: squircleRect.maxY),
                                   end: CGPoint(x: squircleRect.midX, y: squircleRect.maxY - 130 * scale),
                                   options: [])
        }
        
        // Fine rim border for dark mode
        ctx.setLineWidth(2.5 * scale)
        ctx.setStrokeColor(NSColor(white: 1.0, alpha: 0.22).cgColor)
        ctx.addPath(squirclePath)
        ctx.strokePath()
    }
    
    // --- 3. Geometric Target Symbol ---
    let cx = squircleRect.midX
    let cy = squircleRect.midY
    
    // Calibrated dimensions matching the user's reference image:
    let rMax: CGFloat = 280 * scale * targetScale // Total outer tip radius
    let rRing: CGFloat = rMax * (60.0 / 77.0)      // ~218 * scale
    let ringStrokeWidth: CGFloat = rMax * (14.0 / 77.0) // ~51 * scale
    let rInnerStart: CGFloat = rMax * (31.5 / 77.0) // ~114 * scale
    let rDot: CGFloat = rMax * (6.0 / 77.0)        // ~22 * scale
    let armWidth: CGFloat = ringStrokeWidth
    
    let graphicColor: CGColor
    if style == .lightMode {
        graphicColor = NSColor(red: 0.10, green: 0.10, blue: 0.12, alpha: 1.0).cgColor // Deep rich black
    } else {
        graphicColor = NSColor(white: 0.98, alpha: 1.0).cgColor // Crisp pure white
    }
    
    // Apple vibrant Red: #FF3B30
    let redDotColor = NSColor(red: 1.0, green: 0.231, blue: 0.188, alpha: 1.0).cgColor
    
    // A. Draw Ring
    ctx.saveGState()
    if style == .darkMode {
        ctx.setShadow(offset: CGSize(width: 0, height: -3 * scale), blur: 8 * scale, color: NSColor.black.withAlphaComponent(0.6).cgColor)
    } else {
        ctx.setShadow(offset: CGSize(width: 0, height: -2 * scale), blur: 5 * scale, color: NSColor.black.withAlphaComponent(0.12).cgColor)
    }
    
    ctx.setStrokeColor(graphicColor)
    ctx.setLineWidth(ringStrokeWidth)
    ctx.addArc(center: CGPoint(x: cx, y: cy), radius: rRing, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.strokePath()
    ctx.restoreGState()
    
    // B. Draw the 4 Cross Arms: Flat inner end, Rounded outer protrusion
    let drawArm = { (angle: CGFloat) in
        ctx.saveGState()
        if style == .darkMode {
            ctx.setShadow(offset: CGSize(width: 0, height: -3 * scale), blur: 8 * scale, color: NSColor.black.withAlphaComponent(0.6).cgColor)
        } else {
            ctx.setShadow(offset: CGSize(width: 0, height: -2 * scale), blur: 5 * scale, color: NSColor.black.withAlphaComponent(0.12).cgColor)
        }
        
        ctx.translateBy(x: cx, y: cy)
        ctx.rotate(by: angle)
        
        let path = CGMutablePath()
        let halfWidth = armWidth / 2.0
        let roundCenter = rMax - halfWidth
        
        // Start at inner flat bottom corner
        path.move(to: CGPoint(x: rInnerStart, y: -halfWidth))
        // Line to outer start of round cap
        path.addLine(to: CGPoint(x: roundCenter, y: -halfWidth))
        // Outer round cap arc (radius = halfWidth)
        path.addArc(center: CGPoint(x: roundCenter, y: 0),
                    radius: halfWidth,
                    startAngle: -.pi / 2.0,
                    endAngle: .pi / 2.0,
                    clockwise: false)
        // Line back to inner flat top corner
        path.addLine(to: CGPoint(x: rInnerStart, y: halfWidth))
        // Close inner flat edge
        path.closeSubpath()
        
        ctx.setFillColor(graphicColor)
        ctx.addPath(path)
        ctx.fillPath()
        ctx.restoreGState()
    }
    
    drawArm(0)               // Right
    drawArm(.pi / 2.0)       // Top
    drawArm(.pi)             // Left
    drawArm(.pi * 3.0 / 2.0) // Bottom
    
    // C. Draw Center Red Dot
    ctx.saveGState()
    let dotGlow = NSColor(red: 1.0, green: 0.23, blue: 0.19, alpha: 0.4).cgColor
    ctx.setShadow(offset: CGSize(width: 0, height: 0), blur: 6 * scale, color: dotGlow)
    ctx.setFillColor(redDotColor)
    ctx.addArc(center: CGPoint(x: cx, y: cy), radius: rDot, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.fillPath()
    ctx.restoreGState()
    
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

// Generate Light Mode (White background, black graphic, red center dot)
let lightImg = renderTargetIcon(size: 1024, style: .lightMode)
savePNG(lightImg, to: "Assets/Target_Light_Mode.png")

// Generate Dark Mode (Black background, white graphic, red center dot)
let darkImg = renderTargetIcon(size: 1024, style: .darkMode)
savePNG(darkImg, to: "Assets/Target_Dark_Mode.png")
