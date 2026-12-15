import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL type constructors.
@MainActor
@Suite("TSLTypeConstructors")
struct TSLTypeConstructorsTests {
    private func component(_ node: Node, _ name: String) throws -> Float {
        try TSLTestGPU.float(node.split(name).float())
    }

    @Test("mat2(a,b,c,d) four-scalar constructor is row-major")
    func mat2RowMajor() throws {
        var matrix = Matrix2()
        matrix.set(1, 2, 3, 4)
        #expect(matrix.elements == [1, 3, 2, 4])
        let node = Matrix2Node(matrix)
        let builder = NodeBuilder()
        #expect(node.getNodeType(builder) == "mat2")
        #expect(builder.build(node).contains("float2(1.0f, 3.0f)"))
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(node.mul(Vector2Node(1, 0))),
            SIMD2<Float>(1, 3),
            1e-6,
        )
    }

    @Test("transpose(mat2(a,b,c,d)) confirms the row-major reading")
    func mat2Transpose() throws {
        var matrix = Matrix2()
        matrix.set(1, 2, 3, 4)
        let transposed = Matrix2Node(matrix).transpose()
        let builder = NodeBuilder()
        #expect(transposed.getNodeType(builder) == "mat2")
        #expect(builder.build(transposed).hasPrefix("transpose("))
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(transposed.mul(Vector2Node(1, 0))),
            SIMD2<Float>(1, 2),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(transposed.mul(Vector2Node(0, 1))),
            SIMD2<Float>(3, 4),
            1e-6,
        )
    }

    @Test("bool() converts numeric nodes to booleans")
    func boolConversion() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1).bool().float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).bool().float()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 1).bool().select(ConstNode(float: 10), ConstNode(float: 20))),
            10,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0).bool().select(ConstNode(float: 10), ConstNode(float: 20))),
            20,
            1e-6,
        )
    }

    @Test("ivec constructors broadcast a single scalar to every component")
    func ivecBroadcast() throws {
        TSLTestSupportSupport.expectClose(try component(ConstNode(int: 5).ivec2(), "x"), 5, 1e-6)
        TSLTestSupportSupport.expectClose(try component(ConstNode(int: 5).ivec2(), "y"), 5, 1e-6)
        TSLTestSupportSupport.expectClose(try component(ConstNode(int: -2).ivec3(), "z"), -2, 1e-6)
        TSLTestSupportSupport.expectClose(try component(ConstNode(int: 7).ivec4(), "w"), 7, 1e-6)
    }

    @Test("ivec3(a,b,c) constructs component-wise from explicit scalars")
    func ivec3Components() throws {
        let value = Node.ivec3(1, 2, 3)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(value.x), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(value.y), 2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(value.z), 3, 1e-6)
    }

    @Test("uvec constructors broadcast a single scalar to every component")
    func uvecBroadcast() throws {
        TSLTestSupportSupport.expectClose(try component(ConstNode(uint: 3).uvec2(), "x"), 3, 1e-6)
        TSLTestSupportSupport.expectClose(try component(ConstNode(uint: 4).uvec3(), "y"), 4, 1e-6)
        TSLTestSupportSupport.expectClose(try component(ConstNode(uint: 9).uvec4(), "w"), 9, 1e-6)
    }

    @Test("bvec constructors pack independently computed booleans component-wise")
    func bvecConstructors() throws {
        let comparison = Vector3Node(5, 1, 5).greaterThan(Vector3Node(2, 2, 2))
        let packed = comparison.x.bvec3(comparison.y, comparison.z)
        TSLTestSupportSupport.expectClose(try component(packed, "x"), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try component(packed, "y"), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try component(packed, "z"), 1, 1e-6)

        let pair = ConstNode(bool: true).bvec2(ConstNode(bool: false))
        TSLTestSupportSupport.expectClose(try component(pair, "x"), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try component(pair, "y"), 0, 1e-6)
    }

    @Test("color(r,g,b) behaves as a plain three-component RGB node")
    func colorComponents() throws {
        let value = ColorNode(r: 0.2, g: 0.4, b: 0.6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(value.r), 0.2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(value.g), 0.4, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(value.b), 0.6, 1e-6)
        let builder = NodeBuilder()
        #expect(builder.build(value) == builder.build(Vector3Node(0.2, 0.4, 0.6)))
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(value.add(ColorNode(r: 0.1, g: 0.1, b: 0.1))),
            SIMD3<Float>(0.3, 0.5, 0.7),
            1e-6,
        )
    }
}
