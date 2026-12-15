import Dispatch
import Foundation
import Metal
import QuartzCore
import Synchronization

/// A command recorded for a single Metal render pass.
protocol MetalRenderCommandEncoding: AnyObject {
    func setRenderPipelineState(_ pipelineState: any MTLRenderPipelineState)
    func setDepthStencilState(_ depthStencilState: any MTLDepthStencilState)
    func setCullMode(_ cullMode: MTLCullMode)
    func setTriangleFillMode(_ fillMode: MTLTriangleFillMode)
    func setFrontFacing(_ winding: MTLWinding)
    func setViewport(_ viewport: MTLViewport)
    func setScissorRect(_ scissorRect: MTLScissorRect)
    func setStencilReferenceValue(_ referenceValue: UInt32)
    func setVertexBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int)
    func setFragmentBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int)
    func setVertexBuffer(_ buffer: any MTLBuffer, offset: Int, index: Int)
    func setFragmentBuffer(_ buffer: any MTLBuffer, offset: Int, index: Int)
    func setVertexTexture(_ texture: any MTLTexture, index: Int)
    func setVertexSamplerState(_ sampler: any MTLSamplerState, index: Int)
    func setFragmentTexture(_ texture: any MTLTexture, index: Int)
    func setFragmentSamplerState(_ sampler: any MTLSamplerState, index: Int)
    func drawPrimitives(type: MTLPrimitiveType, vertexStart: Int, vertexCount: Int, instanceCount: Int)
    func drawIndexedPrimitives(
        type: MTLPrimitiveType,
        indexCount: Int,
        indexType: MTLIndexType,
        indexBuffer: any MTLBuffer,
        indexBufferOffset: Int,
        instanceCount: Int,
    )
    func endEncoding()
}

extension MetalRenderCommandEncoding {
    func drawPrimitives(type: MTLPrimitiveType, vertexStart: Int, vertexCount: Int) {
        drawPrimitives(type: type, vertexStart: vertexStart, vertexCount: vertexCount, instanceCount: 1)
    }
}

/// Creates render command encoders for recorded or immediate passes.
protocol RenderPassEncoderFactory: AnyObject {
    func makeRenderCommandEncoder(descriptor: MTLRenderPassDescriptor) throws -> any MetalRenderCommandEncoding
}

/// A Sendable snapshot of the render pass attachments used to recreate a descriptor on the engine.
struct RenderPassDescriptorSnapshot: Sendable {
    var colorTexture: UncheckedSendable<any MTLTexture>?
    var colorResolveTexture: UncheckedSendable<any MTLTexture>?
    var colorSlice = 0
    var colorLevel = 0
    var colorLoadAction: MTLLoadAction = .clear
    var colorStoreAction: MTLStoreAction = .store
    var colorClearColor = MTLClearColor()
    var depthTexture: UncheckedSendable<any MTLTexture>?
    var depthSlice = 0
    var depthLevel = 0
    var depthLoadAction: MTLLoadAction = .clear
    var depthStoreAction: MTLStoreAction = .store
    var depthClearDepth = 1.0
    var stencilTexture: UncheckedSendable<any MTLTexture>?
    var stencilSlice = 0
    var stencilLevel = 0
    var stencilLoadAction: MTLLoadAction = .clear
    var stencilStoreAction: MTLStoreAction = .store
    var stencilClearStencil: UInt32 = 0

    init() {}

