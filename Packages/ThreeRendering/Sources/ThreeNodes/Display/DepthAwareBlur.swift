import CoreGraphics
import Foundation
extension TextureNode {
    /// Applies one separable, depth-aware blur pass to a texture node.
    public func depthAwareBlur(
        _ depthNode: TextureNode,
        _ directionNode: Node,
        near: Float,
        far: Float,
        sharpness: Node? = nil,
        radius: Node? = nil,
        logarithmicDepth: Bool = false,
    ) -> Node {
        let sharpnessNode = sharpness ?? ConstNode(float: 2)
        let radiusNode = radius ?? ConstNode(float: 1)
        let baseUV = UVNode()
        let nearNode = ConstNode(float: near)
        let farNode = ConstNode(float: far)
        func viewZ(_ coordinate: Node) -> Node {
            let depth = TextureNode(depthNode.texture, uvNode: coordinate).x
            if logarithmicDepth {
                return farNode.add(ConstNode(float: 1)).pow(depth).sub(ConstNode(float: 1)).negate()
            }
            let numerator = nearNode.mul(farNode)
            let denominator = farNode.sub(nearNode).mul(depth).sub(farNode)
            return numerator.div(denominator)
        }
        let centerViewZ = viewZ(baseUV)
        var sum: Node?
        var weightSum: Node?
        for i in -2...2 {
            let fi = ConstNode(float: Float(i))
            let sampleUV = baseUV.add(directionNode.mul(fi))
            let spatial = fi.mul(fi).mul(-0.5).exp()
            let depthDelta = viewZ(sampleUV).sub(centerViewZ).abs().div(radiusNode).mul(sharpnessNode).negate()
            let depthWeight = depthDelta.exp()
            let weight = spatial.mul(depthWeight)
            let sample = TextureNode(self.texture, uvNode: sampleUV).x.mul(weight)
            sum = sum.map { $0.add(sample) } ?? sample
            weightSum = weightSum.map { $0.add(weight) } ?? weight
        }
        return (sum ?? ConstNode(float: 0)).div(weightSum ?? ConstNode(float: 1).max(ConstNode(float: 0.0001)))
    }
}
