import Testing

@testable import ThreeCurves

@Suite("Interpolations")
struct InterpolationsTests {
    @Test("CatmullRom")
    func catmullRom() {
        TestSupportSupport.expectClose(Interpolations.CatmullRom(0, 0, 1, 2, 3), 1)
        TestSupportSupport.expectClose(Interpolations.CatmullRom(0.5, 0, 1, 2, 3), 1.5)
        TestSupportSupport.expectClose(Interpolations.CatmullRom(1, 0, 1, 2, 3), 2)
    }

    @Test("QuadraticBezier")
    func quadraticBezier() {
        TestSupportSupport.expectClose(Interpolations.QuadraticBezier(0, 0, 1, 2), 0)
        TestSupportSupport.expectClose(Interpolations.QuadraticBezier(0.5, 0, 1, 2), 1)
        TestSupportSupport.expectClose(Interpolations.QuadraticBezier(1, 0, 1, 2), 2)
    }

    @Test("CubicBezier")
    func cubicBezier() {
        TestSupportSupport.expectClose(Interpolations.CubicBezier(0, 0, 1, 2, 3), 0)
        TestSupportSupport.expectClose(Interpolations.CubicBezier(0.5, 0, 1, 2, 3), 1.5)
        TestSupportSupport.expectClose(Interpolations.CubicBezier(1, 0, 1, 2, 3), 3)
    }
}
