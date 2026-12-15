import CoreGraphics
import Foundation

/// Projects a world position onto a ground-clipped sphere for environment cube sampling.
nonisolated(unsafe) public let getGroundProjectedNormal: FunctionNode = FunctionNode(
    "getGroundProjectedNormal",
    inputs: [("radiusNode", "float"), ("heightNode", "float")],
    returnType: "vec3",
) { inputs, _ in
    let radius = inputs[0]
    let height = inputs[1]
    let p = PositionNode(.world).sub(CameraNode(.position)).normalize()
    let camPos = CameraNode(.position).sub(ConstNode(float: 0).vec3(height, ConstNode(float: 0)))
    let b = camPos.dot(p)
    let c = camPos.dot(camPos).sub(radius.mul(radius))
    let h = b.mul(b).sub(c)
    let intersection = h.greaterThanEqual(0).select(h.sqrt().sub(b), ConstNode(float: -1))
    let up = ConstNode(float: 0).vec3(ConstNode(float: 1), ConstNode(float: 0))
    let diskCenter = ConstNode(float: 0).vec3(height.negate(), ConstNode(float: 0))
    let d = p.dot(up)
    let o = camPos.sub(diskCenter)
    let safeD = d.lessThan(-1e-7).select(d, ConstNode(float: -1e-7))
    let t = up.dot(o).negate().div(safeD)
    let q = o.add(p.mul(t))
    let insideDisk = q.dot(q).lessThan(radius.mul(radius))
    let intersection2 = d.lessThanEqual(0).and(insideDisk).select(t, ConstNode(float: 1e6))
    let projected = intersection.greaterThan(0).select(
        camPos.add(p.mul(intersection.min(intersection2))).div(radius),
        up,
    )
    return projected
}
extension Node {
    /// Returns a function that samples texture-free analytic R2 noise.
    public func bindAnalyticNoise(seed: Int = 0) -> FunctionNode {
        let seedOffset = ConstNode(int: seed)
        let seedFloat = ConstNode(float: Float(seed))
        let fn = FunctionNode(inputs: [("uvCoord", "vec2"), ("sampleIndex", "int")], returnType: "vec4") { inputs, _ in
            let uvCoord = inputs[0]
            let sampleIndex = inputs[1]
            let index = sampleIndex.int().add(seedOffset)
            let tileSize = ConstNode(float: 32)
            let screenPixel = uvCoord.mul(self).floor()
            let offset = index.float().mul(0.7548776662).vec2(index.float().mul(0.5698402910)).fract().mul(tileSize)
                .floor()
            let coords = screenPixel.add(offset).mod(tileSize)
            let P: Float = 1.32471795724474602596
            let t = coords.x.mul(1 / P).add(coords.y.mul(1 / (P * P))).add(seedFloat)
            return t.mul(P).mul(1 / P).fract().vec4(
                t.mul(P * 2).mul(1 / (P * P)).fract(),
                t.mul(P * 3).mul(0.4198754210).fract(),
                t.mul(P * 4).mul(1 / (P * P * P)).fract(),
            )
        }
        return fn
    }
}
