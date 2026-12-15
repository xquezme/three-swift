import Foundation
import Testing
import ThreeHelpers

@Suite("InspectorColorGrading")
struct InspectorColorGradingTests {
    @Test("Converts HSV and RGB and parses cube LUT files")
    func colorMath() {
        let hsv = RGBColor.rgbToHsv(1.0, 0.5, 0.25)
        let rgb = (hsv).toRGB()
        #expect(abs(rgb.r - 1.0) < 0.001)
        #expect(abs(rgb.g - 0.5) < 0.001)
        #expect(abs(rgb.b - 0.25) < 0.001)
        let cube = """
            TITLE "Test"
            LUT_3D_SIZE 2
            0.0 0.0 0.0
            1.0 0.0 0.0
            0.0 1.0 0.0
            1.0 1.0 0.0
            0.0 0.0 1.0
            1.0 0.0 1.0
            0.0 1.0 1.0
            1.0 1.0 1.0
            """
        let parsed = (cube).parseCubeFormat()
        #expect(parsed.size == 2)
        #expect(parsed.dataLines.count == 8)
        let sampled = (parsed.dataLines).sample3DLUT(r: 0.5, g: 0.5, b: 0.5, size: 2)
        #expect(sampled.r > 0)
        #expect(LUT_PRESETS.isEmpty == false)
        #expect(ColorGradingParams().exposure == 0)
    }
}
