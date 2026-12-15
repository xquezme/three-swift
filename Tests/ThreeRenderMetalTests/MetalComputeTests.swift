#if canImport(Metal)
    import Metal
    import Testing
    @_spi(ThreeSwiftInternal) import ThreeCore
    @_spi(ThreeSwiftInternal) import ThreeMath
    @_spi(ThreeSwiftInternal) import ThreeNodes
    @_spi(ThreeSwiftInternal) import ThreeObjects
    @testable import ThreeRenderMetal
    @_spi(ThreeSwiftInternal) import ThreeGeometries

    @MainActor
    @Suite("Metal compute", .enabled(if: MTLCreateSystemDefaultDevice() != nil))
    struct MetalComputeTests {
        private func withRenderer(_ body: @MainActor (MetalRenderer) async throws -> Void) async throws {
            let renderer = try MetalRenderer(offscreenWidth: 1, offscreenHeight: 1)
            defer { renderer.dispose() }
            try await body(renderer)
        }

        private func voidNode() -> Node {
            ConstNode(0, nodeType: "void")
        }

        @Test("Builds a compute program with storage, builtin, and subgroup bindings")
        func buildsComputeProgram() throws {
            let counter = StorageBufferNode(count: 1, type: "uint").toAtomic()
            let kernel = FunctionNode("programKernel", returnType: "void") { _, builder in
                _ = builder.build(counter.element(ConstNode(uint: 0)).atomicAdd(instanceIndex), "void")
                return self.voidNode()
            }.compute(64, [8])
            let program = try kernel.buildComputeProgram()
            #expect(program.source.contains("kernel void nodeComputeKernel("))
            #expect(program.source.contains("device atomic_uint *nodeStorage0 [[buffer(0)]]"))
            #expect(program.source.contains("nodeGlobalId [[thread_position_in_grid]]"))
            #expect(program.storageBuffers.count == 1)
            #expect(program.workgroupSize == [8, 1, 1])
            #expect(program.dispatchSize == [8, 1, 1])
            #expect(program.gridSize == [64, 1, 1])
        }

        @Test("Caches compiled compute pipelines and libraries")
        func cachesComputePipeline() async throws {
            try await withRenderer { renderer in
                let output = StorageBufferNode(count: 4, type: "uint")
                let kernel = FunctionNode("cachedComputeKernel", returnType: "void") { _, builder in
                    _ = builder.build(output.element(instanceIndex).assign(instanceIndex), "void")
                    return self.voidNode()
                }.compute(4, [4])
                try await renderer.computeAsync(kernel)
                #expect(renderer.pipelineCache.computePipelineCount == 1)
                #expect(renderer.pipelineCache.libraryCount == 1)
                let firstCompilations = RenderDiagnostics.snapshot().pipelineCompilations
                try renderer.compute(kernel)
                #expect(renderer.pipelineCache.computePipelineCount == 1)
                #expect(RenderDiagnostics.snapshot().pipelineCompilations == firstCompilations)
                #expect(output.value.uint32Values() == [0, 1, 2, 3])
            }
        }

        @Test("Runs storage buffer atomics across multiple workgroups on Metal")
        func metalStorageAtomics() async throws {
            try await withRenderer { renderer in
                let dispatchCount = 64
                let workgroupSize = 8
                let counter = StorageBufferNode(count: 1, type: "uint").toAtomic()
                let kernel = FunctionNode("metalAtomicAdd", returnType: "void") { _, builder in
                    _ = builder.build(counter.element(ConstNode(uint: 0)).atomicAdd(ConstNode(uint: 1)), "void")
                    return self.voidNode()
                }.compute(dispatchCount, [workgroupSize])
                try await renderer.computeAsync(kernel)
                #expect(counter.value.uint32Values()[0] == UInt32(dispatchCount))

                let output = StorageBufferNode(count: dispatchCount, type: "uint")
                let loadKernel = FunctionNode("metalAtomicLoad", returnType: "void") { _, builder in
                    _ = builder.build(
                        output.element(instanceIndex).assign(counter.element(ConstNode(uint: 0)).atomicLoad()),
                        "void",
                    )
                    return self.voidNode()
                }.compute(dispatchCount, [workgroupSize])
                try renderer.compute(loadKernel)
                for value in output.value.uint32Values() {
                    #expect(value == UInt32(dispatchCount))
                }
            }
        }

        @Test("Runs workgroup arrays, barriers, and atomics on Metal")
        func metalWorkgroupMemory() async throws {
            try await withRenderer { renderer in
                let workgroupSize = 8
                let dispatchCount = 32
                let output = StorageBufferNode(count: dispatchCount, type: "uint")
                let kernel = FunctionNode("metalWorkgroupAtomic", returnType: "void") { _, builder in
                    let counter = WorkgroupInfoNode("uint", 1).toAtomic()
                    _ = builder.build(counter.element(ConstNode(uint: 0)).atomicAdd(ConstNode(uint: 1)), "void")
                    _ = builder.build(BarrierNode(.workgroup), "void")
                    _ = builder.build(
                        output.element(instanceIndex).assign(counter.element(ConstNode(uint: 0)).atomicLoad()),
                        "void",
                    )
                    return self.voidNode()
                }.compute(dispatchCount, [workgroupSize])
                try await renderer.computeAsync(kernel)
                for value in output.value.uint32Values() {
                    #expect(value == UInt32(workgroupSize))
                }

                let shared = StorageBufferNode(count: dispatchCount, type: "uint")
                let neighborOutput = StorageBufferNode(count: dispatchCount, type: "uint")
                let sharedKernel = FunctionNode("metalWorkgroupArray", returnType: "void") { _, builder in
                    let array = WorkgroupInfoNode("uint", workgroupSize)
                    _ = builder.build(
                        array.element(invocationLocalIndex).assign(invocationLocalIndex.add(ConstNode(uint: 1))),
                        "void",
                    )
                    _ = builder.build(BarrierNode(.workgroup), "void")
                    let neighbor = invocationLocalIndex.add(ConstNode(uint: 1)).mod(
                        ConstNode(uint: UInt(workgroupSize))
                    )
                    _ = builder.build(
                        neighborOutput.element(instanceIndex).assign(array.element(neighbor)),
                        "void",
                    )
                    return self.voidNode()
                }.compute(dispatchCount, [workgroupSize])
                try renderer.compute(sharedKernel)
                _ = shared
                let data = neighborOutput.value.uint32Values()
                for index in 0..<dispatchCount {
                    let local = index % workgroupSize
                    #expect(data[index] == UInt32(((local + 1) % workgroupSize) + 1))
                }
            }
        }

        @Test("Runs storage texture writes and texture barriers on Metal")
        func metalStorageTextureBarrier() async throws {
            try await withRenderer { renderer in
                let width = 4
                let storageTex = StorageTexture(width, 1)
                storageTex.type = FloatType
                let output = StorageBufferNode(count: 1, type: "float")
                let kernel = FunctionNode("metalTextureBarrier", returnType: "void") { _, builder in
                    let coord = instanceIndex.uvec2(ConstNode(uint: 0))
                    _ = builder.build(
                        StorageTextureNode(
                            storageTex,
                            uvNode: coord,
                            storeNode: instanceIndex.float().add(1).vec4(
                                ConstNode(float: 0),
                                ConstNode(float: 0),
                                ConstNode(float: 1),
                            ),
                        ).toReadWrite(),
                        "void",
                    )
                    _ = builder.build(BarrierNode(.texture), "void")
                    let readAll = IfNode(instanceIndex.equal(ConstNode(uint: 0))) { inner in
                        var sum: Node = StorageTextureNode(storageTex, ConstNode(uint: 0).uvec2(ConstNode(uint: 0)))
                            .setSampler(false)
                            .toReadWrite()
                            .r
                        for index in 1..<width {
                            sum = sum.add(
                                StorageTextureNode(storageTex, ConstNode(uint: UInt(index)).uvec2(ConstNode(uint: 0)))
                                    .setSampler(false)
                                    .toReadWrite()
                                    .r
                            )
                        }
                        _ = inner.build(output.element(ConstNode(uint: 0)).assign(sum), "void")
                    }
                    _ = builder.build(readAll, "void")
                    return self.voidNode()
                }.compute(width, [width])
                try renderer.compute(kernel)
                #expect(output.value.float32Values()[0] == 10)
            }
        }

        @Test("Runs compute kernels with function arguments on Metal")
        func metalComputeFunctionArguments() async throws {
            try await withRenderer { renderer in
                let input = StorageBufferNode(count: 4, type: "uint")
                for index in 0..<4 {
                    input.value.writeWord(at: index, UInt32((index + 1) * 3))
                }
                let output = StorageBufferNode(count: 4, type: "uint")
                let function = FunctionNode(
                    "metalScaleValues",
                    inputs: [("factor", "uint"), ("offset", "uint")],
                    returnType: "void",
                ) { args, builder in
                    let value = input.element(instanceIndex).mul(args[0]).add(args[1])
                    _ = builder.build(output.element(instanceIndex).assign(value), "void")
                    return self.voidNode()
                }
                let kernel = function.call(ConstNode(uint: 2), ConstNode(uint: 5)).compute(4, [4])
                try await renderer.computeAsync(kernel)
                #expect(output.value.uint32Values() == [11, 17, 23, 29])
            }
        }

        @Test("Inlines nested compute function calls with storage access on Metal")
        func metalNestedComputeFunctionArguments() async throws {
            try await withRenderer { renderer in
                let input = StorageBufferNode(count: 4, type: "uint")
                for index in 0..<4 {
                    input.value.writeWord(at: index, UInt32(index + 1))
                }
                let output = StorageBufferNode(count: 4, type: "uint")
                let helper = FunctionNode(
                    "writeScaled",
                    inputs: [("index", "uint"), ("factor", "uint")],
                    returnType: "void",
                ) { args, builder in
                    _ = builder.build(
                        output.element(args[0]).assign(input.element(args[0]).mul(args[1])),
                        "void",
                    )
                    return self.voidNode()
                }
                let kernel = FunctionNode("nestedKernel", returnType: "void") { _, builder in
                    _ = builder.build(helper.call(instanceIndex, ConstNode(uint: 3)), "void")
                    return self.voidNode()
                }.compute(4, [4])
                try renderer.compute(kernel)
                #expect(output.value.uint32Values() == [3, 6, 9, 12])
            }
        }

        @Test("Dispatches scheduled compute nodes once per render frame")
        func metalScheduledComputeRenderFrame() async throws {
            try await withRenderer { renderer in
                let counter = StorageBufferNode(count: 1, type: "uint").toAtomic()
                var initCount = 0
                let kernel = FunctionNode("scheduledIncrement", returnType: "void") { _, builder in
                    _ = builder.build(counter.element(ConstNode(uint: 0)).atomicAdd(ConstNode(uint: 1)), "void")
                    return self.voidNode()
                }.compute(4, [4]).onInit {
                    initCount += 1
                }
                renderer.addComputeNode(kernel)
                renderer.addComputeNode(kernel)
                #expect(renderer.scheduledComputeNodes.count == 1)

                let scene = Scene()
                let camera = OrthographicCamera(-1, 1, 1, -1, 0.1, 100)
                renderer.render(scene, camera)
                #expect(counter.value.uint32Values()[0] == 4)
                #expect(initCount == 1)

                renderer.render(scene, camera)
                #expect(counter.value.uint32Values()[0] == 8)
                #expect(initCount == 1)

                renderer.removeComputeNode(kernel)
                #expect(renderer.scheduledComputeNodes.isEmpty)
                renderer.render(scene, camera)
                #expect(counter.value.uint32Values()[0] == 8)
            }
        }

        @Test("Dispatches compute nodes from node frame updates")
        func metalComputeNodeFrameDispatch() async throws {
            try await withRenderer { renderer in
                let counter = StorageBufferNode(count: 1, type: "uint").toAtomic()
                let kernel = FunctionNode("frameIncrement", returnType: "void") { _, builder in
                    _ = builder.build(counter.element(ConstNode(uint: 0)).atomicAdd(ConstNode(uint: 1)), "void")
                    return self.voidNode()
                }.compute(4, [4])
                let frame = NodeFrame()
                frame.renderer = renderer
                frame.update()
                frame.updateBeforeNode(kernel)
                #expect(counter.value.uint32Values()[0] == 4)

                frame.updateBeforeNode(kernel)
                #expect(counter.value.uint32Values()[0] == 4)

                frame.update()
                frame.updateBeforeNode(kernel)
                #expect(counter.value.uint32Values()[0] == 8)
            }
        }

        @Test("Runs compute builtins and subgroup operations on Metal")
        func metalSubgroupOperations() async throws {
            try await withRenderer { renderer in
                let workgroupSize = 64
                let workgroupCount = 4
                let count = workgroupSize * workgroupCount
                let dispatchSize = [workgroupCount, 1, 1]
                let groupSizeOut = StorageBufferNode(count: count, type: "uint")
                let sumOut = StorageBufferNode(count: count, type: "uint")
                let broadcastOut = StorageBufferNode(count: count, type: "uint")
                let globalOut = StorageBufferNode(count: count, type: "uint")
                let kernel = FunctionNode("metalSubgroup", returnType: "void") { _, builder in
                    let laneValue = invocationSubgroupIndex.add(ConstNode(uint: 1))
                    _ = builder.build(groupSizeOut.element(instanceIndex).assign(subgroupSize), "void")
                    _ = builder.build(sumOut.element(instanceIndex).assign(laneValue.subgroupAdd()), "void")
                    _ = builder.build(
                        broadcastOut.element(instanceIndex).assign(laneValue.subgroupBroadcastFirst()),
                        "void",
                    )
                    _ = builder.build(globalOut.element(instanceIndex).assign(globalId.x), "void")
                    return self.voidNode()
                }.compute(dispatchSize, [workgroupSize])
                try await renderer.computeAsync(kernel)

                let sizes = groupSizeOut.value.uint32Values()
                let sums = sumOut.value.uint32Values()
                let broadcasts = broadcastOut.value.uint32Values()
                let globals = globalOut.value.uint32Values()
                for index in 0..<count {
                    let size = sizes[index]
                    #expect(size >= 1 && size <= 128)
                    #expect(sums[index] == size * (size + 1) / 2)
                    #expect(broadcasts[index] == 1)
                    #expect(globals[index] == UInt32(index))
                }
            }
        }
    }
#endif
