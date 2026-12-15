import CoreGraphics
import Foundation
extension TextureNode {
    /// Computes a soft-particle opacity node from scene depth and view-space position.
    public func softParticles(
        opacity: Node? = nil,
        distance: Node? = nil,
        contrast: Node? = nil,
        cameraNear: Float,
        cameraFar: Float,
    ) -> Node {
        let opacityNode = opacity ?? ConstNode(float: 1)
        let distanceNode = distance ?? ConstNode(float: 1)
        let contrastNode = contrast ?? ConstNode(float: 2)
        let nearNode = ConstNode(float: cameraNear)
        let farNode = ConstNode(float: cameraFar)
        let sceneDepth = TextureNode(texture, uvNode: UVNode()).x
        let sceneViewZ = nearNode.mul(farNode).div(farNode.sub(nearNode).mul(sceneDepth).sub(farNode))
        let depthDelta = PositionNode(.view).z.sub(sceneViewZ).div(distanceNode).saturate()
        let aboveHalf = depthDelta.greaterThan(0.5)
        let folded = aboveHalf.select(depthDelta.oneMinus(), depthDelta)
        let output = folded.mul(2).saturate().pow(contrastNode).mul(0.5)
        let curve = aboveHalf.select(output.oneMinus(), output)
        return opacityNode.mul(curve)
    }
}
