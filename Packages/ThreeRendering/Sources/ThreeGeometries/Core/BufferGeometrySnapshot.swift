import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath

/// An immutable snapshot of geometry data for work outside the owning task.
///
/// The snapshot owns private copies of every attribute. Mutating the source geometry does
/// not change the snapshot, and the snapshot can cross isolation boundaries. The snapshot
/// does not copy `userData`.
public struct BufferGeometrySnapshot: Sendable, Equatable {
    /// The geometry identifier at snapshot time.
    public let id: Int

    /// The geometry name at snapshot time.
    public let name: String

    /// The geometry type at snapshot time.
    public let type: GeometryType

    /// Immutable copies of the geometry attributes.
    public let attributes: [GeometryAttributeName: BufferAttributeSnapshot]

    /// An immutable copy of the index attribute, when present.
    public let index: BufferAttributeSnapshot?

    /// Immutable copies of the morph target attributes.
    public let morphAttributes: [GeometryAttributeName: [BufferAttributeSnapshot]]

    /// The cached bounding box at snapshot time, when present.
    public let boundingBox: Box3?

    /// The cached bounding sphere at snapshot time, when present.
    public let boundingSphere: Sphere?

    /// The draw groups at snapshot time.
    public let groups: [GeometryGroup]

    /// The active draw range at snapshot time.
    public let drawRange: DrawRange

    /// Whether morph targets are treated as relative offsets.
    public let morphTargetsRelative: Bool
}

extension BufferGeometry {
    /// Returns an immutable snapshot with private copies of the geometry data.
    public func snapshot() -> BufferGeometrySnapshot {
        var attributeSnapshots: [GeometryAttributeName: BufferAttributeSnapshot] = [:]
        for (name, attribute) in attributes {
            attributeSnapshots[name] = attribute.makeSnapshot()
        }
        var morphSnapshots: [GeometryAttributeName: [BufferAttributeSnapshot]] = [:]
        for (name, attributes) in morphAttributes {
            morphSnapshots[name] = attributes.map { $0.makeSnapshot() }
        }
        return BufferGeometrySnapshot(
            id: id,
            name: name,
            type: type,
            attributes: attributeSnapshots,
            index: index?.snapshot(),
            morphAttributes: morphSnapshots,
            boundingBox: boundingBox,
            boundingSphere: boundingSphere,
            groups: groups,
            drawRange: drawRange,
            morphTargetsRelative: morphTargetsRelative,
        )
    }
}

extension GeometryAttribute {
    fileprivate func makeSnapshot() -> BufferAttributeSnapshot {
        if let buffer = self as? BufferAttribute {
            return buffer.snapshot()
        }
        if let interleaved = self as? InterleavedBufferAttribute {
            let flattened = interleaved.clone()
            return BufferAttributeSnapshot(
                name: interleaved.name,
                array: flattened.array,
                itemSize: flattened.itemSize,
                count: flattened.count,
                normalized: flattened.normalized,
                isPacked: false,
                packingMethod: nil,
                bytes: nil,
                usage: interleaved.data.usage,
                gpuType: FloatType,
                version: interleaved.data.version,
            )
        }
        return clone().snapshot()
    }
}