    init(_ descriptor: MTLRenderPassDescriptor) {
        colorTexture = descriptor.colorAttachments[0]?.texture.map(UncheckedSendable.init)
        colorResolveTexture = descriptor.colorAttachments[0]?.resolveTexture.map(UncheckedSendable.init)
        colorSlice = descriptor.colorAttachments[0]?.slice ?? 0
        colorLevel = descriptor.colorAttachments[0]?.level ?? 0
        colorLoadAction = descriptor.colorAttachments[0]?.loadAction ?? .clear
        colorStoreAction = descriptor.colorAttachments[0]?.storeAction ?? .store
        colorClearColor = descriptor.colorAttachments[0]?.clearColor ?? MTLClearColor()
        depthTexture = descriptor.depthAttachment?.texture.map(UncheckedSendable.init)
        depthSlice = descriptor.depthAttachment?.slice ?? 0
        depthLevel = descriptor.depthAttachment?.level ?? 0
        depthLoadAction = descriptor.depthAttachment?.loadAction ?? .clear
        depthStoreAction = descriptor.depthAttachment?.storeAction ?? .store
        depthClearDepth = descriptor.depthAttachment?.clearDepth ?? 1.0
        stencilTexture = descriptor.stencilAttachment?.texture.map(UncheckedSendable.init)
        stencilSlice = descriptor.stencilAttachment?.slice ?? 0
        stencilLevel = descriptor.stencilAttachment?.level ?? 0
        stencilLoadAction = descriptor.stencilAttachment?.loadAction ?? .clear
        stencilStoreAction = descriptor.stencilAttachment?.storeAction ?? .store
        stencilClearStencil = descriptor.stencilAttachment?.clearStencil ?? 0
    }

    func makeDescriptor() -> MTLRenderPassDescriptor {
        let descriptor = MTLRenderPassDescriptor()
        if let colorTexture, let color = descriptor.colorAttachments[0] {
            color.texture = colorTexture.value
            color.resolveTexture = colorResolveTexture?.value
            color.slice = colorSlice
            color.level = colorLevel
            color.loadAction = colorLoadAction
            color.storeAction = colorStoreAction
            color.clearColor = colorClearColor
        }
        if let depthTexture, let depth = descriptor.depthAttachment {
            depth.texture = depthTexture.value
            depth.slice = depthSlice
            depth.level = depthLevel
            depth.loadAction = depthLoadAction
            depth.storeAction = depthStoreAction
            depth.clearDepth = depthClearDepth
        }
        if let stencilTexture, let stencil = descriptor.stencilAttachment {
            stencil.texture = stencilTexture.value
            stencil.slice = stencilSlice
            stencil.level = stencilLevel
            stencil.loadAction = stencilLoadAction
            stencil.storeAction = stencilStoreAction
            stencil.clearStencil = stencilClearStencil
        }
        return descriptor
    }
}

/// One recorded command in a render pass.
enum MetalRenderCommand: Sendable {
    case setPipeline(UncheckedSendable<any MTLRenderPipelineState>)
    case setDepthState(UncheckedSendable<any MTLDepthStencilState>)
    case setCullMode(MTLCullMode)
    case setFillMode(MTLTriangleFillMode)
    case setFrontFacing(MTLWinding)
    case setViewport(MTLViewport)
    case setScissorRect(MTLScissorRect)
    case setStencilReference(UInt32)
    case setVertexBytes(offset: Int, length: Int, index: Int)
    case setFragmentBytes(offset: Int, length: Int, index: Int)
    case setVertexBuffer(UncheckedSendable<any MTLBuffer>, offset: Int, index: Int)
    case setFragmentBuffer(UncheckedSendable<any MTLBuffer>, offset: Int, index: Int)
    case setVertexTexture(UncheckedSendable<any MTLTexture>, index: Int)
    case setVertexSampler(UncheckedSendable<any MTLSamplerState>, index: Int)
    case setFragmentTexture(UncheckedSendable<any MTLTexture>, index: Int)
    case setFragmentSampler(UncheckedSendable<any MTLSamplerState>, index: Int)
    case drawPrimitives(type: MTLPrimitiveType, vertexStart: Int, vertexCount: Int, instanceCount: Int)
    case drawIndexedPrimitives(
        type: MTLPrimitiveType,
        indexCount: Int,
        indexType: MTLIndexType,
        indexBuffer: UncheckedSendable<any MTLBuffer>,
        indexBufferOffset: Int,
        instanceCount: Int,
    )
}

/// One recorded render pass.
struct MetalRenderPass: Sendable {
    let descriptor: RenderPassDescriptorSnapshot
    let commands: [MetalRenderCommand]
}

/// A recorded blit operation executed after render passes.
enum MetalBlitCommand: Sendable {
    case generateMipmaps(UncheckedSendable<any MTLTexture>)
    case copyTextureToTexture(
        from: UncheckedSendable<any MTLTexture>,
        sourceSlice: Int,
        sourceLevel: Int,
        sourceOrigin: MTLOrigin,
        sourceSize: MTLSize,
        to: UncheckedSendable<any MTLTexture>,
        destinationSlice: Int,
        destinationLevel: Int,
        destinationOrigin: MTLOrigin,
    )
}

