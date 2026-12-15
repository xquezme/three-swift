/// An animation clip attached to an `Object3D`.
///
/// Animation modules conform their clip types to this protocol so `Object3D`
/// stores typed clip references without depending on higher modules.
public protocol Object3DAnimation: AnyObject {
    /// The clip name.
    var name: String { get }
}
