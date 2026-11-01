import AppKit
import CoreText

func testMetrics() {
    let fontSize: CGFloat = 260
    let font = NSFont.systemFont(ofSize: fontSize, weight: .black)
    
    func getBounds(_ text: String) -> CGRect {
        let astr = NSAttributedString(string: text, attributes: [.font: font])
        let line = CTLineCreateWithAttributedString(astr)
        return CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    }
    
    let sBounds = getBounds("S")
    let uBounds = getBounds("U")
    let mBounds = getBounds("M")
    let aBounds = getBounds("A")
    
    print("S bounds:", sBounds)
    print("U bounds:", uBounds)
    print("M bounds:", mBounds)
    print("A bounds:", aBounds)
    
    let capHeight = font.capHeight
    print("Font capHeight:", capHeight)
}

testMetrics()
