import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath

/// Structure returned by `sampleCurrentDepth`.
nonisolated(unsafe) public let taaCurrentDepthStructType: StructTypeNode = StructTypeNode(
    [
        StructType.StructMember(name: "closestDepth", type: "float"),
        StructType.StructMember(name: "closestPositionTexel", type: "vec2"),
        StructType.StructMember(name: "farthestDepth", type: "float"),
    ],
    name: "TAACurrentDepth",
)

extension Node {
    fileprivate func taaPerspectiveDepth(_ near: Float, _ far: Float, _ reversed: Bool, _ logarithmic: Bool) -> Node {
        let nearNode = ConstNode(float: near)
        let farNode = ConstNode(float: far)
        var d: Node = self
        if reversed { d = d.oneMinus() }
        if logarithmic {
            let viewZ = farNode.add(1).pow(d).sub(1).negate()
            return nearNode.mul(farNode).div(viewZ).add(farNode).div(farNode.sub(nearNode))
        }
        return d
    }
}
extension TextureNode {
    /// Samples the 3x3 neighborhood of a depth texel and returns closest/farthest depth.
    public func sampleCurrentDepth(
        _ positionTexel: Node,
        near: Float,
        far: Float,
        reversedDepth: Bool = false,
        logarithmicDepth: Bool = false,
    ) -> StructNode {
        var closestDepth: Node = ConstNode(float: 2)
        var closestPosition: Node = ConstNode(float: 0).vec2(ConstNode(float: 0))
        var farthestDepth: Node = ConstNode(float: -1)
        for x in -1...1 {
            for y in -1...1 {
                let neighbor = positionTexel.add(ConstNode(float: Float(x)).vec2(ConstNode(float: Float(y))))
                let rawDepth = TextureNode(self.texture, uvNode: neighbor).x
                let depth = (rawDepth).taaPerspectiveDepth(near, far, reversedDepth, logarithmicDepth)
                let closer = depth.lessThan(closestDepth)
                closestDepth = closer.select(depth, closestDepth)
                closestPosition = closer.select(neighbor, closestPosition)
                farthestDepth = farthestDepth.max(depth)
            }
        }
        return StructNode(
            taaCurrentDepthStructType,
            values: [
                "closestDepth": closestDepth,
                "closestPositionTexel": closestPosition,
                "farthestDepth": farthestDepth,
            ],
        )
    }
}
extension TextureNode {
    /// Samples the previous depth buffer and reprojects it into the current view.
    public func samplePreviousDepth(
        _ uvCoord: Node,
        previousCameraProjectionMatrixInverse: Node,
        previousCameraWorldMatrix: Node,
        cameraWorldMatrixInverse: Node,
        cameraNearFar: Node,
        orthographic: Bool = false,
        logarithmicDepth: Bool = false,
    ) -> Node {
        let nearNode = cameraNearFar.x
        let farNode = cameraNearFar.y
        var depth = TextureNode(self.texture, uvNode: uvCoord).x
        if logarithmicDepth {
            depth = farNode.add(1).pow(depth).sub(1).negate()
            depth = nearNode.mul(farNode).div(depth).add(farNode).div(farNode.sub(nearNode))
        }
        let ndc = uvCoord.mul(2).sub(ConstNode(float: 1))
        let clip = ndc.x.vec4(ndc.y, depth.mul(2).sub(1), ConstNode(float: 1))
        let view = previousCameraProjectionMatrixInverse.mul(clip)
        let viewPos = view.x.div(view.w).vec3(view.y.div(view.w), view.z.div(view.w))
        let world = previousCameraWorldMatrix.mul(viewPos.vec4(ConstNode(float: 1)))
        let worldPos = world.x.vec3(world.y, world.z)
        let viewZ = cameraWorldMatrixInverse.mul(worldPos.vec4(ConstNode(float: 1))).z
        if orthographic {
            return nearNode.sub(viewZ).div(farNode.sub(nearNode))
        }
        return nearNode.mul(farNode).div(viewZ).add(farNode).div(farNode.sub(nearNode))
    }
}
