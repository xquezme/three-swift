import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

@MainActor
@Suite("TSLUtilityNodes")
struct TSLUtilityTests {
    @Test("Ground projected normal and analytic noise nodes build")
    func utilityNodes() throws {
        let material = NodeMaterial()
        let r = Node.uniform(Vector2(64, 64))
        let noiseFn = r.bindAnalyticNoise()
        let pitch = PositionNode(.local).x.vec2(PositionNode(.local).y)
        let noise = noiseFn.call([pitch, ConstNode(int: 0)])
        let ground = getGroundProjectedNormal.call([ConstNode(float: 10), ConstNode(float: 2)])
        material.colorNode = noise.xyz.add(ground.mul(ConstNode(float: 0.01)))
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.source.contains("getGroundProjectedNormal"))
        #expect(program.source.contains("fn"))
    }
}
