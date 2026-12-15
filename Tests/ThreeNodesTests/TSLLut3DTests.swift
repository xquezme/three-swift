import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeNodes
import ThreeTextures

@MainActor
@Suite("TSLLut3DNode")
struct TSLLut3DTests {
    @Test("Builds LUT 3D node with a 3D texture binding")
    func lut() throws {
        let lut = Data3DTexture(TypedArray.uint8([UInt8](repeating: 128, count: 8)), 2, 2, 2)
        let lutNode = (lut).texture3D(PositionNode(.local).vec3())
        let color = ConstNode(float: 0.5).vec3().vec4(ConstNode(float: 1))
        let material = NodeMaterial()
        material.colorNode = color.lut3D(lutNode, size: 2, intensity: ConstNode(float: 0.5)).xyz
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.textures.count >= 1)
        #expect(!program.source.isEmpty)
    }
}
