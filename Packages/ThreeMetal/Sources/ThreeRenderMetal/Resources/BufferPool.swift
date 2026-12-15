import Foundation
import Metal
import Synchronization

/// Tracks the last frame completed by the GPU across actor boundaries.
final class FrameCompletionTracker: Sendable {
    private let completed = Mutex<UInt64>(0)

    func markCompleted(_ frame: UInt64) {
        completed.withLock { value in
            if frame > value { value = frame }
        }
    }

    var completedFrame: UInt64 {
        completed.withLock { $0 }
    }
}

/// Reuses shared Metal buffers after the GPU finishes rendering the frame that last used them.
final class BufferPool {
    private struct Slot {
        let handle: MetalBufferHandle
        let readyFrame: UInt64
    }

    private let device: any MTLDevice
    private let tracker: FrameCompletionTracker
    private var freeSlots: [Int: [Slot]] = [:]
    private var acquiredFrame: [ObjectIdentifier: UInt64] = [:]
    private var currentFrame: UInt64 = 0
    private var freeBytes = 0
    private let alignment = 256
    private let maximumFreeBytes: Int
    private let heapMinimumSize = 8 * 1024 * 1024
    private let heapMaximumAllocation = 1024 * 1024
    private var activeHeap: (any MTLHeap)?

    init(
        device: any MTLDevice,
        tracker: FrameCompletionTracker,
        maximumFreeBytes: Int? = nil,
    ) {
        self.device = device
        self.tracker = tracker
        let workingSet = Int(clamping: device.recommendedMaxWorkingSetSize / 16)
        self.maximumFreeBytes =
            maximumFreeBytes ?? Swift.max(8 * 1024 * 1024, Swift.min(128 * 1024 * 1024, workingSet))
    }

    var frameID: UInt64 { currentFrame }
    var pooledByteCount: Int { freeBytes }

    func beginFrame() {
        currentFrame &+= 1
    }

    func acquire(length: Int) throws -> MetalBufferHandle {
        guard length > 0 else { throw MetalRenderError.bufferCreation }
        let capacity = ((length + alignment - 1) / alignment) * alignment
        let completed = tracker.completedFrame
        if var slots = freeSlots[capacity],
            let index = slots.firstIndex(where: { $0.readyFrame <= completed })
        {
            let slot = slots.remove(at: index)
            freeSlots[capacity] = slots
            acquiredFrame[ObjectIdentifier(slot.handle)] = currentFrame
            return slot.handle
        }
        RenderDiagnostics.recordBufferAllocation()
        let buffer: any MTLBuffer
        if capacity <= heapMaximumAllocation, let suballocated = makeHeapBuffer(length: capacity) {
            buffer = suballocated
        } else {
            guard let created = device.makeBuffer(length: capacity, options: .storageModeShared) else {
                throw MetalRenderError.bufferCreation
            }
            buffer = created
        }
        let handle = MetalBufferHandle(buffer: buffer, length: capacity)
        acquiredFrame[ObjectIdentifier(handle)] = currentFrame
        return handle
    }

    private func makeHeapBuffer(length: Int) -> (any MTLBuffer)? {
        if let activeHeap, activeHeap.maxAvailableSize(alignment: alignment) >= length,
            let buffer = activeHeap.makeBuffer(length: length, options: activeHeap.resourceOptions)
        {
            return buffer
        }
        let descriptor = MTLHeapDescriptor()
        descriptor.storageMode = .shared
        descriptor.hazardTrackingMode = .default
        descriptor.size = Swift.max(heapMinimumSize, length * 8)
        guard let heap = device.makeHeap(descriptor: descriptor) else { return nil }
        activeHeap = heap
        return heap.makeBuffer(length: length, options: heap.resourceOptions)
    }

    func release(_ handle: MetalBufferHandle, lastUsedFrame: UInt64? = nil) {
        let acquired = acquiredFrame.removeValue(forKey: ObjectIdentifier(handle)) ?? currentFrame
        let lastFrame = currentFrame > 0 ? currentFrame - 1 : 0
        let readyFrame = Swift.max(acquired, lastFrame, lastUsedFrame ?? 0)
        freeSlots[handle.length, default: []].append(Slot(handle: handle, readyFrame: readyFrame))
        freeBytes += handle.length
        trimFreeSlots(to: maximumFreeBytes)
    }

    func trim(aggressive: Bool = false) {
        if aggressive {
            removeAll()
            return
        }
        trimFreeSlots(to: maximumFreeBytes)
    }

    func removeAll() {
        freeSlots.removeAll()
        acquiredFrame.removeAll()
        freeBytes = 0
        activeHeap = nil
    }

    private func trimFreeSlots(to budget: Int) {
        guard freeBytes > budget else { return }
        var slots: [(capacity: Int, index: Int, readyFrame: UInt64)] = []
        for (capacity, entries) in freeSlots {
            for (index, slot) in entries.enumerated() {
                slots.append((capacity, index, slot.readyFrame))
            }
        }
        slots.sort { $0.readyFrame < $1.readyFrame }
        var removals: [Int: [Int]] = [:]
        for slot in slots {
            guard freeBytes > budget else { break }
            removals[slot.capacity, default: []].append(slot.index)
            freeBytes -= slot.capacity
        }
        for (capacity, indices) in removals {
            guard var entries = freeSlots[capacity] else { continue }
            for index in indices.sorted(by: >) where index < entries.count {
                entries.remove(at: index)
            }
            if entries.isEmpty {
                freeSlots.removeValue(forKey: capacity)
            } else {
                freeSlots[capacity] = entries
            }
        }
    }
}
