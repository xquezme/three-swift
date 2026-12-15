import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL conditional selection behavior on the Swift TSL backends.
@MainActor
@Suite("TSLConditionalSelect")
struct TSLConditionalSelectTests {
    private func component(_ node: Node, _ name: String) throws -> Float {
        try TSLTestGPU.float(node.split(name).float())
    }

    @Test("select() with a scalar condition selects a vector value wholesale")
    func scalarConditionVectorValue() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                ConstNode(int: 5).greaterThan(ConstNode(int: 3)).select(
                    Vector3Node(1, 2, 3),
                    Vector3Node(10, 20, 30),
                )
            ),
            SIMD3<Float>(1, 2, 3),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                ConstNode(int: 5).lessThan(ConstNode(int: 3)).select(Vector3Node(1, 2, 3), Vector3Node(10, 20, 30))
            ),
            SIMD3<Float>(10, 20, 30),
            1e-6,
        )
    }

    @Test("the chained .select() method form selects a scalar value")
    func chainedSelect() throws {
        let condition = ConstNode(int: 5).greaterThan(ConstNode(int: 3))
        let result = condition.select(ConstNode(float: 10), ConstNode(float: 20))
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(result), 10, 1e-6)
        let falseCondition = ConstNode(int: 5).lessThan(ConstNode(int: 3))
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(falseCondition.select(ConstNode(float: 10), ConstNode(float: 20))),
            20,
            1e-6,
        )
    }

    @Test("select() with a scalar condition does not require an explicit else value")
    func scalarConditionWithoutElse() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: 5).greaterThan(ConstNode(int: 3)).select(ConstNode(float: 7))),
            7,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: 5).lessThan(ConstNode(int: 3)).select(ConstNode(float: 7))),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(ConstNode(int: 5).lessThan(ConstNode(int: 3)).select(Vector3Node(1, 2, 3))),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
    }

    @Test("select() with a vector condition selects per-component")
    func vectorConditionVectorValue() throws {
        let cond = Vector4Node(1, 0, 1, 0).greaterThan(ConstNode(float: 0.5))
        let result = cond.select(Vector4Node(1, 2, 3, 4), Vector4Node(10, 20, 30, 40))
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector4(result), SIMD4<Float>(1, 20, 3, 40), 1e-6)

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(
                Vector2Node(1, 0).greaterThan(ConstNode(float: 0.5)).select(Vector2Node(1, 2), Vector2Node(10, 20))
            ),
            SIMD2<Float>(1, 20),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(1, 0, 1).greaterThan(ConstNode(float: 0.5)).select(
                    Vector3Node(1, 2, 3),
                    Vector3Node(10, 20, 30),
                )
            ),
            SIMD3<Float>(1, 20, 3),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(
                Vector4Node(0, 1, 0, 1).greaterThan(ConstNode(float: 0.5)).select(
                    Vector4Node(1, 2, 3, 4),
                    Vector4Node(10, 20, 30, 40),
                )
            ),
            SIMD4<Float>(10, 2, 30, 4),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(1, 0, 1).greaterThan(ConstNode(float: 0.5)).select(
                    Vector3Node(1, 2, 3),
                    ConstNode(float: 0),
                )
            ),
            SIMD3<Float>(1, 0, 3),
            1e-6,
        )
    }

    @Test("the chained .select() method form selects per-component for a vector condition")
    func chainedVectorSelect() throws {
        let cond = Vector3Node(-1, 2, -3).toVar().greaterThan(ConstNode(float: 0))
        let result = cond.select(Vector3Node(10, 20, 30), Vector3Node(1, 2, 3))
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(result), SIMD3<Float>(1, 20, 3), 1e-6)
    }

    @Test("a reused vector select is formatted for each requested output type")
    func reusedVectorSelectFormatting() throws {
        let result = Vector3Node(1, 0, 1).greaterThan(ConstNode(float: 0.5)).select(
            Vector3Node(1, 2, 3),
            Vector3Node(10, 20, 30),
        )
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(result), SIMD3<Float>(1, 20, 3), 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector4(result.vec4()), SIMD4<Float>(1, 20, 3, 1), 1e-6)
    }

    @Test("per-component select() works for integer and unsigned vector types")
    func vectorSelectIntegerTypes() throws {
        let i2 = Vector2Node(1, 0).greaterThan(ConstNode(float: 0.5)).select(Node.ivec2(1, 2), Node.ivec2(-10, -20))
        TSLTestSupportSupport.expectClose(try component(i2, "x"), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try component(i2, "y"), -20, 1e-6)

        let i3 = Vector3Node(0, 1, 0).greaterThan(ConstNode(float: 0.5)).select(
            Node.ivec3(1, 2, 3),
            Node.ivec3(-10, -20, -30),
        )
        TSLTestSupportSupport.expectClose(try component(i3, "x"), -10, 1e-6)
        TSLTestSupportSupport.expectClose(try component(i3, "y"), 2, 1e-6)
        TSLTestSupportSupport.expectClose(try component(i3, "z"), -30, 1e-6)

        let i4 = Vector4Node(1, 0, 1, 0).greaterThan(ConstNode(float: 0.5)).select(
            Node.ivec4(1, 2, 3, 4),
            Node.ivec4(-10, -20, -30, -40),
        )
        TSLTestSupportSupport.expectClose(try component(i4, "x"), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try component(i4, "y"), -20, 1e-6)
        TSLTestSupportSupport.expectClose(try component(i4, "z"), 3, 1e-6)
        TSLTestSupportSupport.expectClose(try component(i4, "w"), -40, 1e-6)

        let u2 = Vector2Node(0, 1).greaterThan(ConstNode(float: 0.5)).select(Node.uvec2(1, 2), Node.uvec2(10, 20))
        TSLTestSupportSupport.expectClose(try component(u2, "x"), 10, 1e-6)
        TSLTestSupportSupport.expectClose(try component(u2, "y"), 2, 1e-6)

        let u3 = Vector3Node(1, 0, 1).greaterThan(ConstNode(float: 0.5)).select(
            Node.uvec3(1, 2, 3),
            Node.uvec3(10, 20, 30),
        )
        TSLTestSupportSupport.expectClose(try component(u3, "x"), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try component(u3, "y"), 20, 1e-6)
        TSLTestSupportSupport.expectClose(try component(u3, "z"), 3, 1e-6)

        let u4 = Vector4Node(0, 1, 0, 1).greaterThan(ConstNode(float: 0.5)).select(
            Node.uvec4(6, 2, 3, 4),
            Node.uvec4(4_294_967_290, 20, 30, 40),
        )
        TSLTestSupportSupport.expectClose(try component(u4, "y"), 2, 1e-6)
        TSLTestSupportSupport.expectClose(try component(u4, "z"), 30, 1e-6)
        TSLTestSupportSupport.expectClose(try component(u4, "w"), 4, 1e-6)
        let wideLane = u4.x.equal(ConstNode(uint: 4_294_967_290))
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(wideLane.float()), 1, 1e-6)
    }

    @Test("per-component select() works for boolean vector types")
    func vectorSelectBooleanTypes() throws {
        let result4 = Vector4Node(1, 0, 1, 0).greaterThan(ConstNode(float: 0.5)).select(
            Node.bvec4(true, true, true, true),
            Node.bvec4(false, false, true, false),
        )
        TSLTestSupportSupport.expectClose(try component(result4, "x"), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try component(result4, "y"), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try component(result4, "z"), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try component(result4, "w"), 0, 1e-6)

        let result2 = Vector2Node(0, 1).greaterThan(ConstNode(float: 0.5)).select(
            Node.bvec2(false, true),
            Node.bvec2(true, false),
        )
        TSLTestSupportSupport.expectClose(try component(result2, "x"), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try component(result2, "y"), 1, 1e-6)

        let result3 = Vector3Node(1, 0, 1).greaterThan(ConstNode(float: 0.5)).select(
            Node.bvec3(true, false, true),
            Node.bvec3(false, true, false),
        )
        TSLTestSupportSupport.expectClose(try component(result3, "x"), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try component(result3, "y"), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try component(result3, "z"), 1, 1e-6)
    }

    @Test("select() with a vector condition does not require an explicit else value")
    func vectorConditionWithoutElse() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(1, 0, 1).greaterThan(ConstNode(float: 0.5)).select(Vector3Node(1, 2, 3))
            ),
            SIMD3<Float>(1, 0, 3),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector2Node(0, 1).greaterThan(ConstNode(float: 0.5)).select(Vector2Node(5, 6))),
            SIMD2<Float>(0, 6),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(
                Vector3Node(1, 1, 1).greaterThan(ConstNode(float: 0.5)).select(Vector3Node(1, 2, 3))
            ),
            SIMD3<Float>(1, 2, 3),
            1e-6,
        )
    }
}
