import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests core TSL expressions, relational operators, and color-space round trips on the Swift TSL backends.
@MainActor
@Suite("GPUTest parity")
struct GPUTestParityTests {
    @Test("sRGB <-> linear round trip")
    func srgbLinearRoundTrip() throws {
        let srgb = Vector3Node(0.5, 0.2, 0.8)
        let roundTrip = srgb.sRGBTransferEOTF().sRGBTransferOETF()
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(roundTrip), SIMD3<Float>(0.5, 0.2, 0.8), 1e-4)
    }

    @Test("basic scalar and vector sanity checks")
    func scalarAndVectorSanity() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1.0).add(1.0)), 2.0, 1e-6)
        let actual = try TSLTestGPU.vector3(Vector3Node(100.0, 1.0, 0.01))
        let expected = SIMD3<Float>(100.1, 1.001, 0.0101)
        for index in 0..<3 {
            let tolerance = abs(expected[index]) * 0.01
            #expect(abs(actual[index] - expected[index]) <= tolerance)
        }
    }

    @Test("relational assertions")
    func relationalAssertions() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 5.0).greaterThan(ConstNode(float: 3.0)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3.0).greaterThanEqual(ConstNode(float: 3.0)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3.0).lessThan(ConstNode(float: 5.0)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3.0).lessThanEqual(ConstNode(float: 3.0)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(5.0, 6.0, 7.0).greaterThan(Vector3Node(3.0, 3.0, 3.0)).vec3()
            ),
            SIMD3<Float>(1, 1, 1),
            1e-6,
        )
    }

    @Test("sRGB <-> linear round trip (fuzz, 256 random colors)")
    func srgbLinearRoundTripFuzz() throws {
        let fuzz = FunctionNode("srgbFuzzMaxErrorParity", returnType: "float") { _, builder in
            let maxError = ConstNode(float: 0).toVar("maxError")
            _ = builder.build(maxError, "float")
            let loop = LoopNode(
                256,
                body: { index, loopBuilder in
                    let i = index.float()
                    let srgb = i.mul(12.9898).sin().mul(43758.5453).fract().vec3(
                        i.mul(78.233).sin().mul(43758.5453).fract(),
                        i.mul(37.719).sin().mul(43758.5453).fract(),
                    )
                    let roundTrip = srgb.sRGBTransferEOTF().sRGBTransferOETF()
                    let difference = roundTrip.sub(srgb).abs()
                    let error = difference.x.max(difference.y.max(difference.z))
                    _ = loopBuilder.build(maxError.assign(maxError.max(error)), "void")
                },
            )
            _ = builder.build(loop, "void")
            return maxError
        }
        let maxError = try TSLTestGPU.float(fuzz.call([]))
        #expect(maxError <= 1e-3)
    }
}
