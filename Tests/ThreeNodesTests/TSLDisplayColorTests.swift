import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

@MainActor
@Suite("TSLDisplayColorNodes")
struct TSLDisplayColorTests {
    @Test("Sepia, circle, and bleach nodes build")
    func colorNodes() throws {
        let color = ConstNode(float: 0.5).vec3().vec4(ConstNode(float: 1))
        let m1 = NodeMaterial()
        m1.colorNode = color.sepia().xyz
        #expect(try !m1.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)

        let c = (UVNode()).circle(ConstNode(float: 1), ConstNode(float: 0.5))
        let m2 = NodeMaterial()
        m2.colorNode = c.vec3()
        let p2 = try m2.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(!p2.source.isEmpty)

        let m3 = NodeMaterial()
        m3.colorNode = color.bleach().xyz
        let p3 = try m3.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(!p3.source.isEmpty)
    }
}
