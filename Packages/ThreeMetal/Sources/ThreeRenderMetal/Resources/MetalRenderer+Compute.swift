import CoreGraphics
import Foundation
import Metal
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes
extension MetalRenderer {
    /// The compute nodes dispatched automatically during each render frame.
    ///
    /// The renderer dispatches each scheduled node once per ``render(_:_:)`` call, before the
    /// scene draw. Adding the same node more than once has no effect.
    ///
    /// ```js
    /// const kernel = Fn( () => {
    ///     storageBuffer.element( instanceIndex ).assign( instanceIndex );
    /// } )().compute( 64 );
    /// // ComputeNode.updateBefore() dispatches the kernel during the render frame.
    /// ```
    ///
    /// ```swift
    /// let kernel = Fn("writeIndices", returnType: "void") { _, builder in
    ///     _ = builder.build(storageBuffer.element(instanceIndex).assign(instanceIndex), "void")
    ///     return ConstNode(0, nodeType: "void")
    /// }.compute(64)
    /// renderer.scheduledComputeNodes = [kernel]
    /// ```
    public var scheduledComputeNodes: [ComputeNode] {
        get { scheduledComputeNodesStorage }
        set {
            scheduledComputeNodesStorage = []
            for node in newValue where !scheduledComputeNodesStorage.contains(where: { $0 === node }) {
                scheduledComputeNodesStorage.append(node)
            }
        }
    }

    /// Adds a compute node to the automatic render-frame dispatch queue.
    ///
    /// The renderer dispatches the node once per render call until it is removed.
    ///
    /// ```js
    /// const kernel = Fn( () => { /* body */ } )().compute( 64 );
    /// renderer.compute( kernel );
    /// ```
    ///
    /// ```swift
    /// let kernel = Fn("update", returnType: "void") { _, builder in
    ///     return ConstNode(0, nodeType: "void")
    /// }.compute(64)
    /// renderer.addComputeNode(kernel)
    /// ```
    ///
    /// - Parameter computeNode: The compute node to dispatch each render frame.
    public func addComputeNode(_ computeNode: ComputeNode) {
        guard !scheduledComputeNodesStorage.contains(where: { $0 === computeNode }) else { return }
        scheduledComputeNodesStorage.append(computeNode)
    }

    /// Removes a compute node from the automatic render-frame dispatch queue.
    ///
    /// ```swift
    /// renderer.removeComputeNode(kernel)
    /// ```
    ///
    /// - Parameter computeNode: The compute node to remove.
    public func removeComputeNode(_ computeNode: ComputeNode) {
        scheduledComputeNodesStorage.removeAll { $0 === computeNode }
    }

    /// Removes every compute node from the automatic render-frame dispatch queue.
    ///
    /// ```swift
    /// renderer.removeAllComputeNodes()
    /// ```
    public func removeAllComputeNodes() {
        scheduledComputeNodesStorage.removeAll()
    }

    /// The error from the most recent failing compute dispatch.
    ///
    /// Explicit ``compute(_:)`` and ``computeAsync(_:)`` calls throw the same error.
    /// Automatic render-frame dispatches record the error here and continue rendering.
    ///
    /// ```js
    /// renderer.compute( kernel );
    /// ```
    ///
    /// ```swift
    /// try? renderer.compute(kernel)
    /// let error = renderer.lastComputeError
    /// ```
    public var lastComputeError: (any Error)? {
        lastComputeErrorStorage
    }

    /// Compiles and runs a TSL compute node on the Metal GPU.
    ///
    /// The dispatch updates the storage buffers and storage textures attached to the node.
    /// This synchronous entry point is intended for tools and tests.
    public func compute(_ computeNode: ComputeNode) throws {
        do {
            prepareComputeNode(computeNode)
            let plan = try makeComputePlan(computeNode)
            try encodeAndWait(plan)
            try readBack(plan)
            lastComputeErrorStorage = nil
        } catch {
            lastComputeErrorStorage = error
            throw error
        }
    }

