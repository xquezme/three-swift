import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeTextures
extension Texture {
    /// Creates a 3D texture sampling node for this texture.
    public func texture3D(_ uvNode: Node? = nil) -> TextureNode {
        let node = TextureNode(self, uvNode: uvNode)
        node.is3D = true
        return node
    }
}
extension Node {
    /// Applies a 3D lookup table color grading effect to a color node.
    public func lut3D(
        _ lutNode: TextureNode,
        size: Float,
        intensity: Node? = nil,
    ) -> Node {
        let intensityNode = intensity ?? ConstNode(float: 1)
        let pixelWidth = ConstNode(float: 1).div(size)
        let halfPixelWidth = ConstNode(float: 0.5).div(size)
        let uvw = halfPixelWidth.vec3().add(self.xyz.mul(ConstNode(float: 1).sub(pixelWidth)))
        let sampled = (lutNode.texture ?? Texture()).texture3D(uvw)
        let lutValue = sampled.xyz.vec4(self.w)
        return self.mix(lutValue, intensityNode).vec4()
    }
}
