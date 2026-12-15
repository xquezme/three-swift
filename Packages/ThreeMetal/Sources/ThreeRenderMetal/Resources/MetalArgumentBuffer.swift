import Foundation
import Metal

/// A Metal argument buffer that encodes buffers, textures, samplers, and constant data into one
/// GPU buffer.
///
/// Argument buffers reduce per-draw binding overhead and let shaders read multiple resources
/// through a single buffer binding.
///
/// ```swift
/// let argumentBuffer = try renderer.makeArgumentBuffer(
///     arguments: [descriptor],
///     bufferIndex: 0,
/// )
/// argumentBuffer.setBuffer(vertexBuffer, offset: 0, index: 0)
/// ```
public final class MetalArgumentBuffer {
    /// The Metal argument encoder that defines the argument layout.
    public let encoder: any MTLArgumentEncoder

    /// The GPU buffer that stores the encoded arguments.
    public let buffer: any MTLBuffer

    /// The shader buffer index where the argument buffer is bound.
    public let bufferIndex: Int

    /// Creates an argument buffer from an existing argument encoder.
    ///
    /// - Parameters:
    ///   - encoder: The argument encoder that defines the layout.
    ///   - bufferIndex: The shader buffer index used to bind the argument buffer.
    ///   - additionalLength: Extra bytes reserved after the encoded arguments.
    ///   - storageMode: The storage mode for the backing buffer. Defaults to `.shared`.
    /// - Throws: `MetalRenderError.bufferCreation` when the backing buffer cannot be created.
    public init(
        encoder: any MTLArgumentEncoder,
        bufferIndex: Int = 0,
        additionalLength: Int = 0,
        storageMode: MTLStorageMode = .shared,
    ) throws {
        let encodedLength = encoder.encodedLength
        let length = Swift.max(1, encodedLength + Swift.max(0, additionalLength))
        let alignedLength = (length + 255) & ~255
        let options: MTLResourceOptions
        if storageMode == .shared {
            options = .storageModeShared
        } else if storageMode == .private {
            options = .storageModePrivate
        } else {
            #if os(macOS)
                options = .storageModeManaged
            #else
                options = .storageModeShared
            #endif
        }
        guard let buffer = encoder.device.makeBuffer(length: Swift.max(256, alignedLength), options: options) else {
            throw MetalRenderError.bufferCreation
        }
        self.encoder = encoder
        self.buffer = buffer
        self.bufferIndex = bufferIndex
        encoder.setArgumentBuffer(buffer, offset: 0)
    }

    /// The backing allocation exposed through ``MetalResource``.
    public var metalResource: any MTLResource { buffer }

    /// The encoded argument length in bytes.
    public var encodedLength: Int { encoder.encodedLength }

    /// The required alignment of the encoded arguments in bytes.
    public var alignment: Int { encoder.alignment }

    /// Encodes a buffer binding at an argument index.
    public func setBuffer(_ buffer: (any MTLBuffer)?, offset: Int = 0, index: Int) {
        encoder.setBuffer(buffer, offset: offset, index: index)
    }

    /// Encodes a texture binding at an argument index.
    public func setTexture(_ texture: (any MTLTexture)?, index: Int) {
        encoder.setTexture(texture, index: index)
    }

    /// Encodes a sampler state binding at an argument index.
    public func setSamplerState(_ sampler: (any MTLSamplerState)?, index: Int) {
        encoder.setSamplerState(sampler, index: index)
    }

    /// Encodes a render pipeline state binding at an argument index.
    public func setRenderPipelineState(_ pipelineState: (any MTLRenderPipelineState)?, index: Int) {
        encoder.setRenderPipelineState(pipelineState, index: index)
    }

    /// Encodes an inline constant value at an argument index.
    public func setBytes<T>(of value: inout T, index: Int) {
        withUnsafeBytes(of: &value) { source in
            guard let baseAddress = source.baseAddress else { return }
            setBytes(baseAddress, length: source.count, index: index)
        }
    }

    /// Encodes raw inline constant bytes at an argument index.
    public func setBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) {
        guard length > 0 else { return }
        let destination = encoder.constantData(at: index)
        destination.copyMemory(from: bytes, byteCount: length)
    }

    /// Encodes a nested argument buffer at an argument index of an argument buffer array.
    public func setArgumentBuffer(
        _ argumentBuffer: MetalArgumentBuffer?,
        offset: Int = 0,
        index: Int,
    ) {
        encoder.setArgumentBuffer(
            argumentBuffer?.buffer,
            startOffset: offset,
            arrayElement: index,
        )
    }
}
