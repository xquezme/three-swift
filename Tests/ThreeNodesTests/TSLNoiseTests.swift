import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeNodes

@MainActor
@Suite("TSLNoiseNodes")
struct TSLNoiseTests {
    @Test("Noise function nodes expose TSL signatures and emit MSL")
    func nodes() throws {
        #expect(hash2d.name == "hash2d")
        #expect(hash2d.returnType == "vec2")
        #expect(hash3d.returnType == "vec3")
        #expect(voronoi2d.returnType == "float")
        #expect(voronoi3d.returnType == "float")
        #expect(permute.returnType == "vec4")
        #expect(snoise.returnType == "float")
        #expect(snoiseVec3.returnType == "vec3")
        #expect(curlNoise.returnType == "vec3")

        let material = NodeMaterial()
        let p3 = PositionNode(.local).vec3()
        let v = curlNoise.call(p3)
        let h2 = hash2d.call(PositionNode(.local).vec2())
        let h3 = hash3d.call(p3)
        _ = voronoi2d.call([PositionNode(.local).vec2(), ConstNode(float: 1)])
        _ = h2
        _ = h3
        material.colorNode = v.vec3(snoise.call(p3), snoiseVec3.call(p3).add(ConstNode(float: 0.0)).x)
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.source.contains("curlNoise"))
        #expect(program.source.contains("snoise_base_"))
        let material2 = NodeMaterial()
        material2.colorNode = voronoi2d.call([PositionNode(.local).vec2(), ConstNode(float: 1)]).vec3(
            voronoi3d.call([p3, ConstNode(float: 1)]),
            permute.call(PositionNode(.local).vec4(1)).x,
        )
        let program2 = try material2.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program2.source.contains("voronoi2d"))
        #expect(program2.source.contains("voronoi3d"))
        _ = hash2d.call(PositionNode(.local).vec2())
        _ = hash3d.call(p3)
    }
}
