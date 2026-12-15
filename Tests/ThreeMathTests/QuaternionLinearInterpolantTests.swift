import CoreGraphics
import Testing

@_spi(ThreeSwiftInternal) @testable import ThreeMath

@Suite("QuaternionLinearInterpolant")
struct QuaternionLinearInterpolantTests {
    @Test("Extending")
    func extending() {
        let object = QuaternionLinearInterpolant([], [1, 11, 2, 22, 3, 33], 2, [])
        let typed: any Interpolant = object
        #expect(typed.valueSize == 2)
    }

    @Test("Instancing")
    func instancing() {
        let object = QuaternionLinearInterpolant([], [1, 11, 2, 22, 3, 33], 2, [])
        #expect(object.valueSize == 2)
        #expect(object.resultBuffer == [])
        #expect(object.settings == nil)
    }

    @Test("evaluate")
    func evaluate() {
        var interpolant = QuaternionLinearInterpolant(
            [0, 1],
            [0, 0, 0, 1, 0, 0, 1, 0],
            4,
        )
        let result = interpolant.evaluate(0.5)
        let halfSqrt2 = Float(2).squareRoot() * 0.5
        TestSupportSupport.expectClose(result[0], 0)
        TestSupportSupport.expectClose(result[1], 0)
        TestSupportSupport.expectClose(result[2], halfSqrt2)
        TestSupportSupport.expectClose(result[3], halfSqrt2)

        let start = interpolant.evaluate(0)
        #expect(start == [0, 0, 0, 1])
        let end = interpolant.evaluate(1)
        #expect(end == [0, 0, 1, 0])
    }
}
