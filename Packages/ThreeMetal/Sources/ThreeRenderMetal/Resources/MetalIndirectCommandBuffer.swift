import Foundation
import Metal

/// A CPU-recorded Metal indirect command buffer.
///
/// Indirect command buffers record render commands once and execute them with one encoder call.
/// The pipeline must set `supportIndirectCommandBuffers` to `true`.
///
/// ```swift
/// let commands = try renderer.makeIndirectCommandBuffer(maximumCommandCount: 64)
/// commands.renderCommand(at: 0).drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
/// ```
public final class MetalIndirectCommandBuffer {
    /// The underlying Metal indirect command buffer.
    public let value: any MTLIndirectCommandBuffer

    /// The maximum number of commands in the buffer.
    public let commandCount: Int

    /// The shader buffer index used to bind the indirect command buffer, when applicable.
    public let bufferIndex: Int

    init(
        value: any MTLIndirectCommandBuffer,
        commandCount: Int,
        bufferIndex: Int = 0,
    ) {
        self.value = value
        self.commandCount = commandCount
        self.bufferIndex = bufferIndex
    }

    /// The backing allocation exposed through ``MetalResource``.
    public var metalResource: any MTLResource { value }

    /// Resets all commands in the buffer.
    public func reset() {
        value.reset(0..<commandCount)
    }

    /// Resets commands in a half-open range.
    public func reset(range: Range<Int>) {
        let clampedLower = Swift.max(0, Swift.min(commandCount, range.lowerBound))
        let clampedUpper = Swift.max(clampedLower, Swift.min(commandCount, range.upperBound))
        guard clampedUpper > clampedLower else { return }
        value.reset(clampedLower..<clampedUpper)
    }

    /// Returns the render command encoder for one command slot.
    public func renderCommand(at index: Int) -> MetalIndirectRenderCommand {
        precondition(index >= 0 && index < commandCount, "indirect command index out of range")
        return MetalIndirectRenderCommand(
            value: value.indirectRenderCommandAt(index),
            index: index,
        )
    }
}

/// Records one render command inside an indirect command buffer.
public struct MetalIndirectRenderCommand {
    /// The underlying Metal indirect render command.
    public let value: any MTLIndirectRenderCommand

    /// The command slot index.
    public let index: Int

    /// Resets this command to an empty state.
    public func reset() {
        value.reset()
    }

    /// Sets the render pipeline state used by this command.
    public func setRenderPipelineState(_ pipelineState: any MTLRenderPipelineState) {
        value.setRenderPipelineState(pipelineState)
    }

    /// Sets a vertex buffer at a binding index.
    public func setVertexBuffer(_ buffer: any MTLBuffer, offset: Int = 0, index: Int) {
        value.setVertexBuffer(buffer, offset: offset, at: index)
    }

    /// Sets a fragment buffer at a binding index.
    public func setFragmentBuffer(_ buffer: any MTLBuffer, offset: Int = 0, index: Int) {
        value.setFragmentBuffer(buffer, offset: offset, at: index)
    }

    /// Records a non-indexed draw.
    public func drawPrimitives(
        type: MTLPrimitiveType = .triangle,
        vertexStart: Int,
        vertexCount: Int,
        instanceCount: Int = 1,
        baseInstance: Int = 0,
    ) {
        value.drawPrimitives(
            type,
            vertexStart: vertexStart,
            vertexCount: vertexCount,
            instanceCount: instanceCount,
            baseInstance: baseInstance,
        )
    }

    /// Records an indexed draw.
    public func drawIndexedPrimitives(
        type: MTLPrimitiveType = .triangle,
        indexCount: Int,
        indexType: MTLIndexType,
        indexBuffer: any MTLBuffer,
        indexBufferOffset: Int = 0,
        instanceCount: Int = 1,
        baseVertex: Int = 0,
        baseInstance: Int = 0,
    ) {
        value.drawIndexedPrimitives(
            type,
            indexCount: indexCount,
            indexType: indexType,
            indexBuffer: indexBuffer,
            indexBufferOffset: indexBufferOffset,
            instanceCount: instanceCount,
            baseVertex: baseVertex,
            baseInstance: baseInstance,
        )
    }
}
