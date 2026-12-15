import Metal

/// A Swift wrapper around a Metal resource.
///
/// Conforming types expose the underlying allocation for residency, heap inspection, and
/// purgeable-state control.
///
/// ```swift
/// let buffer = argumentBuffer.metalResource
/// _ = argumentBuffer.setPurgeableState(.volatile)
/// ```
public protocol MetalResource {
    /// The underlying Metal resource.
    var metalResource: any MTLResource { get }
}

extension MetalResource {
    /// The allocated size of the resource in bytes.
    public var allocatedSize: Int { metalResource.allocatedSize }

    /// The storage mode of the resource.
    public var storageMode: MTLStorageMode { metalResource.storageMode }

    /// The CPU cache mode of the resource.
    public var cpuCacheMode: MTLCPUCacheMode { metalResource.cpuCacheMode }

    /// The hazard tracking mode of the resource.
    public var hazardTrackingMode: MTLHazardTrackingMode { metalResource.hazardTrackingMode }

    /// The heap that owns this resource, if any.
    public var heap: (any MTLHeap)? { metalResource.heap }

    /// Sets the purgeable state and returns the previous state.
    @discardableResult
    public func setPurgeableState(_ state: MTLPurgeableState) -> MTLPurgeableState {
        metalResource.setPurgeableState(state)
    }
}

extension MetalArgumentBuffer: MetalResource {}

extension MetalIndirectCommandBuffer: MetalResource {}
