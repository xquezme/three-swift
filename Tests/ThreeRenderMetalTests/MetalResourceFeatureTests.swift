#if canImport(Metal)
    import Metal
    import Testing
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("Metal resource features", .enabled(if: MTLCreateSystemDefaultDevice() != nil))
    struct MetalResourceFeatureTests {
        private func makeRenderer() throws -> MetalRenderer {
            try MetalRenderer(offscreenWidth: 4, offscreenHeight: 4)
        }

        @Test("Argument buffer encodes buffers and runs in a compute kernel")
        func argumentBufferCompute() throws {
            let renderer = try makeRenderer()
            defer { renderer.dispose() }
            let device = renderer.device

            let inputDescriptor = MTLArgumentDescriptor()
            inputDescriptor.dataType = .pointer
            inputDescriptor.index = 0
            inputDescriptor.access = .readOnly
            inputDescriptor.arrayLength = 1
            let outputDescriptor = MTLArgumentDescriptor()
            outputDescriptor.dataType = .pointer
            outputDescriptor.index = 1
            outputDescriptor.access = .readWrite
            outputDescriptor.arrayLength = 1
            let argumentBuffer = try renderer.makeArgumentBuffer(
                arguments: [inputDescriptor, outputDescriptor],
                bufferIndex: 0,
            )
            #expect(argumentBuffer.encodedLength > 0)
            #expect(argumentBuffer.buffer.length >= argumentBuffer.encodedLength)
            #expect(argumentBuffer.allocatedSize > 0)
            #expect(argumentBuffer.storageMode == .shared)
            #expect(argumentBuffer.metalResource === argumentBuffer.buffer)

            let count = 4
            let inputBuffer = try #require(
                device.makeBuffer(length: count * MemoryLayout<Float>.stride, options: .storageModeShared)
            )
            let outputBuffer = try #require(
                device.makeBuffer(length: count * MemoryLayout<Float>.stride, options: .storageModeShared)
            )
            let input = inputBuffer.contents().bindMemory(to: Float.self, capacity: count)
            let output = outputBuffer.contents().bindMemory(to: Float.self, capacity: count)
            for index in 0..<count {
                input[index] = Float(index + 1)
                output[index] = 0
            }
            argumentBuffer.setBuffer(inputBuffer, offset: 0, index: 0)
            argumentBuffer.setBuffer(outputBuffer, offset: 0, index: 1)
            let encoded = argumentBuffer.buffer.contents().bindMemory(to: UInt64.self, capacity: 2)
            #expect(encoded[0] == inputBuffer.gpuAddress)
            #expect(encoded[1] == outputBuffer.gpuAddress)

            let source = """
                #include <metal_stdlib>
                using namespace metal;
                struct Arguments {
                    device const float *input [[id(0)]];
                    device float *output [[id(1)]];
                };
                kernel void copyArguments(constant Arguments &arguments [[buffer(0)]],
                                          uint id [[thread_position_in_grid]]) {
                    arguments.output[id] = arguments.input[id];
                }
                """
            let library = try device.makeLibrary(source: source, options: nil)
            let function = try #require(library.makeFunction(name: "copyArguments"))
            let pipeline = try device.makeComputePipelineState(function: function)
            let commandBuffer = try #require(renderer.commandQueue.makeCommandBuffer())
            let encoder = try #require(commandBuffer.makeComputeCommandEncoder())
            encoder.setComputePipelineState(pipeline)
            encoder.setBuffer(argumentBuffer.buffer, offset: 0, index: argumentBuffer.bufferIndex)
            encoder.dispatchThreadgroups(
                MTLSize(width: 1, height: 1, depth: 1),
                threadsPerThreadgroup: MTLSize(width: count, height: 1, depth: 1),
            )
            encoder.endEncoding()
            commandBuffer.commit()
            commandBuffer.waitUntilCompleted()
            if let error = commandBuffer.error {
                Issue.record("command buffer error: \(error)")
            }
            #expect(commandBuffer.status == .completed)
            for index in 0..<count {
                #expect(output[index] == Float(index + 1))
            }
        }

        @Test("Indirect command buffer records and executes a render draw")
        func indirectCommandBufferRender() throws {
            let renderer = try makeRenderer()
            defer { renderer.dispose() }
            guard let canvas = renderer.canvas as? OffscreenMetalCanvas else {
                Issue.record("expected an offscreen canvas")
                return
            }
            let device = renderer.device
            let source = """
                #include <metal_stdlib>
                using namespace metal;
                struct VertexOut {
                    float4 position [[position]];
                };
                vertex VertexOut fullscreenVertex(uint vertexID [[vertex_id]]) {
                    float2 positions[3] = {
                        float2(-1.0, -1.0),
                        float2(3.0, -1.0),
                        float2(-1.0, 3.0)
                    };
                    VertexOut out;
                    out.position = float4(positions[vertexID], 0.0, 1.0);
                    return out;
                }
                fragment float4 solidColor() {
                    return float4(0.0, 1.0, 0.0, 1.0);
                }
                """
            let library = try device.makeLibrary(source: source, options: nil)
            let vertexFunction = try #require(library.makeFunction(name: "fullscreenVertex"))
            let fragmentFunction = try #require(library.makeFunction(name: "solidColor"))
            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = vertexFunction
            descriptor.fragmentFunction = fragmentFunction
            descriptor.colorAttachments[0].pixelFormat = canvas.pixelFormat
            descriptor.supportIndirectCommandBuffers = true
            let pipeline = try device.makeRenderPipelineState(descriptor: descriptor)

            let commands = try renderer.makeIndirectCommandBuffer(
                maximumCommandCount: 1,
                commandTypes: .draw,
                inheritPipelineState: true,
                inheritBuffers: true,
            )
            #expect(commands.commandCount == 1)
            commands.renderCommand(at: 0).drawPrimitives(
                vertexStart: 0,
                vertexCount: 3,
            )

            let pass = try #require(
                canvas.makeRenderPassDescriptor(
                    clearColor: MTLClearColor(red: 0, green: 0, blue: 1, alpha: 1)
                )
            )
            let commandBuffer = try #require(renderer.commandQueue.makeCommandBuffer())
            let encoder: any MTLRenderCommandEncoder = try #require(
                commandBuffer.makeRenderCommandEncoder(descriptor: pass)
            )
            encoder.setRenderPipelineState(pipeline)
            encoder.executeCommandsInBuffer(commands.value, range: 0..<1)
            encoder.endEncoding()
            commandBuffer.commit()
            commandBuffer.waitUntilCompleted()
            #expect(commandBuffer.status == .completed)

            let pixels = try canvas.readbackRGBA8(using: renderer.commandQueue)
            #expect(pixels.count == 4 * 4 * 4)
            #expect(pixels[0] == 0)
            #expect(pixels[1] == 255)
            #expect(pixels[2] == 0)
            #expect(pixels[3] == 255)
        }

        #if os(macOS) || os(iOS)
            @Test("Residency set manages allocations and attaches to the command queue")
            func residencySetManagement() throws {
                let renderer = try makeRenderer()
                defer { renderer.dispose() }
                let residency = try renderer.makeResidencySet(label: "TestResidency", initialCapacity: 2)
                #expect(residency.label == "TestResidency")
                #expect(residency.allocationCount == 0)

                let buffer = try #require(
                    renderer.device.makeBuffer(length: 1024, options: .storageModeShared)
                )
                residency.add(buffer)
                residency.commit()
                #expect(residency.contains(buffer))
                #expect(residency.allocationCount == 1)
                residency.requestResidency()
                renderer.attachResidencySet(residency)
                renderer.detachResidencySet(residency)
                residency.remove(buffer)
                residency.commit()
                #expect(!residency.contains(buffer))
                #expect(residency.allocationCount == 0)
                residency.endResidency()
            }
        #endif
    }
#endif
