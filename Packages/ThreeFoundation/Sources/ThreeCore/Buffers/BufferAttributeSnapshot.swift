import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath

/// An immutable snapshot of a buffer attribute for work outside the owning task.
///
/// The snapshot owns a copy of the attribute bytes. Mutating the source attribute does not
/// change the snapshot, and the snapshot can cross isolation boundaries.
public struct BufferAttributeSnapshot: Sendable, Equatable {
    /// The attribute name.
    public let name: String

    /// A copy of the attribute data.
    public var array: TypedArray { storage.copy() }

    private let storage: TypedArray

    /// The number of values associated with each vertex.
    public let itemSize: Int

    /// The number of items stored in the attribute.
    public let count: Int

    /// Whether integer data are normalized.
    public let normalized: Bool

    /// Whether the attribute data use a packed encoding.
    public let isPacked: Bool

    /// The packing method used for the attribute data.
    public let packingMethod: AttributePackingMethod?

    /// The byte size of the packed attribute data.
    public let bytes: Int?

    /// The intended usage pattern of the data store.
    public let usage: Usage

    /// The bound GPU type for shader integer attributes.
    public let gpuType: TextureDataType

    /// The attribute version at snapshot time.
    public let version: Int

    public init(
        name: String,
        array: TypedArray,
        itemSize: Int,
        count: Int,
        normalized: Bool,
        isPacked: Bool,
        packingMethod: AttributePackingMethod?,
        bytes: Int?,
        usage: Usage,
        gpuType: TextureDataType,
        version: Int,
    ) {
        self.name = name
        self.storage = array.copy()
        self.itemSize = itemSize
        self.count = count
        self.normalized = normalized
        self.isPacked = isPacked
        self.packingMethod = packingMethod
        self.bytes = bytes
        self.usage = usage
        self.gpuType = gpuType
        self.version = version
    }

    /// Creates a snapshot with a private copy of the attribute bytes.
    public func copy() -> BufferAttributeSnapshot {
        BufferAttributeSnapshot(
            name: name,
            array: storage,
            itemSize: itemSize,
            count: count,
            normalized: normalized,
            isPacked: isPacked,
            packingMethod: packingMethod,
            bytes: bytes,
            usage: usage,
            gpuType: gpuType,
            version: version,
        )
    }
}

extension BufferAttribute {
    /// Returns an immutable snapshot with a private copy of the attribute bytes.
    public func snapshot() -> BufferAttributeSnapshot {
        BufferAttributeSnapshot(
            name: name,
            array: array,
            itemSize: itemSize,
            count: count,
            normalized: normalized,
            isPacked: isPacked,
            packingMethod: packingMethod,
            bytes: bytes,
            usage: usage,
            gpuType: gpuType,
            version: version,
        )
    }
}