/// A Sendable frame packet submitted to the GPU command engine.
struct MetalRenderPacket: Sendable {
    var passes: [MetalRenderPass]
    var blits: [MetalBlitCommand] = []
    var byteStorage: [UInt8] = []
    var drawable: UncheckedSendable<any CAMetalDrawable>?
    var completion: (@Sendable (Bool) -> Void)?
}

/// Records render encoder commands for submission to the GPU command engine.
final class MetalCommandRecorder: RenderPassEncoderFactory {
    private var passes: [MetalRenderPass] = []
    private var byteStorage: [UInt8] = []

    func makeRenderCommandEncoder(descriptor: MTLRenderPassDescriptor) throws -> any MetalRenderCommandEncoding {
        MetalPassRecorder(
            descriptor: RenderPassDescriptorSnapshot(descriptor),
            recorder: self,
        )
    }

    fileprivate func appendBytes(_ bytes: UnsafeRawPointer, length: Int) -> (offset: Int, length: Int) {
        guard length > 0 else { return (byteStorage.count, 0) }
        let alignment = 16
        let padding = (alignment - (byteStorage.count % alignment)) % alignment
        if padding > 0 {
            byteStorage.append(contentsOf: repeatElement(UInt8(0), count: padding))
        }
        let offset = byteStorage.count
        byteStorage.append(contentsOf: UnsafeRawBufferPointer(start: bytes, count: length))
        return (offset, length)
    }

    fileprivate func appendPass(_ pass: MetalRenderPass) {
        passes.append(pass)
    }

    func finish(
        blits: [MetalBlitCommand] = [],
        drawable: (any CAMetalDrawable)? = nil,
        completion: (@Sendable (Bool) -> Void)? = nil,
    ) -> MetalRenderPacket {
        MetalRenderPacket(
            passes: passes,
            blits: blits,
            byteStorage: byteStorage,
            drawable: drawable.map(UncheckedSendable.init),
            completion: completion,
        )
    }
}

/// Records commands for one render pass into a packet recorder.
private final class MetalPassRecorder: MetalRenderCommandEncoding {
    private let descriptor: RenderPassDescriptorSnapshot
    private let recorder: MetalCommandRecorder
    private var commands: [MetalRenderCommand] = []
    private var ended = false

    init(descriptor: RenderPassDescriptorSnapshot, recorder: MetalCommandRecorder) {
        self.descriptor = descriptor
        self.recorder = recorder
    }

    func setRenderPipelineState(_ pipelineState: any MTLRenderPipelineState) {
        commands.append(.setPipeline(UncheckedSendable(pipelineState)))
    }

    func setDepthStencilState(_ depthStencilState: any MTLDepthStencilState) {
        commands.append(.setDepthState(UncheckedSendable(depthStencilState)))
    }

    func setCullMode(_ cullMode: MTLCullMode) {
        commands.append(.setCullMode(cullMode))
    }

    func setTriangleFillMode(_ fillMode: MTLTriangleFillMode) {
        commands.append(.setFillMode(fillMode))
    }

    func setFrontFacing(_ winding: MTLWinding) {
        commands.append(.setFrontFacing(winding))
    }

    func setViewport(_ viewport: MTLViewport) {
        commands.append(.setViewport(viewport))
    }

    func setScissorRect(_ scissorRect: MTLScissorRect) {
        commands.append(.setScissorRect(scissorRect))
    }

    func setStencilReferenceValue(_ referenceValue: UInt32) {
        commands.append(.setStencilReference(referenceValue))
    }

