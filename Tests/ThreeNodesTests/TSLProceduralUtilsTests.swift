import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL procedural utility functions.
@MainActor
@Suite("TSLProceduralUtils")
struct TSLProceduralUtilsTests {
    @Test("premultiplyAlpha scales RGB by alpha and leaves alpha unchanged")
    func premultiplyAlphaValues() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(Vector4Node(1, 0.5, 0.2, 0.5).premultiplyAlpha()),
            SIMD4<Float>(0.5, 0.25, 0.1, 0.5),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(Vector4Node(0.4, 0.8, 1, 1).premultiplyAlpha()),
            SIMD4<Float>(0.4, 0.8, 1, 1),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(Vector4Node(1, 1, 1, 0).premultiplyAlpha()),
            SIMD4<Float>(0, 0, 0, 0),
            1e-5,
        )
    }

    @Test("unpremultiplyAlpha divides RGB by alpha and avoids division by zero")
    func unpremultiplyAlphaValues() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(Vector4Node(0.5, 0.25, 0.1, 0.5).unpremultiplyAlpha()),
            SIMD4<Float>(1, 0.5, 0.2, 0.5),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(Vector4Node(0.4, 0.8, 1, 1).unpremultiplyAlpha()),
            SIMD4<Float>(0.4, 0.8, 1, 1),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(Vector4Node(0.3, 0.6, 0.9, 0).unpremultiplyAlpha()),
            SIMD4<Float>(0, 0, 0, 0),
            1e-5,
        )
    }

    @Test("premultiplyAlpha and unpremultiplyAlpha round trip for non-zero alpha")
    func premultiplyRoundTrip() throws {
        let original = Vector4Node(0.7, 0.3, 0.9, 0.42)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(original.premultiplyAlpha().unpremultiplyAlpha()),
            SIMD4<Float>(0.7, 0.3, 0.9, 0.42),
            1e-4,
        )
    }

    @Test("rotateUV rotates counter-clockwise about a center point")
    func rotateUVValues() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(
                Vector2Node(1.5, 1).rotateUV(ConstNode(float: Float.pi / 2), Vector2Node(0.5, 1))
            ),
            SIMD2<Float>(0.5, 2),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(
                Vector2Node(0.5, 0.5).rotateUV(ConstNode(float: 1.234), Vector2Node(0.5, 0.5))
            ),
            SIMD2<Float>(0.5, 0.5),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector2Node(1, 0.5).rotateUV(ConstNode(float: Float.pi))),
            SIMD2<Float>(0, 0.5),
            1e-4,
        )
    }

    @Test("spherizeUV warps UV by distance^4 from the center")
    func spherizeUVValues() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(
                Vector2Node(0.6, 0.5).spherizeUV(ConstNode(float: 2), Vector2Node(0.5, 0.5))
            ),
            SIMD2<Float>(0.60002, 0.5),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(
                Vector2Node(0.5, 0.5).spherizeUV(ConstNode(float: 5), Vector2Node(0.5, 0.5))
            ),
            SIMD2<Float>(0.5, 0.5),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(
                Vector2Node(0.9, 0.9).spherizeUV(ConstNode(float: 0), Vector2Node(0.5, 0.5))
            ),
            SIMD2<Float>(0.9, 0.9),
            1e-6,
        )
    }

    @Test("checker produces a 2x2-per-unit checkerboard with floored mod")
    func checkerValues() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Vector2Node(0, 0).checker()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Vector2Node(0.5, 0).checker()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Vector2Node(0.5, 0.5).checker()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Vector2Node(0.75, 0.25).checker()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Vector2Node(-0.25, 0).checker()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Vector2Node(-0.75, 0).checker()), 0, 1e-6)
    }
}
