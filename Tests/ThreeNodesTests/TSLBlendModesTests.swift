import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL blend-mode calculations on the Swift TSL backends.
@MainActor
@Suite("TSLBlendModes")
struct TSLBlendModesTests {
    @Test("blendBurn darkens using min(1, (1-base)/blend)")
    func burnBlend() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.3, 0.6, 0.9).blendBurn(Vector3Node(1, 1, 1))),
            SIMD3<Float>(0.3, 0.6, 0.9),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.5, 0.5, 0.5).blendBurn(Vector3Node(0.5, 0.5, 0.5))),
            SIMD3<Float>(0, 0, 0),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.8, 0.8, 0.8).blendBurn(Vector3Node(0.4, 0.4, 0.4))),
            SIMD3<Float>(0.5, 0.5, 0.5),
            1e-4,
        )
    }

    @Test("blendDodge lightens using min(base/(1-blend), 1)")
    func dodgeBlend() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.3, 0.6, 0.9).blendDodge(Vector3Node(0, 0, 0))),
            SIMD3<Float>(0.3, 0.6, 0.9),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.5, 0.5, 0.5).blendDodge(Vector3Node(0.5, 0.5, 0.5))),
            SIMD3<Float>(1, 1, 1),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.2, 0.2, 0.2).blendDodge(Vector3Node(0.5, 0.5, 0.5))),
            SIMD3<Float>(0.4, 0.4, 0.4),
            1e-4,
        )
    }

    @Test("blendScreen computes 1 - (1-base)(1-blend)")
    func screenBlend() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0, 0, 0).blendScreen(Vector3Node(0, 0, 0))),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 1, 1).blendScreen(Vector3Node(0.5, 0.5, 0.5))),
            SIMD3<Float>(1, 1, 1),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.5, 0.5, 0.5).blendScreen(Vector3Node(0.5, 0.5, 0.5))),
            SIMD3<Float>(repeating: 1 - 0.5 * 0.5),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.2, 0.2, 0.2).blendScreen(Vector3Node(0.6, 0.6, 0.6))),
            SIMD3<Float>(repeating: 1 - 0.8 * 0.4),
            1e-4,
        )
    }

    @Test("blendOverlay multiplies below 0.5 and screens above")
    func overlayBlend() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.2, 0.2, 0.2).blendOverlay(Vector3Node(0.5, 0.5, 0.5))),
            SIMD3<Float>(repeating: 2 * 0.2 * 0.5),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.5, 0.5, 0.5).blendOverlay(Vector3Node(0.5, 0.5, 0.5))),
            SIMD3<Float>(repeating: 1 - 2 * 0.5 * 0.5),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.8, 0.8, 0.8).blendOverlay(Vector3Node(0.6, 0.6, 0.6))),
            SIMD3<Float>(repeating: 1 - 2 * 0.2 * 0.4),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.2, 0.8, 0.5).blendOverlay(Vector3Node(0.5, 0.6, 0.5))),
            SIMD3<Float>(2 * 0.2 * 0.5, 1 - 2 * 0.2 * 0.4, 1 - 2 * 0.5 * 0.5),
            1e-4,
        )
    }

    @Test("blendColor composites non-premultiplied colors over")
    func colorBlend() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(
                Vector4Node(0.2, 0.4, 0.6, 0.5).blendColor(Vector4Node(1, 0, 0, 1))
            ),
            SIMD4<Float>(1, 0, 0, 1),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(
                Vector4Node(0.2, 0.4, 0.6, 0.7).blendColor(Vector4Node(1, 1, 1, 0))
            ),
            SIMD4<Float>(0.2, 0.4, 0.6, 0.7),
            1e-4,
        )

        let outAlpha: Float = 0.75
        let outR = (1 * 0.5 * 0.5) / outAlpha
        let outG = (1 * 0.5) / outAlpha
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(
                Vector4Node(1, 0, 0, 0.5).blendColor(Vector4Node(0, 1, 0, 0.5))
            ),
            SIMD4<Float>(outR, outG, 0, outAlpha),
            1e-4,
        )
    }
}
