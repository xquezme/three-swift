import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL math helpers and edge cases.
@MainActor
@Suite("TSLMathExtra")
struct TSLMathExtraTests {
    @Test("hyperbolic and inverse hyperbolic functions")
    func hyperbolicFunctions() throws {
        let e = exp(Float(1))
        let sinhOne = (e - 1 / e) / 2
        let coshOne = (e + 1 / e) / 2

        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).sinh()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1).sinh()), sinhOne, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).cosh()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1).cosh()), coshOne, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).tanh()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 20).tanh()), 1, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -20).tanh()), -1, 1e-4)

        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: sinhOne).asinh()), 1, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: coshOne).acosh()), 1, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1).acosh()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).atanh()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0.5).atanh()), log(Float(3)) / 2, 1e-4)
    }

    @Test("power/root helpers and vector-reduction shorthands")
    func powerHelpersAndReductions() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 3).pow2()), 9, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 3).pow3()), 27, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 3).pow4()), 81, 1e-3)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -2).pow2()), 4, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 27).cbrt()), 3, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: -27).cbrt()), -3, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).cbrt()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Vector3Node(3, 4, 0).lengthSq()), 25, 1e-4)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 5, -3).difference(Vector3Node(4, 2, -3))),
            SIMD3<Float>(3, 3, 0),
            1e-5,
        )
    }

    @Test("all and any vector-to-scalar boolean reductions")
    func allAnyReductions() throws {
        let allTrue = Vector3Node(1, 1, 1).greaterThan(Vector3Node(0, 0, 0))
        let mixed = Vector3Node(1, -1, 1).greaterThan(Vector3Node(0, 0, 0))
        let allFalse = Vector3Node(-1, -1, -1).greaterThan(Vector3Node(0, 0, 0))

        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(allTrue.all().float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(mixed.all().float()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(mixed.any().float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(allFalse.any().float()), 0, 1e-6)
    }
}
