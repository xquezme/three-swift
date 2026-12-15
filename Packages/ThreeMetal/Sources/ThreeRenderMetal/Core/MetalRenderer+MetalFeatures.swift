import Foundation
import Metal
extension MetalRenderer {
    /// Creates an argument buffer with the supplied argument descriptors.
    ///
    /// ```swift
    /// let descriptor = MTLArgumentDescriptor()
    /// descriptor.dataType = .float
    /// descriptor.index = 0
    /// let argumentBuffer = try renderer.makeArgumentBuffer(arguments: [descriptor])
    /// ```
    ///
    /// - Parameters:
    ///   - arguments: The argument descriptors that define the buffer layout.
    ///   - bufferIndex: The shader buffer index used to bind the argument buffer. Defaults to 0.
    ///   - additionalLength: Extra bytes reserved after the encoded arguments. Defaults to 0.
    ///   - storageMode: The storage mode for the backing buffer. Defaults to `.shared`.
    /// - Throws: `MetalRenderError.bufferCreation` when the argument buffer cannot be created.
    public func makeArgumentBuffer(
        arguments: [MTLArgumentDescriptor],
        bufferIndex: Int = 0,
        additionalLength: Int = 0,
        storageMode: MTLStorageMode = .shared,
    ) throws -> MetalArgumentBuffer {
        guard let encoder = context.device.makeArgumentEncoder(arguments: arguments) else {
            throw MetalRenderError.bufferCreation
        }
        return try MetalArgumentBuffer(
            encoder: encoder,
            bufferIndex: bufferIndex,
            additionalLength: additionalLength,
            storageMode: storageMode,
        )
    }

    /// Creates an indirect command buffer that records render or compute commands.
    ///
    /// ```swift
    /// let commands = try renderer.makeIndirectCommandBuffer(maximumCommandCount: 32)
    /// commands.renderCommand(at: 0).drawPrimitives(vertexStart: 0, vertexCount: 3)
    /// ```
    ///
    /// - Parameters:
    ///   - maximumCommandCount: The number of command slots in the buffer.
    ///   - commandTypes: The command types that the buffer can contain. Defaults to draws.
    ///   - inheritPipelineState: Whether commands inherit the pipeline state from the encoder.
    ///   - inheritBuffers: Whether commands inherit buffers from the encoder.
    ///   - maxVertexBufferBindCount: The maximum vertex buffer binding index available per command.
    ///   - maxFragmentBufferBindCount: The maximum fragment buffer binding index available per command.
    ///   - label: An optional diagnostic label.
    ///   - bufferIndex: The shader buffer index used to bind the buffer. Defaults to 0.
    /// - Throws: `MetalRenderError.commandBuffer` when the buffer cannot be created.
    public func makeIndirectCommandBuffer(
        maximumCommandCount: Int,
        commandTypes: MTLIndirectCommandType = .draw,
        inheritPipelineState: Bool = true,
        inheritBuffers: Bool = false,
        maxVertexBufferBindCount: Int = 0,
        maxFragmentBufferBindCount: Int = 0,
        label: String? = nil,
        bufferIndex: Int = 0,
    ) throws -> MetalIndirectCommandBuffer {
        guard maximumCommandCount > 0 else {
            throw MetalRenderError.commandBuffer
        }
        let descriptor = MTLIndirectCommandBufferDescriptor()
        descriptor.commandTypes = commandTypes
        descriptor.inheritPipelineState = inheritPipelineState
        descriptor.inheritBuffers = inheritBuffers
        descriptor.maxVertexBufferBindCount = Swift.max(0, maxVertexBufferBindCount)
        descriptor.maxFragmentBufferBindCount = Swift.max(0, maxFragmentBufferBindCount)
        guard
            let buffer = context.device.makeIndirectCommandBuffer(
                descriptor: descriptor,
                maxCommandCount: maximumCommandCount,
                options: .storageModePrivate,
            )
        else {
            throw MetalRenderError.commandBuffer
        }
        buffer.label = label
        return MetalIndirectCommandBuffer(
            value: buffer,
            commandCount: maximumCommandCount,
            bufferIndex: bufferIndex,
        )
    }

    #if os(macOS) || os(iOS)
        /// Creates a residency set on the renderer's Metal device.
        ///
        /// ```swift
        /// let residency = try renderer.makeResidencySet(label: "Scene")
        /// ```
        ///
        /// - Parameters:
        ///   - label: An optional diagnostic label.
        ///   - initialCapacity: The expected allocation count.
        /// - Returns: A new residency set that is not yet attached to the render queue.
        /// - Throws: `MetalRenderError.bufferCreation` when the set cannot be created.
        public func makeResidencySet(
            label: String? = nil,
            initialCapacity: Int = 0,
        ) throws -> MetalResidencySet {
            try MetalResidencySet(
                device: context.device,
                label: label,
                initialCapacity: initialCapacity,
            )
        }

        /// Attaches a residency set to the renderer's command queue.
        ///
        /// Commands submitted to the queue keep the allocations in the set resident.
        ///
        /// - Parameter set: The residency set to attach.
        public func attachResidencySet(_ set: MetalResidencySet) {
            guard (set.device as AnyObject) === (context.device as AnyObject) else { return }
            context.commandQueue.addResidencySet(set.value)
        }

        /// Detaches a residency set from the renderer's command queue.
        ///
        /// - Parameter set: The residency set to detach.
        public func detachResidencySet(_ set: MetalResidencySet) {
            guard (set.device as AnyObject) === (context.device as AnyObject) else { return }
            context.commandQueue.removeResidencySet(set.value)
        }
    #endif
}
