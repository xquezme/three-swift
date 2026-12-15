import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

@MainActor
@Suite("MaterialXHextile")
struct MaterialXHextileTests {
    @Test("Emits hextile coordinate sampling shader code")
    func hextileCoordEmission() throws {
        let coord = UVNode()
        let sample = coord.mxHextileCoord(
            rotation: ConstNode(float: 0.5),
            rotationRange: Vector2Node(-1, 1),
            scale: ConstNode(float: 0.25),
            scaleRange: Vector2Node(0.5, 1.5),
            offset: ConstNode(float: 0.5),
            offsetRange: Vector2Node(-0.5, 0.5),
        )
        #expect(sample.coords.count == 3)
        #expect(sample.ddx.count == 3)
        #expect(sample.ddy.count == 3)
        let material = MeshBasicNodeMaterial()
        material.colorNode = sample.weights
        material.fragmentNode = sample.coords[0].add(sample.coords[1]).add(sample.coords[2]).x.vec4(
            sample.coords[0].y,
            sample.ddx[0].add(sample.ddy[0]).x,
            sample.ddy[0].y,
        )
        let program = try material.buildShaderProgram()
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("fract"))
        #expect(program.source.contains("floor"))
        #expect(program.source.contains("step"))
        #expect(program.source.contains("dfdx"))
        #expect(program.source.contains("dfdy"))
        #expect(program.source.contains("sin"))
        #expect(program.source.contains("cos"))
    }

    @Test("Emits hextile blend weight shader code")
    func hextileWeightsEmission() throws {
        let weights = Vector3Node(0.3, 0.4, 0.3).mxHextileComputeBlendWeights(
            tileWeights: Vector3Node(0.8, 0.6, 0.7),
            falloff: ConstNode(float: 0.4),
        )
        let material = MeshBasicNodeMaterial()
        material.colorNode = weights
        let program = try material.buildShaderProgram()
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("pow"))
        #expect(program.source.contains("step"))
        #expect(program.source.contains("mix"))
        #expect(program.errors.isEmpty)
    }
}
