import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

@MainActor
@Suite("TSL compute API")
struct TSLComputeAPITests {
    @Test("ComputeNode normalizes workgroup size and exposes dispatch and grid sizes")
    func computeNodeGridConfiguration() {
        let counter = StorageBufferNode(count: 1, type: "uint")
        let fn = FunctionNode("gridShape", returnType: "void") { _, builder in
            _ = builder.build(counter.element(ConstNode(uint: 0)).assign(instanceIndex), "void")
            return ConstNode(0, nodeType: "void")
        }
        let kernel = fn.compute(64, [8])
        #expect(kernel.workgroupSize == [8, 1, 1])
        #expect(kernel.dispatchWorkgroups == [8, 1, 1])
        #expect(kernel.gridSize == [64, 1, 1])
        #expect(kernel.count == 64)
        #expect(kernel.dispatchSize == nil)

        kernel.gridSize = [16, 2, 1]
        #expect(kernel.dispatchSize == [2, 2, 1])
        #expect(kernel.workgroupSize == [8, 1, 1])
        #expect(kernel.gridSize == [16, 2, 1])
        #expect(kernel.count == nil)
    }

    @Test("StorageBufferAttribute preserves exact 32-bit words")
    func storageBufferAttributeWords() {
        let attribute = StorageBufferAttribute(count: 2, type: "uint")
        attribute.writeWord(at: 0, 0xffff_ffff)
        attribute.writeWord(at: 1, 0x8000_0001)
        #expect(attribute.uint32Values() == [0xffff_ffff, 0x8000_0001])
        #expect(attribute.int32Values() == [-1, Int32(bitPattern: 0x8000_0001)])
    }

    @Test("Providing storageTexture load and store nodes builds a compute program")
    func storageTextureProgram() throws {
        let texture = StorageTexture(4, 1)
        let output = StorageBufferNode(count: 1, type: "float")
        let kernel = FunctionNode("textureProgram", returnType: "void") { _, builder in
            _ = builder.build(
                StorageTextureNode(
                    texture,
                    uvNode: ConstNode(uint: 0).uvec2(ConstNode(uint: 0)),
                    storeNode: ConstNode(float: 1).vec4(ConstNode(float: 0), ConstNode(float: 0), ConstNode(float: 1)),
                ),
                "void",
            )
            _ = builder.build(BarrierNode(.texture), "void")
            let value = StorageTextureNode(texture, ConstNode(uint: 0).uvec2(ConstNode(uint: 0))).toReadOnly().r
            _ = builder.build(output.element(ConstNode(uint: 0)).assign(value), "void")
            return ConstNode(0, nodeType: "void")
        }.compute(1, [1])
        let program = try kernel.buildComputeProgram()
        #expect(program.storageTextures.count == 1)
        #expect(program.storageTextures[0].access == "read_write")
        #expect(program.source.contains("texture2d<float, access::read_write> nodeStorageTexture0"))
        #expect(program.source.contains("threadgroup_barrier(mem_flags::mem_texture)"))
    }

    @Test("ComputeNode rejects atomic operations on non-integer storage buffers")
    func atomicTypeValidation() {
        let buffer = StorageBufferNode(count: 1, type: "float").toAtomic()
        let kernel = FunctionNode("badAtomic", returnType: "void") { _, builder in
            _ = builder.build(buffer.element(0).atomicAdd(ConstNode(float: 1)), "void")
            return ConstNode(0, nodeType: "void")
        }.compute(1, [1])
        #expect(throws: NodeError.self) {
            _ = try kernel.buildComputeProgram()
        }
    }

    @Test("Compute kernels with function arguments build programs and execute on CPU")
    func computeFunctionArguments() throws {
        let input = StorageBufferNode(count: 4, type: "uint")
        for index in 0..<4 {
            input.value.writeWord(at: index, UInt32((index + 1) * 3))
        }
        let output = StorageBufferNode(count: 4, type: "uint")
        let function = FunctionNode(
            "scaleValues",
            inputs: [("factor", "uint"), ("offset", "uint")],
            returnType: "void",
        ) { args, builder in
            let value = input.element(instanceIndex).mul(args[0]).add(args[1])
            _ = builder.build(output.element(instanceIndex).assign(value), "void")
            return ConstNode(0, nodeType: "void")
        }
        let kernel = function.call(ConstNode(uint: 2), ConstNode(uint: 5)).compute(4, [4])
        let program = try kernel.buildComputeProgram()
        #expect(program.storageBuffers.count == 2)
        #expect(program.source.contains("10u") == false)
        #expect(program.source.contains("2u"))
        #expect(program.source.contains("5u"))
        try kernel.executeCPU()
        #expect(output.value.uint32Values() == [11, 17, 23, 29])
    }

    @Test("Compute function calls with mismatched argument counts report a build error")
    func computeFunctionArgumentMismatch() {
        let output = StorageBufferNode(count: 1, type: "uint")
        let function = FunctionNode(
            "missingArgument",
            inputs: [("factor", "uint"), ("offset", "uint")],
            returnType: "void",
        ) { args, builder in
            _ = builder.build(
                output.element(ConstNode(uint: 0)).assign(args[0].add(args[1])),
                "void",
            )
            return ConstNode(0, nodeType: "void")
        }
        let kernel = function.call(ConstNode(uint: 2)).compute(1, [1])
        #expect(throws: NodeError.self) {
            _ = try kernel.buildComputeProgram()
        }
    }
}
