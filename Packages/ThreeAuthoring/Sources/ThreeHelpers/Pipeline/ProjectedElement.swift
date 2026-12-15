/// A projected renderable element sorted by depth.
public protocol ProjectedElement: AnyObject {
    /// The projected depth value.
    var z: Float { get }
}