    /// Compiles and runs a TSL compute node on the Metal GPU without blocking the main actor.
    ///
    /// The dispatch updates the storage buffers and storage textures attached to the node.
    public func computeAsync(_ computeNode: ComputeNode) async throws {
        do {
            prepareComputeNode(computeNode)
            let plan = try await makeComputePlanAsync(computeNode)
            try await encodeAndWaitAsync(plan)
            try readBack(plan)
            lastComputeErrorStorage = nil
        } catch {
            lastComputeErrorStorage = error
            throw error
        }
    }
    private func prepareComputeNode(_ computeNode: ComputeNode) {
        guard initializedComputeNodeIDs.insert(ObjectIdentifier(computeNode)).inserted else { return }
        computeNode.onInitFunction?()
    }
    private func makeComputePlan(_ computeNode: ComputeNode) throws -> MetalComputePlan {
        let program = try computeNode.buildComputeProgram()
        let pipeline = try pipelineCache.computePipelineState(
            source: program.source,
            functionName: program.functionName,
            material: "compute \(computeNode.name)",
        )
        return try makeComputePlan(program: program, pipeline: pipeline)
    }
    private func makeComputePlanAsync(_ computeNode: ComputeNode) async throws -> MetalComputePlan {
        let program = try computeNode.buildComputeProgram()
        let pipeline = try await pipelineCache.computePipelineStateAsync(
            source: program.source,
            functionName: program.functionName,
            material: "compute \(computeNode.name)",
        )
        return try makeComputePlan(program: program, pipeline: pipeline)
    }
    private func makeComputePlan(
        program: NodeComputeProgram,
        pipeline: any MTLComputePipelineState,
    ) throws -> MetalComputePlan {
        let device = context.device

        var buffers: [(binding: NodeComputeStorageBufferBinding, buffer: any MTLBuffer)] = []
        for binding in program.storageBuffers {
            let bytes = binding.node.value.bytes
            let length = Swift.max(1, bytes.count)
            let buffer: any MTLBuffer
            if bytes.isEmpty {
                guard let created = device.makeBuffer(length: length, options: .storageModeShared) else {
                    throw MetalRenderError.bufferCreation
                }
                buffer = created
            } else {
                guard
                    let created = bytes.withUnsafeBytes({ raw -> (any MTLBuffer)? in
                        guard let base = raw.baseAddress else { return nil }
                        return device.makeBuffer(bytes: base, length: bytes.count, options: .storageModeShared)
                    })
                else {
                    throw MetalRenderError.bufferCreation
                }
                buffer = created
            }
            buffers.append((binding, buffer))
        }

        var uniformBuffer: (any MTLBuffer)?
        if !program.uniforms.isEmpty {
            let packed = program.packUniformBytes()
            guard
                let buffer = packed.withUnsafeBytes({ raw -> (any MTLBuffer)? in
                    guard let base = raw.baseAddress else { return nil }
                    return device.makeBuffer(
                        bytes: base,
                        length: Swift.max(1, packed.count),
                        options: .storageModeShared,
                    )
                })
            else {
                throw MetalRenderError.bufferCreation
            }
            uniformBuffer = buffer
        }

        var textures: [(binding: NodeComputeStorageTextureBinding, texture: any MTLTexture)] = []
        for binding in program.storageTextures {
            guard let storageTexture = binding.node.storageTexture else {
                throw MetalRenderError.invalidRenderTarget("storage texture is missing")
            }
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: Self.pixelFormat(for: storageTexture.type),
                width: Swift.max(1, storageTexture.storageWidth),
                height: Swift.max(1, storageTexture.storageHeight),
                mipmapped: false,
            )
            descriptor.usage = [.shaderRead, .shaderWrite]
            descriptor.storageMode = .shared
            guard let texture = device.makeTexture(descriptor: descriptor) else {
                throw MetalRenderError.textureCreation
            }
            let region = MTLRegionMake2D(
                0,
                0,
                Swift.max(1, storageTexture.storageWidth),
                Swift.max(1, storageTexture.storageHeight),
            )
            let width = texture.width
            let height = texture.height
            let elementCount = width * height * 4
            let count = Swift.min(elementCount, storageTexture.texels.count)
            switch texture.pixelFormat {
            case .rgba32Float:
                var upload = [Float](repeating: 0, count: elementCount)
                for index in 0..<count {
                    upload[index] = Float(storageTexture.texels[index])
                }
                upload.withUnsafeBytes { raw in
                    guard let base = raw.baseAddress else { return }
                    texture.replace(
                        region: region,
                        mipmapLevel: 0,
                        withBytes: base,
                        bytesPerRow: width * 4 * MemoryLayout<Float>.stride,
                    )
                }
            case .rgba16Float:
                var upload = [UInt16](repeating: 0, count: elementCount)
                for index in 0..<count {
                    upload[index] = Self.half(from: Float(storageTexture.texels[index]))
                }
                upload.withUnsafeBytes { raw in
                    guard let base = raw.baseAddress else { return }
                    texture.replace(
                        region: region,
                        mipmapLevel: 0,
                        withBytes: base,
                        bytesPerRow: width * 4 * MemoryLayout<UInt16>.stride,
                    )
                }
            default:
                var upload = [UInt8](repeating: 0, count: elementCount)
                for index in 0..<count {
                    let value = (Float(storageTexture.texels[index]) * 255).rounded()
                    upload[index] = UInt8(Swift.max(0, Swift.min(255, value)))
                }
                upload.withUnsafeBytes { raw in
                    guard let base = raw.baseAddress else { return }
                    texture.replace(
                        region: region,
                        mipmapLevel: 0,
                        withBytes: base,
                        bytesPerRow: width * 4,
                    )
                }
            }
            textures.append((binding, texture))
        }