    func setVertexBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) {
        let range = recorder.appendBytes(bytes, length: length)
        commands.append(.setVertexBytes(offset: range.offset, length: range.length, index: index))
    }

    func setFragmentBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) {
        let range = recorder.appendBytes(bytes, length: length)
        commands.append(.setFragmentBytes(offset: range.offset, length: range.length, index: index))
    }

    func setVertexBuffer(_ buffer: any MTLBuffer, offset: Int, index: Int) {
        commands.append(.setVertexBuffer(UncheckedSendable(buffer), offset: offset, index: index))
    }

    func setFragmentBuffer(_ buffer: any MTLBuffer, offset: Int, index: Int) {
        commands.append(.setFragmentBuffer(UncheckedSendable(buffer), offset: offset, index: index))
    }

    func setVertexTexture(_ texture: any MTLTexture, index: Int) {
        commands.append(.setVertexTexture(UncheckedSendable(texture), index: index))
    }

    func setVertexSamplerState(_ sampler: any MTLSamplerState, index: Int) {
        commands.append(.setVertexSampler(UncheckedSendable(sampler), index: index))
    }

    func setFragmentTexture(_ texture: any MTLTexture, index: Int) {
        commands.append(.setFragmentTexture(UncheckedSendable(texture), index: index))
    }

    func setFragmentSamplerState(_ sampler: any MTLSamplerState, index: Int) {
        commands.append(.setFragmentSampler(UncheckedSendable(sampler), index: index))
    }

    func drawPrimitives(type: MTLPrimitiveType, vertexStart: Int, vertexCount: Int, instanceCount: Int) {
        commands.append(
            .drawPrimitives(
                type: type,
                vertexStart: vertexStart,
                vertexCount: vertexCount,
                instanceCount: instanceCount,
            )
        )
    }

    func drawIndexedPrimitives(
        type: MTLPrimitiveType,
        indexCount: Int,
        indexType: MTLIndexType,
        indexBuffer: any MTLBuffer,
        indexBufferOffset: Int,
        instanceCount: Int,
    ) {
        commands.append(
            .drawIndexedPrimitives(
                type: type,
                indexCount: indexCount,
                indexType: indexType,
                indexBuffer: UncheckedSendable(indexBuffer),
                indexBufferOffset: indexBufferOffset,
                instanceCount: instanceCount,
            )
        )
    }

    func endEncoding() {
        guard !ended else { return }
        ended = true
        recorder.appendPass(MetalRenderPass(descriptor: descriptor, commands: commands))
    }
}

/// Wraps an immediate Metal render command encoder.
final class ImmediateRenderEncoder: MetalRenderCommandEncoding {
    private let encoder: any MTLRenderCommandEncoder

    init(encoder: any MTLRenderCommandEncoder) {
        self.encoder = encoder
    }

    func setRenderPipelineState(_ pipelineState: any MTLRenderPipelineState) {
        encoder.setRenderPipelineState(pipelineState)
    }

    func setDepthStencilState(_ depthStencilState: any MTLDepthStencilState) {
        encoder.setDepthStencilState(depthStencilState)
    }

    func setCullMode(_ cullMode: MTLCullMode) {
        encoder.setCullMode(cullMode)
    }

    func setTriangleFillMode(_ fillMode: MTLTriangleFillMode) {
        encoder.setTriangleFillMode(fillMode)
    }

    func setFrontFacing(_ winding: MTLWinding) {
        encoder.setFrontFacing(winding)
    }

    func setViewport(_ viewport: MTLViewport) {
        encoder.setViewport(viewport)
    }

    func setScissorRect(_ scissorRect: MTLScissorRect) {
        encoder.setScissorRect(scissorRect)
    }

    func setStencilReferenceValue(_ referenceValue: UInt32) {
        encoder.setStencilReferenceValue(referenceValue)
    }

