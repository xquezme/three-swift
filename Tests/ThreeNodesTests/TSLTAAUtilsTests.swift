import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

@MainActor
@Suite("TSLTAAUtils")
struct TSLTAAUtilsTests {
    @Test("AABB clipping, flicker reduction, and Halton offsets")
    func taa() throws {
        let offsets = (4).computeHaltonOffsets()
        #expect(offsets.count == 4)
        #expect(offsets[0][0] == 0.5)
        #expect(abs(offsets[0][1] - 1.0 / 3.0) < 1e-6)
        #expect(offsets[1][0] == 0.25)
        #expect((0).computeHaltonOffsets().isEmpty)

        let material = NodeMaterial()
        let current = PositionNode(.local).vec3().add(ConstNode(float: 0.5)).vec4(ConstNode(float: 1))
        let history = ConstNode(float: 0.2).vec3().vec4(ConstNode(float: 1))
        let minC = ConstNode(float: 0).vec4(ConstNode(float: 0), ConstNode(float: 0), ConstNode(float: 1))
        let maxC = ConstNode(float: 1).vec4(ConstNode(float: 1), ConstNode(float: 1), ConstNode(float: 1))
        let clipped = clipAABB.call([current, history, minC, maxC])
        let bl = flickerReduction.call([current, history, ConstNode(float: 0.5)])
        material.colorNode = clipped.xyz.add(bl.xyz)
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.source.contains("clipAABB"))
        #expect(program.source.contains("flickerReduction"))
    }
}
