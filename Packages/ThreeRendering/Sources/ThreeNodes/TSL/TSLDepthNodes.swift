import Foundation

// MARK: - Orthographic depth conversion
extension Node {
    /// Converts a view-space Z value to an orthographic depth value.
    public func viewZToOrthographicDepth(_ near: Node, _ far: Node) -> Node {
        self.add(near).div(near.sub(far))
    }
}
extension Node {
    /// Converts an orthographic depth value to a view-space Z value.
    public func orthographicDepthToViewZ(_ near: Node, _ far: Node, reversed: Bool = false) -> Node {
        if reversed {
            return far.sub(near).mul(self).sub(far)
        }
        return near.sub(far).mul(self).sub(near)
    }
}
extension Node {
    /// Converts a view-space Z value to a reversed orthographic depth value.
    public func viewZToReversedOrthographicDepth(_ near: Node, _ far: Node) -> Node {
        self.add(far).div(far.sub(near))
    }
}

// MARK: - Perspective depth conversion
extension Node {
    /// Converts a view-space Z value to a perspective depth value.
    public func viewZToPerspectiveDepth(_ near: Node, _ far: Node) -> Node {
        near.add(self).mul(far).div(far.sub(near).mul(self))
    }
}
extension Node {
    /// Converts a perspective depth value to a view-space Z value.
    public func perspectiveDepthToViewZ(_ near: Node, _ far: Node, reversed: Bool = false) -> Node {
        if reversed {
            return near.mul(far).div(near.sub(far).mul(self).sub(near))
        }
        return near.mul(far).div(far.sub(near).mul(self).sub(far))
    }
}
extension Node {
    /// Converts a view-space Z value to a reversed perspective depth value.
    public func viewZToReversedPerspectiveDepth(_ near: Node, _ far: Node) -> Node {
        near.mul(self.add(far)).div(self.mul(near.sub(far)))
    }
}

// MARK: - Logarithmic depth conversion
extension Node {
    /// Converts a view-space Z value to a logarithmic depth value.
    public func viewZToLogarithmicDepth(_ near: Node, _ far: Node) -> Node {
        let clampedNear = near.max(TSL.EPSILON)
        let numerator = self.mul(-1).div(clampedNear).log2()
        let denominator = far.div(clampedNear).log2()
        return numerator.div(denominator)
    }
}
extension Node {
    /// Converts a logarithmic depth value to a view-space Z value.
    public func logarithmicDepthToViewZ(_ near: Node, _ far: Node) -> Node {
        let exponent = self.mul(far.div(near).log())
        return ConstNode(float: 2.718281828459045).pow(exponent).mul(near).mul(-1)
    }
}