    func setVertexBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) {
        encoder.setVertexBytes(bytes, length: length, index: index)
    }

    func setFragmentBytes(_ bytes: UnsafeRawPointer, length: Int, index: Int) {
        encoder.setFragmentBytes(bytes, length: length, index: index)
    }

    func setVertexBuffer(_ buffer: any MTLBuffer, offset: Int, index: Int) {
        encoder.setVertexBuffer(buffer, offset: offset, index: index)
    }

    func setFragmentBuffer(_ buffer: any MTLBuffer, offset: Int, index: Int) {
        encoder.setFragmentBuffer(buffer, offset: offset, index: index)
    }

    func setVertexTexture(_ texture: any MTLTexture, index: Int) {
        encoder.setVertexTexture(texture, index: index)
    }

    func setVertexSamplerState(_ sampler: any MTLSamplerState, index: Int) {
        encoder.setVertexSamplerState(sampler, index: index)
    }

    func setFragmentTexture(_ texture: any MTLTexture, index: Int) {
        encoder.setFragmentTexture(texture, index: index)
    }

    func setFragmentSamplerState(_ sampler: any MTLSamplerState, index: Int) {
        encoder.setFragmentSamplerState(sampler, index: index)
    }

    func drawPrimitives(type: MTLPrimitiveType, vertexStart: Int, vertexCount: Int, instanceCount: Int) {
        encoder.drawPrimitives(
            type: type,
            vertexStart: vertexStart,
            vertexCount: vertexCount,
            instanceCount: instanceCount,
        )
    }

    func drawIndexedPrimitives(
        type: MTLPrimitiveType,
        indexCount: Int,
        indexType: MTLIndexType,
        indexBuffer: any MTLBuffer,
        indexBufferOffset: Int,
        instanceCount: Int,
    ) {
        encoder.drawIndexedPrimitives(
            type: type,
            indexCount: indexCount,
            indexType: indexType,
            indexBuffer: indexBuffer,
            indexBufferOffset: indexBufferOffset,
            instanceCount: instanceCount,
        )
    }

    func endEncoding() {
        encoder.endEncoding()
    }
}

/// Creates immediate encoders on a command buffer for custom canvases.
final class ImmediatePassEncoderFactory: RenderPassEncoderFactory {
    private let commandBuffer: any MTLCommandBuffer

    init(commandBuffer: any MTLCommandBuffer) {
        self.commandBuffer = commandBuffer
    }

    func makeRenderCommandEncoder(descriptor: MTLRenderPassDescriptor) throws -> any MetalRenderCommandEncoding {
        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else {
            throw MetalRenderError.commandBuffer
        }
        return ImmediateRenderEncoder(encoder: encoder)
    }
}

/// A dedicated serial executor that records and commits render packets off the main actor.
final class MetalGPUCommandEngine: Sendable {
    private let box: MetalBox
    private let queue = DispatchQueue(label: "ThreeSwift.MetalGPUCommandEngine", qos: .userInitiated)
    private let inFlight = DispatchSemaphore(value: 3)
    #if os(macOS) || os(iOS)
        private struct ResidencyState: Sendable {
            var sets: [UncheckedSendable<any MTLResidencySet>?] = [nil, nil, nil]
            var allocations: [[ObjectIdentifier: UncheckedSendable<any MTLAllocation>]] = [[:], [:], [:]]
            var availableSlots: [Int] = [0, 1, 2]
        }
        private let residencyState = Mutex(ResidencyState())
    #endif

    init(box: MetalBox) {
        self.box = box
    }

    func submit(_ packet: MetalRenderPacket) {
        queue.async {
            self.encode(packet)
        }
    }

    func flush() {
        queue.sync {}
    }

