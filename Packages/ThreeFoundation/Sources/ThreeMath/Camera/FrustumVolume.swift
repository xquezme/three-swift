/// A visibility volume that tests scene objects and sprites.
///
/// `Frustum` and `FrustumArray` conform to this protocol. `Object3D` accepts any
/// conforming volume in `intersectsFrustum(_:)`.
public protocol FrustumVolume {
    /// Returns `true` if the object intersects the volume.
    func intersectsObject(_ object: any Object3DBoundsSource) -> Bool

    /// Returns `true` if the sprite intersects the volume.
    func intersectsSprite(_ sprite: any SpriteFrustumSource) -> Bool
}
