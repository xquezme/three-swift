import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

@MainActor
@Suite("TSLSpecularHelpers")
struct TSLSpecularTests {
    @Test("Specular BRDF helper nodes build")
    func helpers() throws {
        let p = PositionNode(.local).vec3()
        let v = ConstNode(float: 0).vec3(ConstNode(float: 0), ConstNode(float: 1)).normalize()
        let r = ConstNode(float: 0.5)
        let sample = p.ggxReflectionSample(
            v,
            r,
            ConstNode(float: 0.0),
            ConstNode(float: 0.8).vec3(ConstNode(float: 0.2), ConstNode(float: 0.1)),
            ConstNode(float: 0.3).vec4(ConstNode(float: 0.7), ConstNode(float: 0), ConstNode(float: 0)),
        )
        let material = NodeMaterial()
        material.colorNode = try #require(sample.values["sampleWeight"])
            .add(D_GTR.call([r, ConstNode(float: 0.9), ConstNode(float: 2)]).vec3())
            .add(SmithG.call([ConstNode(float: 0.8), r]).vec3())
            .add(GeometryTerm.call([ConstNode(float: 0.8), ConstNode(float: 0.9), r]).vec3())
            .add(
                F_Schlick.call([
                    ConstNode(float: 0.04).vec3(ConstNode(float: 0.04), ConstNode(float: 0.04)), ConstNode(float: 0.5),
                    ConstNode(float: 1),
                ])
            )
            .add(getSpecularDominantFactor.call([ConstNode(float: 0.8), r]).vec3())
            .add(equirectUvToDir.call([ConstNode(float: 0.5).vec2(ConstNode(float: 0.5))]))
            .add(equirectDirPdf.call([p]).vec3())
            .add(misPowerHeuristic.call([ConstNode(float: 0.5), ConstNode(float: 0.5)]).vec3())
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.source.contains("GeometryTerm"))
        #expect(program.source.contains("F_Schlick"))
        #expect(program.source.contains("D_GTR"))
        #expect(program.source.contains("equirectUvToDir"))
        #expect(ENV_RAY_LENGTH == 1e4)
        #expect(ENV_RAY_LENGTH_THRESHOLD == 1e3)
        let members = ggxReflectionStructType.membersLayout.map(\.name)
        #expect(members == ["reflectDir", "sampleWeight", "pdf", "NdotV", "alpha", "f90", "f0"])
    }
}
