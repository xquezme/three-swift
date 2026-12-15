import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL face-forward normal adjustment.
@MainActor
@Suite("TSLFaceForward")
struct TSLFaceForwardTests {
    @Test("faceForward picks the side facing the incident ray")
    func faceForwardSide() throws {
        let normal = Vector3Node(0, 1, 0)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(normal.faceForward(Vector3Node(0, -1, 0), Vector3Node(0, 1, 0))),
            SIMD3<Float>(0, 1, 0),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(normal.faceForward(Vector3Node(0, 1, 0), Vector3Node(0, 1, 0))),
            SIMD3<Float>(0, -1, 0),
            1e-5,
        )
    }
}
