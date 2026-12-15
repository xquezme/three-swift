import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeNodes

@MainActor
@Suite("TSLCRTNodes")
struct TSLCRTTests {
    @Test("Barrel UV distortion and UV mask nodes build")
    func crt() throws {
        let material = NodeMaterial()
        let distorted = UVNode().barrelUV()
        let mask = distorted.barrelMask()
        material.colorNode = distorted.vec3(mask, ConstNode(float: 0))
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(!program.source.isEmpty)
        #expect(program.source.contains("0.1"))
        let custom = ConstNode(float: 0.5).vec2(ConstNode(float: 0.5)).barrelMask()
        #expect(custom is ConditionalNode)
        let material2 = NodeMaterial()
        material2.colorNode = UVNode().bayer16().xyz
        let program2 = try material2.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(!program2.textures.isEmpty)
    }
}
