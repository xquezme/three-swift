import Metal

/// Wraps a Metal resource for transport in a recorded command packet.
///
/// The GPU command engine reads and writes these resources on its serial queue after the owner
/// records the packet. The packet never mutates the resource. This container and
/// `MetalBox` are the only types in the package declared `@unchecked Sendable`.
struct UncheckedSendable<Value>: @unchecked Sendable {
    let value: Value

    init(_ value: Value) {
        self.value = value
    }
}

/// Audited container for the Metal objects owned by a renderer context.
///
/// `MetalBox` and `UncheckedSendable` are the only types in the package declared
/// `@unchecked Sendable`. The unchecked conformance is sound for the way the box is used:
/// `MTLDevice`, `MTLCommandQueue`, libraries, pipeline states, textures, and buffers are
/// immutable or internally synchronized for the operations exposed here, and every caller
/// reaches the box from `MetalContext` or from the single serial command
/// queue owned by the renderer. No mutable state is shared across threads.
final class MetalBox: @unchecked Sendable {
    let device: any MTLDevice
    let commandQueue: any MTLCommandQueue

    init(device: any MTLDevice) throws {
        guard let commandQueue = device.makeCommandQueue() else {
            throw MetalRenderError.commandBuffer
        }
        self.device = device
        self.commandQueue = commandQueue
    }

    func makeLibrary(source: String, options: MTLCompileOptions? = nil) throws -> any MTLLibrary {
        try device.makeLibrary(source: source, options: options)
    }

    func makeRenderPipelineState(descriptor: MTLRenderPipelineDescriptor) throws -> any MTLRenderPipelineState {
        try device.makeRenderPipelineState(descriptor: descriptor)
    }

    func makeTexture(descriptor: MTLTextureDescriptor) throws -> any MTLTexture {
        guard let texture = device.makeTexture(descriptor: descriptor) else {
            throw MetalRenderError.textureCreation
        }
        return texture
    }

    func makeBuffer(length: Int, options: MTLResourceOptions) throws -> any MTLBuffer {
        guard length > 0 else { throw MetalRenderError.bufferCreation }
        guard let buffer = device.makeBuffer(length: length, options: options) else {
            throw MetalRenderError.bufferCreation
        }
        return buffer
    }

    func makeBuffer(bytes: UnsafeRawPointer, length: Int, options: MTLResourceOptions) throws -> any MTLBuffer {
        guard length > 0 else { throw MetalRenderError.bufferCreation }
        guard let buffer = device.makeBuffer(bytes: bytes, length: length, options: options) else {
            throw MetalRenderError.bufferCreation
        }
        return buffer
    }

    func makeCommandBuffer() -> (any MTLCommandBuffer)? {
        commandQueue.makeCommandBuffer()
    }
}
