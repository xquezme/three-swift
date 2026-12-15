import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeNodes
import ThreeTextures

@MainActor
@Suite("TSLSoftParticlesNode")
struct TSLSoftParticlesTests {
    @Test("Soft particles compute opacity with depth sample")
    func softParticlesNode() throws {
        let depth = DataTexture(TypedArray.uint8([UInt8](repeating: 255, count: 4)), 1, 1)
        let depthNode = TextureNode(depth, uvNode: UVNode())
        let node = (depthNode).softParticles(
            opacity: ConstNode(float: 0.5),
            distance: ConstNode(float: 2),
            contrast: ConstNode(float: 3),
            cameraNear: 0.1,
            cameraFar: 100,
        )
        let material = NodeMaterial()
        material.colorNode = node.vec3()
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.textures.count >= 1)
        #expect(!program.source.isEmpty)
    }
}