        return MetalComputePlan(
            program: program,
            pipeline: pipeline,
            buffers: buffers,
            uniformBuffer: uniformBuffer,
            uniformIndex: program.storageBuffers.count,
            textures: textures,
        )
    }
    private func encodeAndWait(_ plan: MetalComputePlan) throws {
        context.engine.flush()
        let commandBuffer = try context.makeCommandBuffer()
        guard let encoder = commandBuffer.makeComputeCommandEncoder() else {
            throw MetalRenderError.commandBuffer
        }
        encode(plan, into: encoder)
        encoder.endEncoding()
        commandBuffer.commit()
        RenderDiagnostics.recordSynchronousGPUWait()
        commandBuffer.waitUntilCompleted()
        guard commandBuffer.status == .completed else {
            throw MetalRenderError.commandBuffer
        }
    }
    private func encodeAndWaitAsync(_ plan: MetalComputePlan) async throws {
        await context.engine.flushAsync()
        let commandBuffer = try context.makeCommandBuffer()
        guard let encoder = commandBuffer.makeComputeCommandEncoder() else {
            throw MetalRenderError.commandBuffer
        }
        encode(plan, into: encoder)
        encoder.endEncoding()
        nonisolated(unsafe) let buffer = commandBuffer
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            buffer.addCompletedHandler { completed in
                if completed.status == .completed {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: MetalRenderError.commandBuffer)
                }
            }
            buffer.commit()
        }
    }
    private func encode(_ plan: MetalComputePlan, into encoder: any MTLComputeCommandEncoder) {
        encoder.setComputePipelineState(plan.pipeline)
        for entry in plan.buffers {
            encoder.setBuffer(entry.buffer, offset: 0, index: entry.binding.index)
        }
        if let uniformBuffer = plan.uniformBuffer {
            encoder.setBuffer(uniformBuffer, offset: 0, index: plan.uniformIndex)
        }
        for entry in plan.textures {
            encoder.setTexture(entry.texture, index: entry.binding.index)
        }
        let workgroup = plan.program.workgroupSize
        let dispatch = plan.program.dispatchSize
        encoder.dispatchThreadgroups(
            MTLSize(width: dispatch[0], height: dispatch[1], depth: dispatch[2]),
            threadsPerThreadgroup: MTLSize(width: workgroup[0], height: workgroup[1], depth: workgroup[2]),
        )
    }
    private func readBack(_ plan: MetalComputePlan) throws {
        for entry in plan.buffers {
            let length = entry.binding.node.value.bytes.count
            guard length > 0 else { continue }
            guard
                let contents = entry.buffer.contents().bindMemory(
                    to: UInt8.self,
                    capacity: length,
                ) as UnsafeMutablePointer<UInt8>?
            else {
                throw MetalRenderError.readbackFailed
            }
            let bytes = Array(UnsafeBufferPointer(start: contents, count: length))
            entry.binding.node.value.replaceBytes(bytes)
        }
        for entry in plan.textures {
            guard let storageTexture = entry.binding.node.storageTexture else { continue }
            let width = entry.texture.width
            let height = entry.texture.height
            let region = MTLRegionMake2D(0, 0, width, height)
            switch entry.texture.pixelFormat {
            case .rgba32Float:
                var values = [Float](repeating: 0, count: width * height * 4)
                values.withUnsafeMutableBytes { raw in
                    guard let base = raw.baseAddress else { return }
                    entry.texture.getBytes(
                        base,
                        bytesPerRow: width * 4 * MemoryLayout<Float>.stride,
                        from: region,
                        mipmapLevel: 0,
                    )
                }
                storageTexture.texels = values.map { Float($0) }
            case .rgba16Float:
                var halves = [UInt16](repeating: 0, count: width * height * 4)
                halves.withUnsafeMutableBytes { raw in
                    guard let base = raw.baseAddress else { return }
                    entry.texture.getBytes(
                        base,
                        bytesPerRow: width * 4 * MemoryLayout<UInt16>.stride,
                        from: region,
                        mipmapLevel: 0,
                    )
                }
                storageTexture.texels = halves.map { Float(Self.float(fromHalf: $0)) }
            default:
                var bytes = [UInt8](repeating: 0, count: width * height * 4)
                bytes.withUnsafeMutableBytes { raw in
                    guard let base = raw.baseAddress else { return }
                    entry.texture.getBytes(
                        base,
                        bytesPerRow: width * 4,
                        from: region,
                        mipmapLevel: 0,
                    )
                }
                storageTexture.texels = bytes.map { Float($0) / 255 }
            }
        }
    }

    private static func pixelFormat(for type: TextureDataType) -> MTLPixelFormat {
        if type == FloatType { return .rgba32Float }
        if type == HalfFloatType { return .rgba16Float }
        return .rgba8Unorm
    }

    private static func half(from value: Float) -> UInt16 {
        Float16(value).bitPattern
    }

    private static func float(fromHalf bits: UInt16) -> Float {
        let sign = UInt32(bits >> 15) << 31
        let exponent = UInt32((bits >> 10) & 0x1F)
        let fraction = UInt32(bits & 0x03FF)
        if exponent == 0 {
            if fraction == 0 { return Float(floatBits: sign) }
            var value = Float(fraction) / 1024
            value *= Float(1.0 / 16384.0)
            return sign == 0 ? value : -value
        }
        if exponent == 31 {
            return sign == 0 ? .infinity : -.infinity
        }
        let floatExponent = exponent + (127 - 15)
        return Float(floatBits: sign | (floatExponent << 23) | (fraction << 13))
    }
}
private struct MetalComputePlan {
    let program: NodeComputeProgram
    let pipeline: any MTLComputePipelineState
    let buffers: [(binding: NodeComputeStorageBufferBinding, buffer: any MTLBuffer)]
    let uniformBuffer: (any MTLBuffer)?
    let uniformIndex: Int
    let textures: [(binding: NodeComputeStorageTextureBinding, texture: any MTLTexture)]
}
extension MetalRenderer: NodeComputeScheduler {}
