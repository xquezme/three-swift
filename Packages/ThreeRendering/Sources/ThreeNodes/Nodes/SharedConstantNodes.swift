import CoreGraphics
import Foundation

extension ConstNode {
    /// Returns a non-assignable constant node for a boolean value.
    public static func nodeObject(_ value: Bool) -> ConstNode {
        let node = ConstNode(value, nodeType: "bool")
        node.assignable = false
        node.isWeak = false
        return node
    }

    /// Returns a non-assignable constant node for a numeric value.
    public static func nodeObject(_ value: Int) -> ConstNode {
        let node = ConstNode(Float(value), nodeType: "float")
        node.assignable = false
        node.isWeak = false
        return node
    }

    /// Returns a non-assignable constant node for a float value.
    public static func nodeObject(_ value: Float) -> ConstNode {
        let node = ConstNode(value, nodeType: "float")
        node.assignable = false
        node.isWeak = false
        return node
    }

    /// Returns a non-assignable constant node for an unsigned integer value.
    public static func nodeObject(_ value: UInt) -> ConstNode {
        let node = ConstNode(value, nodeType: "uint")
        node.assignable = false
        node.isWeak = false
        return node
    }

    /// Returns an assignable constant node with an independent instance.
    public static func nodeObjectAssignable(_ value: Bool) -> ConstNode {
        ConstNode(value, nodeType: "bool").toAssignable()
    }

    /// Returns an assignable constant node with an independent instance.
    public static func nodeObjectAssignable(_ value: Int) -> ConstNode {
        ConstNode(Float(value), nodeType: "float").toAssignable()
    }

    /// Returns an assignable constant node with an independent instance.
    public static func nodeObjectAssignable(_ value: Float) -> ConstNode {
        ConstNode(value, nodeType: "float").toAssignable()
    }

    /// Returns an assignable constant node with an independent instance.
    public static func nodeObjectAssignable(_ value: UInt) -> ConstNode {
        ConstNode(value, nodeType: "uint").toAssignable()
    }

    /// Returns an assignable copy of a constant node.
    public static func nodeObjectAssignable(_ value: ConstNode) -> ConstNode {
        value.assignableCopy()
    }

    /// Returns an independent assignable copy of this constant node.
    public func assignableCopy() -> ConstNode {
        if assignable { return self }
        let copy = ConstNode(value, nodeType: nodeType)
        copy.isWeak = isWeak
        copy.assignable = true
        return copy
    }
}
extension Node {
    /// Returns this node unchanged.
    public func nodeObject() -> Node {
        self
    }
}
extension Node {
    /// Returns an assignable node, copying constants to avoid shared mutation.
    public func nodeObjectAssignable() -> Node {
        if let constant = self as? ConstNode {
            return constant.assignableCopy()
        }
        assignable = true
        return self
    }
}
