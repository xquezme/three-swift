import Foundation
import Metal

#if os(macOS) || os(iOS)
    /// A Metal residency set that groups allocations for frame-scoped residency.
    ///
    /// Residency sets reduce page-fault stalls and driver overhead when a frame touches many
    /// long-lived buffers, textures, or heaps.
    ///
    /// ```swift
    /// let residency = try renderer.makeResidencySet(label: "SceneResources")
    /// residency.add(texture)
    /// residency.commit()
    /// renderer.attachResidencySet(residency)
    /// ```
    public final class MetalResidencySet {
        /// The device that owns the residency set.
        public let device: any MTLDevice

        /// The underlying Metal residency set.
        public let value: any MTLResidencySet

        /// The diagnostic label of the residency set.
        public let label: String?

        /// Creates a residency set on a Metal device.
        ///
        /// - Parameters:
        ///   - device: The Metal device. Defaults to the system default device.
        ///   - label: An optional diagnostic label.
        ///   - initialCapacity: The expected allocation count used to size internal storage.
        /// - Throws: `MetalRenderError.bufferCreation` when the set cannot be created.
        public init(
            device: (any MTLDevice)? = nil,
            label: String? = nil,
            initialCapacity: Int = 0,
        ) throws {
            guard let device = device ?? MTLCreateSystemDefaultDevice() else {
                throw MetalRenderError.noDevice
            }
            let descriptor = MTLResidencySetDescriptor()
            descriptor.label = label
            descriptor.initialCapacity = Swift.max(0, initialCapacity)
            guard let set = try? device.makeResidencySet(descriptor: descriptor) else {
                throw MetalRenderError.bufferCreation
            }
            self.device = device
            self.value = set
            self.label = label
        }

        /// The memory footprint of the set at the last commit in bytes.
        public var allocatedSize: Int { Int(clamping: value.allocatedSize) }

        /// The number of allocations in the set, including uncommitted changes.
        public var allocationCount: Int { value.allocationCount }

        /// Adds an allocation to the set. Call ``commit()`` to apply the change.
        public func add(_ allocation: any MTLAllocation) {
            value.addAllocation(allocation)
        }

        /// Adds a buffer to the set. Call ``commit()`` to apply the change.
        public func add(_ buffer: any MTLBuffer) {
            value.addAllocation(buffer)
        }

        /// Adds a wrapped Metal resource to the set. Call ``commit()`` to apply the change.
        public func add<Resource: MetalResource>(_ resource: Resource) {
            value.addAllocation(resource.metalResource)
        }

        /// Adds wrapped Metal resources to the set. Call ``commit()`` to apply the change.
        public func add<Resources: Sequence>(contentsOf resources: Resources) where Resources.Element: MetalResource {
            for resource in resources {
                value.addAllocation(resource.metalResource)
            }
        }

        /// Adds a texture to the set. Call ``commit()`` to apply the change.
        public func add(_ texture: any MTLTexture) {
            value.addAllocation(texture)
        }

        /// Adds a heap to the set. Call ``commit()`` to apply the change.
        public func add(_ heap: any MTLHeap) {
            value.addAllocation(heap)
        }

        /// Removes an allocation from the set. Call ``commit()`` to apply the change.
        public func remove(_ allocation: any MTLAllocation) {
            value.removeAllocation(allocation)
        }

        /// Removes all allocations from the set. Call ``commit()`` to apply the change.
        public func removeAll() {
            value.removeAllAllocations()
        }

        /// Returns whether the set contains an allocation, including uncommitted changes.
        public func contains(_ allocation: any MTLAllocation) -> Bool {
            value.containsAllocation(allocation)
        }

        /// Applies pending allocation changes to the set.
        public func commit() {
            value.commit()
        }

        /// Requests that the set and its committed allocations become resident.
        public func requestResidency() {
            value.requestResidency()
        }

        /// Requests that the set and its committed allocations become non-resident.
        public func endResidency() {
            value.endResidency()
        }
    }
#endif