    func flushAsync() async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            queue.async {
                continuation.resume()
            }
        }
    }

    private func encode(_ packet: MetalRenderPacket) {
        inFlight.wait()
        #if os(macOS) || os(iOS)
            let slot = acquireResidencySlot()
            func fail() {
                if let slot { releaseResidencySlot(slot) }
                inFlight.signal()
                packet.completion?(false)
            }
        #else
            func fail() {
                inFlight.signal()
                packet.completion?(false)
            }
        #endif
        guard let commandBuffer = box.makeCommandBuffer() else {
            fail()
            return
        }
        for pass in packet.passes {
            let descriptor = pass.descriptor.makeDescriptor()
            guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else {
                fail()
                return
            }
            replay(pass.commands, bytes: packet.byteStorage, on: encoder)
            encoder.endEncoding()
        }
        if !packet.blits.isEmpty {
            guard let blit = commandBuffer.makeBlitCommandEncoder() else {
                fail()
                return
            }
            for command in packet.blits {
                switch command {
                case .generateMipmaps(let texture):
                    blit.generateMipmaps(for: texture.value)
                case .copyTextureToTexture(
                    let from,
                    let sourceSlice,
                    let sourceLevel,
                    let sourceOrigin,
                    let sourceSize,
                    let to,
                    let destinationSlice,
                    let destinationLevel,
                    let destinationOrigin,
                ):
                    blit.copy(
                        from: from.value,
                        sourceSlice: sourceSlice,
                        sourceLevel: sourceLevel,
                        sourceOrigin: sourceOrigin,
                        sourceSize: sourceSize,
                        to: to.value,
                        destinationSlice: destinationSlice,
                        destinationLevel: destinationLevel,
                        destinationOrigin: destinationOrigin,
                    )
                }
            }
            blit.endEncoding()
        }
        #if os(macOS) || os(iOS)
            if let slot {
                applyResidency(slot: slot, to: commandBuffer, packet: packet)
            }
        #endif
        if let drawable = packet.drawable {
            commandBuffer.present(drawable.value)
        }
        let semaphore = inFlight
        let completion = packet.completion
        #if os(macOS) || os(iOS)
            let residencySlot = slot
            commandBuffer.addCompletedHandler { [self] completed in
                if let residencySlot { releaseResidencySlot(residencySlot) }
                semaphore.signal()
                completion?(completed.status == .completed)
            }
        #else
            commandBuffer.addCompletedHandler { completed in
                semaphore.signal()
                completion?(completed.status == .completed)
            }
        #endif
        commandBuffer.commit()
    }

    /// Releases the frame residency sets after all queued frames complete.
    func releaseResidency() {
        #if os(macOS) || os(iOS)
            queue.sync {}
            for _ in 0..<3 {
                inFlight.wait()
            }
            for _ in 0..<3 {
                inFlight.signal()
            }
            residencyState.withLock { state in
                for slot in state.sets.indices {
                    guard let wrapper = state.sets[slot] else { continue }
                    wrapper.value.removeAllAllocations()
                    wrapper.value.commit()
                    wrapper.value.endResidency()
                    state.sets[slot] = nil
                    state.allocations[slot].removeAll()
                }
                state.availableSlots = [0, 1, 2]
            }
        #endif
    }

    #if os(macOS) || os(iOS)
        private func acquireResidencySlot() -> Int? {
            residencyState.withLock { state in state.availableSlots.popLast() }
        }

        private func releaseResidencySlot(_ slot: Int) {
            residencyState.withLock { state in
                guard !state.availableSlots.contains(slot) else { return }
                state.availableSlots.append(slot)
            }
        }

        private func applyResidency(
            slot: Int,
            to commandBuffer: any MTLCommandBuffer,
            packet: MetalRenderPacket,
        ) {
            let resources = residencyResources(for: packet)
            guard !resources.isEmpty else { return }
            var boundSet: UncheckedSendable<any MTLResidencySet>?
            residencyState.withLock { state in
                if state.sets[slot] == nil {
                    let descriptor = MTLResidencySetDescriptor()
                    descriptor.label = "ThreeSwift.FrameResidency"
                    descriptor.initialCapacity = resources.count
                    if let set = try? box.device.makeResidencySet(descriptor: descriptor) {
                        state.sets[slot] = UncheckedSendable(set)
                    }
                }
                guard let setWrapper = state.sets[slot] else { return }
                let set = setWrapper.value
                var newMap: [ObjectIdentifier: UncheckedSendable<any MTLAllocation>] = [:]
                newMap.reserveCapacity(resources.count)
                for resource in resources {
                    newMap[ObjectIdentifier(resource.value as AnyObject)] = resource
                }
                let previous = state.allocations[slot]
                for (id, allocation) in previous where newMap[id] == nil {
                    set.removeAllocation(allocation.value)
                }
                for (id, allocation) in newMap where previous[id] == nil {
                    set.addAllocation(allocation.value)
                }
                state.allocations[slot] = newMap
                set.commit()
                boundSet = setWrapper
            }
            if let boundSet {
                commandBuffer.useResidencySet(boundSet.value)
            }
        }

        private func residencyResources(
            for packet: MetalRenderPacket
        ) -> [UncheckedSendable<any MTLAllocation>] {
            var seen: Set<ObjectIdentifier> = []
            var resources: [UncheckedSendable<any MTLAllocation>] = []
            func add(_ allocation: (any MTLAllocation)?) {
                guard let allocation else { return }
                let id = ObjectIdentifier(allocation as AnyObject)
                if seen.insert(id).inserted {
                    resources.append(UncheckedSendable(allocation))
                }
            }
            func addTexture(_ texture: UncheckedSendable<any MTLTexture>?) {
                if let texture { add(texture.value) }
            }
            func addBuffer(_ buffer: UncheckedSendable<any MTLBuffer>?) {
                if let buffer { add(buffer.value) }
            }
            for pass in packet.passes {
                addTexture(pass.descriptor.colorTexture)
                addTexture(pass.descriptor.colorResolveTexture)
                addTexture(pass.descriptor.depthTexture)
                addTexture(pass.descriptor.stencilTexture)
                for command in pass.commands {
                    switch command {
                    case .setVertexBuffer(let buffer, _, _), .setFragmentBuffer(let buffer, _, _):
                        addBuffer(buffer)
                    case .setVertexTexture(let texture, _), .setFragmentTexture(let texture, _):
                        addTexture(texture)
                    case .drawIndexedPrimitives(_, _, _, let indexBuffer, _, _):
                        addBuffer(indexBuffer)
                    default:
                        break
                    }
                }
            }
            for command in packet.blits {
                switch command {
                case .generateMipmaps(let texture):
                    addTexture(texture)
                case .copyTextureToTexture(let from, _, _, _, _, let to, _, _, _):
                    addTexture(from)
                    addTexture(to)
                }
            }
            return resources
        }
    #endif

    private func replay(
        _ commands: [MetalRenderCommand],
        bytes: [UInt8],
        on encoder: any MTLRenderCommandEncoder,
    ) {
        bytes.withUnsafeBytes { raw in
            let baseAddress = raw.baseAddress
            for command in commands {
                switch command {
                case .setPipeline(let pipeline):
                    encoder.setRenderPipelineState(pipeline.value)
                case .setDepthState(let state):
                    encoder.setDepthStencilState(state.value)
                case .setCullMode(let mode):
                    encoder.setCullMode(mode)
                case .setFillMode(let mode):
                    encoder.setTriangleFillMode(mode)
                case .setFrontFacing(let winding):
                    encoder.setFrontFacing(winding)
                case .setViewport(let viewport):
                    encoder.setViewport(viewport)
                case .setScissorRect(let rect):
                    encoder.setScissorRect(rect)
                case .setStencilReference(let reference):
                    encoder.setStencilReferenceValue(reference)
                case .setVertexBytes(let offset, let length, let index):
                    if let baseAddress, length > 0 {
                        encoder.setVertexBytes(baseAddress.advanced(by: offset), length: length, index: index)
                    }
                case .setFragmentBytes(let offset, let length, let index):
                    if let baseAddress, length > 0 {
                        encoder.setFragmentBytes(baseAddress.advanced(by: offset), length: length, index: index)
                    }
                case .setVertexBuffer(let buffer, let offset, let index):
                    encoder.setVertexBuffer(buffer.value, offset: offset, index: index)
                case .setFragmentBuffer(let buffer, let offset, let index):
                    encoder.setFragmentBuffer(buffer.value, offset: offset, index: index)
                case .setVertexTexture(let texture, let index):
                    encoder.setVertexTexture(texture.value, index: index)
                case .setVertexSampler(let sampler, let index):
                    encoder.setVertexSamplerState(sampler.value, index: index)
                case .setFragmentTexture(let texture, let index):
                    encoder.setFragmentTexture(texture.value, index: index)
                case .setFragmentSampler(let sampler, let index):
                    encoder.setFragmentSamplerState(sampler.value, index: index)
                case .drawPrimitives(let type, let vertexStart, let vertexCount, let instanceCount):
                    encoder.drawPrimitives(
                        type: type,
                        vertexStart: vertexStart,
                        vertexCount: vertexCount,
                        instanceCount: instanceCount,
                    )
                case .drawIndexedPrimitives(
                    let type,
                    let indexCount,
                    let indexType,
                    let indexBuffer,
                    let indexBufferOffset,
                    let instanceCount,
                ):
                    encoder.drawIndexedPrimitives(
                        type: type,
                        indexCount: indexCount,
                        indexType: indexType,
                        indexBuffer: indexBuffer.value,
                        indexBufferOffset: indexBufferOffset,
                        instanceCount: instanceCount,
                    )
                }
            }
        }
    }
}
