import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
@_spi(ThreeSwiftInternal) import ThreeNodes

@MainActor
@Suite("TSLRaymarchingBox")
struct RaymarchingBoxTests {
    @Test("RaymarchingBox emits box intersection, varyings, and a float loop")
    func buildsShader() throws {
        let accumulated = ConstNode(float: 0).toVar("rayAccumulated")
        let box = RaymarchingBoxNode(steps: 8) { sample, builder in
            let contribution = sample.positionRay.length().mul(sample.stepSize)
            _ = builder.build(accumulated.assign(accumulated.add(contribution)), "void")
        }
        let stack = StackNode()
        stack.addToStack(accumulated)
        stack.addToStack(box)
        stack.outputNode = accumulated.vec3()
        let material = NodeMaterial()
        material.colorNode = stack
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("raymarchBoxOrigin"))
        #expect(program.source.contains("raymarchBoxDirection"))
        #expect(program.source.contains("raymarchBoxHit"))
        #expect(program.source.contains("raymarch_box_local_origin_"))
        #expect(program.source.contains("raymarchBoxBounds"))
        #expect(program.source.contains("raymarchBoxStepSize"))
        #expect(program.source.contains("for (float raymarchBoxT"))
        #expect(program.source.contains("discard_fragment();"))
        #expect(program.source.contains("rayAccumulated"))
    }

    @Test("RaymarchingBox accepts a node step count")
    func nodeSteps() throws {
        let steps = ConstNode(float: 32)
        let box = steps.RaymarchingBox { sample, builder in
            _ = builder.build(sample.positionRay.x, "float")
        }
        #expect(box.steps === steps)
        let material = NodeMaterial()
        material.colorNode = BoxShadingNode(box).vec3()
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("32.0f"))
    }
}

private final class BoxShadingNode: Node {
    private let box: RaymarchingBoxNode

    init(_ box: RaymarchingBoxNode) {
        self.box = box
        super.init("vec3")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] { [box] }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec3" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        _ = builder.build(box, "void")
        return builder.generateConst("vec3")
    }
}
