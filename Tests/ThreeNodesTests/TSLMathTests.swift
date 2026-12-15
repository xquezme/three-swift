import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL math operators and functions.
@MainActor
@Suite("TSLMath")
struct TSLMathTests {
    @Test("trigonometric functions at known angles")
    func trigonometricFunctions() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).sin()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: Float.pi / 2).sin()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: Float.pi).sin()), 0, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).cos()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: Float.pi).cos()), -1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: Float.pi / 3).cos()), 0.5, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: Float.pi / 4).tan()), 1, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).tan()), 0, 1e-6)
    }

    @Test("inverse trigonometric functions at domain boundaries")
    func inverseTrigonometricFunctions() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1).asin()), Float.pi / 2, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -1).asin()), -Float.pi / 2, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).asin()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1).acos()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -1).acos()), Float.pi, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).acos()), Float.pi / 2, 1e-5)
    }

    @Test("atan2-style quadrant handling")
    func atanQuadrants() throws {
        let cases: [(Float, Float)] = [
            (1, 1), (1, -1), (-1, -1), (-1, 1),
            (0, 1), (1, 0), (0, -1), (-1, 0),
        ]
        for (y, x) in cases {
            let expected = atan2(y, x)
            TSLTestSupportSupport.expectClose(
                try TSLTestGPU.float(ConstNode(float: y).atan(ConstNode(float: x))),
                expected,
                1e-5,
            )
        }
    }

    @Test("exponential and logarithmic functions")
    func exponentialAndLogarithmicFunctions() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).exp()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1).exp()), exp(Float(1)), 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1).log()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: exp(Float(1))).log()), 1, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 8).log2()), 3, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 3).exp2()), 8, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 4).sqrt()), 2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).sqrt()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 4).inverseSqrt()), 0.5, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0.25).inverseSqrt()), 2, 1e-4)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 2).pow(ConstNode(float: 10))),
            1024,
            1e-2,
        )
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 2).pow(ConstNode(float: 0))), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).pow(ConstNode(float: 5))), 0, 1e-6)
    }

    @Test("rounding functions at negative and fractional edge values")
    func roundingFunctions() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -1.5).floor()), -2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1.5).floor()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -1.5).ceil()), -1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1.5).ceil()), 2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -1.9).trunc()), -1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1.9).trunc()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -1.5).fract()), 0.5, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 2.25).fract()), 0.25, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 2.4).round()), 2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 2.6).round()), 3, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -2.4).round()), -2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -2.6).round()), -3, 1e-6)
    }

    @Test("sign and abs at zero and negative values")
    func signAndAbs() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).sign()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -5).sign()), -1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 5).sign()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -3.5).abs()), 3.5, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).abs()), 0, 1e-6)
    }

    @Test("min, max, clamp, and saturate")
    func minMaxClampSaturate() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 3).min(ConstNode(float: 1))), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 3).max(ConstNode(float: 1))), 3, 1e-6)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 5).clamp(ConstNode(float: 0), ConstNode(float: 1))),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: -5).clamp(ConstNode(float: 0), ConstNode(float: 1))),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.5).clamp(ConstNode(float: 0), ConstNode(float: 1))),
            0.5,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -5).saturate()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 5).saturate()), 1, 1e-6)
    }

    @Test("mix, step, and smoothstep")
    func mixStepSmoothstep() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0).mix(ConstNode(float: 10), ConstNode(float: 0.3))),
            3,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0).mix(ConstNode(float: 10), ConstNode(float: 1.5))),
            15,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0).mix(ConstNode(float: 10), ConstNode(float: -0.5))),
            -5,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.5).smoothstep(ConstNode(float: 0), ConstNode(float: 1))),
            0.5,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: -1).smoothstep(ConstNode(float: 0), ConstNode(float: 1))),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 2).smoothstep(ConstNode(float: 0), ConstNode(float: 1))),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.3).step(ConstNode(float: 0.5))),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.7).step(ConstNode(float: 0.5))),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.5).step(ConstNode(float: 0.5))),
            1,
            1e-6,
        )
    }

    @Test("reciprocal, degrees/radians, and constants")
    func reciprocalAndAngles() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 4).reciprocal()), 0.25, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0.25).reciprocal()), 4, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: Float.pi).degrees()), 180, 1e-3)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 180).radians()), Float.pi, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(TSL.PI), Float.pi, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(TSL.HALF_PI), Float.pi / 2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(TSL.TWO_PI), Float.pi * 2, 1e-5)
    }

    @Test("mod: integer truncated and float floored semantics diverge on negative operands")
    func modSemantics() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(mod(ConstNode(float: -5).toVar(), ConstNode(float: 3).toVar())),
            1,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(mod(ConstNode(float: 5).toVar(), ConstNode(float: -3).toVar())),
            -1,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(mod(ConstNode(int: -5).toVar(), ConstNode(int: 3).toVar())),
            -2,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(mod(ConstNode(int: 5).toVar(), ConstNode(int: -3).toVar())),
            2,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(mod(ConstNode(float: 5).toVar(), ConstNode(float: 3).toVar())),
            2,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(mod(ConstNode(int: 5).toVar(), ConstNode(int: 3).toVar())),
            2,
            1e-6,
        )
    }

    @Test("uint/int/float type-cast round trips")
    func typeCastRoundTrips() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(int: 5).uint().toInt()), 5, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(int: 7).float()), 7, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 7.9).toVar().int()), 7, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -7.9).toVar().int()), -7, 1e-6)
    }

    private func mod(_ a: Node, _ b: Node) -> Node {
        a.mod(b)
    }
}
