import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL logic and bitwise operators.
@MainActor
@Suite("TSLLogicBitwise")
struct TSLLogicBitwiseTests {
    @Test("mixed-type equality is independent of operand order")
    func mixedTypeEquality() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1.5, 1.5, 1.5).equal(Node.ivec3(1, 1, 1)).vec3()),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Node.ivec3(1, 1, 1).equal(Vector3Node(1.5, 1.5, 1.5)).vec3()),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 1, 1).equal(Node.ivec3(1, 1, 1)).vec3()),
            SIMD3<Float>(1, 1, 1),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Node.ivec3(1, 1, 1).equal(Vector3Node(1, 1, 1)).vec3()),
            SIMD3<Float>(1, 1, 1),
            1e-6,
        )

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 1.5).equal(ConstNode(int: 1)).float()),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: 1).equal(ConstNode(float: 1.5)).float().float()),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(bool: true).equal(ConstNode(uint: 1)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 1).equal(ConstNode(bool: true)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(bool: true).equal(ConstNode(float: 1.5)).float()),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 1.5).equal(ConstNode(bool: true)).float()),
            0,
            1e-6,
        )
    }

    @Test("vector comparisons produce per-component boolean vectors")
    func vectorComparisons() throws {
        let comparison = Vector3Node(1, -1, 1).greaterThan(Vector3Node(0, 0, 0))
        let builder = NodeBuilder()
        #expect(comparison.getNodeType(builder) == "bvec3")
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(comparison.x.float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(comparison.y.float()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(comparison.z.float()), 1, 1e-6)
        let negation = comparison.not()
        #expect(negation.getNodeType(builder) == "bvec3")
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(negation.x.float()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(negation.y.float()), 1, 1e-6)
    }

    @Test("relational operators at and around the boundary")
    func relationalOperators() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3).equal(ConstNode(float: 3)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3).equal(ConstNode(float: 3.0001)).float()),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3).notEqual(ConstNode(float: 4)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3).notEqual(ConstNode(float: 3)).float()),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 2).lessThan(ConstNode(float: 3)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3).lessThan(ConstNode(float: 3)).float()),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3).greaterThan(ConstNode(float: 2)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3).greaterThan(ConstNode(float: 3)).float()),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3).lessThanEqual(ConstNode(float: 3)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 4).lessThanEqual(ConstNode(float: 3)).float()),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3).greaterThanEqual(ConstNode(float: 3)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 2).greaterThanEqual(ConstNode(float: 3)).float()),
            0,
            1e-6,
        )
    }

    @Test("logical and/or/not/xor truth table")
    func logicalTruthTable() throws {
        let t = ConstNode(float: 1).equal(ConstNode(float: 1))
        let f = ConstNode(float: 1).equal(ConstNode(float: 0))
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(t.and(t).float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(t.and(f).float()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(f.and(f).float()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(t.or(f).float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(f.or(f).float()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(t.not().float()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(f.not().float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(t.xor(t).float()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(t.xor(f).float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(f.xor(f).float()), 0, 1e-6)
    }

    @Test("select() picks its branch by condition")
    func selectBranch() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: 1).equal(ConstNode(float: 1)).select(ConstNode(float: 10), ConstNode(float: 20))
            ),
            10,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: 1).equal(ConstNode(float: 0)).select(ConstNode(float: 10), ConstNode(float: 20))
            ),
            20,
            1e-6,
        )
    }

    @Test("bitAnd/bitOr/bitXor/bitNot on known bit patterns")
    func bitwiseOperators() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: 6).bitAnd(ConstNode(int: 3)).float()),
            2,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: 6).bitOr(ConstNode(int: 3)).float()),
            7,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: 6).bitXor(ConstNode(int: 3)).float()),
            5,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(int: 0).bitNot().float()), -1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(int: 5).bitNot().float()), -6, 1e-6)
    }

    @Test("shiftLeft/shiftRight match powers of two")
    func shifts() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 1).shiftLeft(ConstNode(uint: 4)).float()),
            16,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 3).shiftLeft(ConstNode(uint: 2)).float()),
            12,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 16).shiftRight(ConstNode(uint: 4)).float()),
            1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 255).shiftRight(ConstNode(uint: 3)).float()),
            31,
            1e-6,
        )
    }

    @Test(
        "increment()/decrement() return pre-mutation values and incrementBefore/decrementBefore return post-mutation values"
    )
    func incrementAndDecrement() throws {
        let postfix = FunctionNode("postfixIncrements", returnType: "vec4") { _, builder in
            let a = ConstNode(int: 5).toVar("a")
            let postfixResult = builder.build(a.increment(), "int")
            let aAfter = builder.build(a, "int")
            let b = ConstNode(int: 5).toVar("b")
            let decrementResult = builder.build(b.decrement(), "int")
            let bAfter = builder.build(b, "int")
            return ExpressionNode(
                "float4(float(\(postfixResult)), float(\(aAfter)), float(\(decrementResult)), float(\(bAfter)))",
                type: "vec4",
            )
        }
        let postfixResult = try TSLTestGPU.vector4(postfix.call([]))
        TSLTestSupportSupport.expectClose(postfixResult, SIMD4<Float>(5, 6, 5, 4), 1e-6)

        let prefix = FunctionNode("prefixIncrements", returnType: "vec4") { _, builder in
            let c = ConstNode(int: 5).toVar("c")
            let incrementResult = builder.build(c.incrementBefore(), "int")
            let cAfter = builder.build(c, "int")
            let d = ConstNode(int: 5).toVar("d")
            let decrementResult = builder.build(d.decrementBefore(), "int")
            let dAfter = builder.build(d, "int")
            return ExpressionNode(
                "float4(float(\(incrementResult)), float(\(cAfter)), float(\(decrementResult)), float(\(dAfter)))",
                type: "vec4",
            )
        }
        let prefixResult = try TSLTestGPU.vector4(prefix.call([]))
        TSLTestSupportSupport.expectClose(prefixResult, SIMD4<Float>(6, 6, 4, 4), 1e-6)
    }
}
