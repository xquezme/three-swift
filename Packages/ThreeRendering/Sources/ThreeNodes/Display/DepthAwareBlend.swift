import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
extension TextureNode {
    /// Performs a depth-aware blend between a base scene and a secondary effect.
    public func depthAwareBlend(
        _ blendNode: TextureNode,
        _ depthNode: TextureNode,
        near: Float,
        far: Float,
        blendColor: Color = Color(0xffffff),
        edgeRadius: Float = 2,
        edgeStrength: Float = 2,
        logarithmicDepth: Bool = false,
    ) -> Node {
        let uvNode = self.uvNode
        let nearNode = ConstNode(float: near)
        let farNode = ConstNode(float: far)
        func linearDepth(_ sampleUV: Node) -> Node {
            let depth = TextureNode(depthNode.texture, uvNode: sampleUV).x
            let viewZ: Node
            if logarithmicDepth {
                viewZ = farNode.add(ConstNode(float: 1)).pow(depth).sub(ConstNode(float: 1)).negate()
            } else {
                viewZ = nearNode.mul(farNode).div(farNode.sub(nearNode).mul(depth).sub(farNode))
            }
            return viewZ.negate().sub(nearNode).div(farNode.sub(nearNode)).clamp(0, 1)
        }
        let correctDepth = linearDepth(uvNode)
        let radiusNode = ConstNode(float: edgeRadius)
        let pixelStep = Vector2Node(1 / 16, 1 / 16)
        let offsets: [(Float, Float)] = [
            (0.493393, 0.394269), (0.798547, 0.885922), (0.259143, 0.650754), (0.605322, 0.023588),
            (-0.574681, 0.137452), (-0.430397, -0.638423), (-0.849487, -0.366258), (0.170621, -0.569941),
        ]
        var pushX: Node?
        var pushY: Node?
        var countNode: Node?
        for offset in offsets {
            let ox = ConstNode(float: offset.0).mul(radiusNode)
            let oy = ConstNode(float: offset.1).mul(radiusNode)
            let sampleUV = uvNode.add(ox.mul(pixelStep.x).vec2(oy.mul(pixelStep.y)))
            let sampleDepth = linearDepth(sampleUV)
            let close = sampleDepth.sub(correctDepth).abs().lessThan(ConstNode(float: 0.05).mul(correctDepth))
            let addX = close.select(ox, ConstNode(float: 0))
            let addY = close.select(oy, ConstNode(float: 0))
            let addCount = close.select(ConstNode(float: 1), ConstNode(float: 0))
            pushX = pushX.map { $0.add(addX) } ?? addX
            pushY = pushY.map { $0.add(addY) } ?? addY
            countNode = countNode.map { $0.add(addCount) } ?? addCount
        }
        let safeCount = countNode ?? ConstNode(float: 1).max(ConstNode(float: 1))
        let pushDir = (pushX ?? ConstNode(float: 0)).div(safeCount).vec2((pushY ?? ConstNode(float: 0)).div(safeCount))
        let pushedUV = uvNode.add(pushDir.mul(ConstNode(float: edgeStrength)).mul(pixelStep))
        let sampleUV = pushDir.lengthSq().greaterThan(ConstNode(float: 0)).select(pushedUV, uvNode)
        let bestChoice = TextureNode(blendNode.texture, uvNode: sampleUV).x
        let baseColor = TextureNode(self.texture, uvNode: uvNode)
        return baseColor.mix(Vector4Node(blendColor), bestChoice).vec4()
    }
}
