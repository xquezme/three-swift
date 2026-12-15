import Foundation
extension Node {
    /// Builds a screen-space bump normal from a world-space height field.
    ///
    /// ```js
    /// const normal = bumpNormal( height );
    /// ```
    ///
    /// ```swift
    /// let normal = bumpNormal(height)
    /// ```
    public func bumpNormal() -> Node {
        let dpdx = PositionNode(.view).dFdx()
        let dpdy = PositionNode(.view).dFdy()
        let normal = NormalNode(.view)
        let r1 = dpdy.cross(normal)
        let r2 = normal.cross(dpdx)
        let det = dpdx.dot(r1)
        let grad = det.sign().mul(self.dFdx().mul(r1).add(self.dFdy().mul(r2)))
        return det.abs().mul(normal).sub(grad).normalize()
    }
}
