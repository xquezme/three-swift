import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL color-space encoding and decoding on the Swift TSL backends.
@MainActor
@Suite("TSLColorSpace")
struct TSLColorSpaceTests {
    @Test("sRGBTransferEOTF decodes sRGB to linear")
    func eotfDecodesSRGBToLinear() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0, 0, 0).sRGBTransferEOTF()),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 1, 1).sRGBTransferEOTF()),
            SIMD3<Float>(1, 1, 1),
            1e-4,
        )

        let low = Float(0.02).sRGBToLinear()
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.02, 0.02, 0.02).sRGBTransferEOTF()),
            SIMD3<Float>(repeating: low),
            1e-6,
        )

        let mid = Float(0.5).sRGBToLinear()
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.5, 0.5, 0.5).sRGBTransferEOTF()),
            SIMD3<Float>(repeating: mid),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.5, 0.5, 0.5).sRGBTransferEOTF()),
            SIMD3<Float>(repeating: 0.21404114),
            1e-4,
        )
    }

    @Test("sRGBTransferOETF encodes linear to sRGB")
    func oetfEncodesLinearToSRGB() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0, 0, 0).sRGBTransferOETF()),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 1, 1).sRGBTransferOETF()),
            SIMD3<Float>(1, 1, 1),
            1e-4,
        )

        let low = Float(0.001).linearToSRGB()
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.001, 0.001, 0.001).sRGBTransferOETF()),
            SIMD3<Float>(repeating: low),
            1e-6,
        )

        let mid = Float(0.21404114).linearToSRGB()
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.21404114, 0.21404114, 0.21404114).sRGBTransferOETF()),
            SIMD3<Float>(repeating: mid),
            1e-3,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.21404114, 0.21404114, 0.21404114).sRGBTransferOETF()),
            SIMD3<Float>(repeating: 0.5),
            1e-3,
        )
    }

    @Test("sRGB transfer functions select per component")
    func transferSelectionIsComponentwise() throws {
        let srgb = SIMD3<Float>(0.02, 0.5, 0.8)
        let linear = SIMD3<Float>(
            (srgb.x).sRGBToLinear(),
            (srgb.y).sRGBToLinear(),
            (srgb.z).sRGBToLinear(),
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(srgb.x, srgb.y, srgb.z).sRGBTransferEOTF()
            ),
            linear,
            1e-4,
        )

        let encodedInput = SIMD3<Float>(0.001, 0.21404114, 0.8)
        let encoded = SIMD3<Float>(
            (encodedInput.x).linearToSRGB(),
            (encodedInput.y).linearToSRGB(),
            (encodedInput.z).linearToSRGB(),
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(encodedInput.x, encodedInput.y, encodedInput.z).sRGBTransferOETF()
            ),
            encoded,
            1e-4,
        )
    }

    @Test("sRGBTransferEOTF and sRGBTransferOETF are inverses")
    func transferRoundTrip() throws {
        let linear = SIMD3<Float>(0.02, 0.2140411, 0.8)
        let roundTrip = Vector3Node(linear.x, linear.y, linear.z).sRGBTransferOETF().sRGBTransferEOTF()
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(roundTrip), linear, 1e-3)
    }

    @Test("colorSpaceToWorking applies the sRGB EOTF")
    func convertsSRGBToWorkingSpace() throws {
        let color = Vector4Node(0.5, 0.25, 0.75, 1)
        let expected = SIMD4<Float>(
            Float(0.5).sRGBToLinear(),
            Float(0.25).sRGBToLinear(),
            Float(0.75).sRGBToLinear(),
            1,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(color.colorSpaceToWorking(SRGBColorSpace)),
            expected,
            1e-5,
        )
    }

    @Test("workingToColorSpace applies the sRGB OETF")
    func convertsWorkingSpaceToSRGB() throws {
        let color = Vector4Node(0.5, 0.25, 0.75, 1)
        let expected = SIMD4<Float>(
            Float(0.5).linearToSRGB(),
            Float(0.25).linearToSRGB(),
            Float(0.75).linearToSRGB(),
            1,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(color.workingToColorSpace(SRGBColorSpace)),
            expected,
            1e-5,
        )
    }

    @Test("convertColorSpace matches colorSpaceToWorking for sRGB")
    func convertsSRGBToLinearSpace() throws {
        let color = Vector4Node(0.9, 0.1, 0.4, 0.6)
        let converted = try TSLTestGPU.vector4(
            color.convertColorSpace(SRGBColorSpace, LinearSRGBColorSpace)
        )
        let working = try TSLTestGPU.vector4(color.colorSpaceToWorking(SRGBColorSpace))
        TSLTestSupportSupport.expectClose(converted, working, 1e-5)
        TSLTestSupportSupport.expectClose(
            converted,
            SIMD4<Float>(Float(0.9).sRGBToLinear(), Float(0.1).sRGBToLinear(), Float(0.4).sRGBToLinear(), 0.6),
            1e-5,
        )
    }

    @Test("colorSpaceToWorking and workingToColorSpace round-trip")
    func convertsColorSpaceRoundTrip() throws {
        let original = SIMD4<Float>(0.6, 0.3, 0.9, 1)
        let roundTripped = Vector4Node(original.x, original.y, original.z, original.w).colorSpaceToWorking(
            SRGBColorSpace
        ).workingToColorSpace(SRGBColorSpace)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector4(roundTripped), original, 1e-4)
    }

    @Test("converting between the same color space is the identity")
    func sameColorSpaceIdentity() throws {
        let color = Vector4Node(0.2, 0.7, 0.5, 0.8)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(color.convertColorSpace(SRGBColorSpace, SRGBColorSpace)),
            SIMD4<Float>(0.2, 0.7, 0.5, 0.8),
            1e-6,
        )
    }

    @Test("sRGB and linear round trip")
    func srgbLinearRoundTrip() throws {
        let srgb = Vector3Node(0.5, 0.2, 0.8)
        let roundTrip = srgb.sRGBTransferEOTF().sRGBTransferOETF()
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(roundTrip), SIMD3<Float>(0.5, 0.2, 0.8), 1e-4)
    }

    @Test("sRGB and linear round trip fuzz")
    func srgbLinearRoundTripFuzz() throws {
        let fuzz = FunctionNode("srgbFuzzMaxError", returnType: "float") { _, builder in
            let maxError = ConstNode(float: 0).toVar("maxError")
            _ = builder.build(maxError, "float")
            let loop = LoopNode(256) { index, loopBuilder in
                let i = index.float()
                let srgb = i.mul(12.9898).sin().mul(43758.5453).fract().vec3(
                    i.mul(78.233).sin().mul(43758.5453).fract(),
                    i.mul(37.719).sin().mul(43758.5453).fract(),
                )
                let roundTrip = srgb.sRGBTransferEOTF().sRGBTransferOETF()
                let difference = roundTrip.sub(srgb).abs()
                let error = difference.x.max(difference.y.max(difference.z))
                _ = loopBuilder.build(maxError.assign(maxError.max(error)), "void")
            }
            _ = builder.build(loop, "void")
            return maxError
        }
        let maxError = try TSLTestGPU.float(fuzz.call([]))
        #expect(maxError <= 1e-3)
    }
}
