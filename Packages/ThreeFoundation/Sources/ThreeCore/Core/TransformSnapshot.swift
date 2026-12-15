import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath

/// An immutable snapshot of an object's transform and render state.
///
/// The snapshot contains value copies of every transform field. It can cross isolation
/// boundaries for culling, sorting, and transform work without accessing the source object.
public struct TransformSnapshot: Sendable, Equatable {
    /// The object identifier at snapshot time.
    public let id: Int

    /// The object name at snapshot time.
    public let name: String

    /// The object type at snapshot time.
    public let type: Object3DType

    /// The parent object identifier, when the object has a parent.
    public let parentID: Int?

    /// The child object identifiers at snapshot time.
    public let childrenIDs: [Int]

    /// The up direction used by `lookAt`.
    public let up: Vector3

    /// The local position.
    public let position: Vector3

    /// The local Euler rotation.
    public let rotation: Euler

    /// The local rotation as a quaternion.
    public let quaternion: Quaternion

    /// The local scale.
    public let scale: Vector3

    /// The local transformation matrix.
    public let matrix: Matrix4

    /// The world transformation matrix.
    public let matrixWorld: Matrix4

    /// The model-view matrix.
    public let modelViewMatrix: Matrix4

    /// The normal matrix.
    public let normalMatrix: Matrix3

    /// Whether the engine recomputes the local matrix each frame.
    public let matrixAutoUpdate: Bool

    /// Whether the engine recomputes the world matrix each frame.
    public let matrixWorldAutoUpdate: Bool

    /// Whether the world matrix needs recomputing.
    public let matrixWorldNeedsUpdate: Bool

    /// Whether the object is rendered.
    public let visible: Bool

    /// Whether the object casts shadows.
    public let castShadow: Bool

    /// Whether the object receives shadows.
    public let receiveShadow: Bool

    /// Whether the object participates in frustum culling.
    public let frustumCulled: Bool

    /// The rendering order override.
    public let renderOrder: Int

    /// The layer membership.
    public let layers: Layers
}

extension Object3D {
    /// Returns an immutable snapshot of the object's transform and render state.
    public func transformSnapshot() -> TransformSnapshot {
        TransformSnapshot(
            id: id,
            name: name,
            type: type,
            parentID: parent?.id,
            childrenIDs: children.map(\.id),
            up: up,
            position: position,
            rotation: rotation,
            quaternion: quaternion,
            scale: scale,
            matrix: matrix,
            matrixWorld: matrixWorld,
            modelViewMatrix: modelViewMatrix,
            normalMatrix: normalMatrix,
            matrixAutoUpdate: matrixAutoUpdate,
            matrixWorldAutoUpdate: matrixWorldAutoUpdate,
            matrixWorldNeedsUpdate: matrixWorldNeedsUpdate,
            visible: visible,
            castShadow: castShadow,
            receiveShadow: receiveShadow,
            frustumCulled: frustumCulled,
            renderOrder: renderOrder,
            layers: layers,
        )
    }
}
