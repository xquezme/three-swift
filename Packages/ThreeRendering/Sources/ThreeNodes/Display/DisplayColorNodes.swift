import Foundation
extension Node {
    /// Applies sepia color grading to a color node.
    public func sepia() -> Node {
        let c = self.vec3()
        return c.dot(Vector3Node(0.393, 0.769, 0.189)).vec4(
            c.dot(Vector3Node(0.349, 0.686, 0.168)),
            c.dot(Vector3Node(0.272, 0.534, 0.131)),
            self.a,
        )
    }
}
extension Node {
    /// Returns a radial gradient from center (white) to edges (black).
    public func circle(_ scale: Node? = nil, _ softness: Node? = nil) -> Node {
        let scaleNode = scale ?? ConstNode(float: 1.0)
        let softnessNode = softness ?? ConstNode(float: 0.5)
        let centered = self.sub(ConstNode(float: 0.5))
        let dist = centered.length().mul(2.0)
        let outer = scaleNode
        let inner = scaleNode.sub(softnessNode.mul(scaleNode))
        return dist.smoothstep(outer, inner)
    }
}
extension Node {
    /// Applies a bleach bypass color effect to a color node.
    public func bleach(_ opacity: Node? = nil) -> Node {
        let opacityNode = opacity ?? ConstNode(float: 1)
        let base = self
        let lum = base.xyz.dot(Vector3Node(0.2126, 0.7152, 0.0722))
        let blend = lum.vec3()
        let l = ConstNode(float: 1.0).min(ConstNode(float: 0.0).max(ConstNode(float: 10.0).mul(lum.sub(0.45))))
        let result1 = blend.mul(base.xyz).mul(2.0)
        let result2 = ConstNode(float: 2.0).mul(blend.oneMinus()).mul(base.xyz.oneMinus()).oneMinus()
        let newColor = result1.mix(result2, l)
        let a2 = base.a.mul(opacityNode)
        let mixRGB = a2.mul(newColor).add(base.xyz.mul(a2.oneMinus()))
        return mixRGB.vec4(base.a)
    }
}
