import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL curve utilities and cube-root calculations.
@MainActor
@Suite("TSLCurveUtils")
struct TSLCurveUtilsTests {
    @Test("parabola maps [0,1] corners to 0 and the center to 1")
    func parabolaCurve() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0).parabola(ConstNode(float: 1))),
            0,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 1).parabola(ConstNode(float: 1))),
            0,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.5).parabola(ConstNode(float: 1))),
            1,
            1e-5,
        )

        let p25k1: Float = 0.75
        let p25k2: Float = 0.5625
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.25).parabola(ConstNode(float: 1))),
            p25k1,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.25).parabola(ConstNode(float: 2))),
            p25k2,
            1e-5,
        )
    }

    @Test("oscillators at known phases")
    func oscillators() throws {
        let sineAtZero: Float = 0
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).oscSine()), sineAtZero, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0.5).oscSine()), 1, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).oscSine()), 0, 1e-4)

        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0.2).oscSquare()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0.8).oscSquare()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1.2).oscSquare()), 0, 1e-6)

        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).oscTriangle()), 0, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0.5).oscTriangle()), 1, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0.25).oscTriangle()), 0.5, 1e-4)

        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0.3).oscSawtooth()), 0.3, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1.3).oscSawtooth()), 0.3, 1e-5)
    }

    @Test("float bit reinterpretation rounds trip and matches IEEE-754 patterns")
    func bitReinterpretationCasts() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 1.0).floatBitsToInt()),
            1_065_353_216,
            1,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 1.0).floatBitsToUint()),
            1_065_353_216,
            1,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: -2.0).floatBitsToInt()),
            -1_073_741_824,
            1,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3.140625).floatBitsToInt().intBitsToFloat()),
            3.140625,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: -7.5).floatBitsToUint().uintBitsToFloat()),
            -7.5,
            1e-5,
        )
    }

    @Test("cbrt matches the signed cube root")
    func cbrtValues() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 8).cbrt()), 2, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -8).cbrt()), -2, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).cbrt()), 0, 1e-6)
    }
}
