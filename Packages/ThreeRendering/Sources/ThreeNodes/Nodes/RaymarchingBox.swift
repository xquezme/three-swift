import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMacros
@_spi(ThreeSwiftInternal) import ThreeMath

@ThreeMemberwiseInit

/// Step data passed to a ``RaymarchingBox(steps:_:)`` callback.
///
/// ```js
/// RaymarchingBox( 32, ( { positionRay, stepSize } ) => { } );
/// ```
///
/// ```swift
/// let box = RaymarchingBoxNode(steps: 32) { sample, builder in
///     _ = builder.build(sample.positionRay.length(), "float")
/// }
/// ```
public struct RaymarchingBoxSample {
    /// The current ray position in local box space.
    public let positionRay: Node

    /// The step length along the ray.
    public let stepSize: Node
}

/// Converts a world camera position into local box space.
nonisolated(unsafe) private let raymarchBoxLocalOrigin: FunctionNode = FunctionNode.native(
    "raymarchBoxLocalOrigin",
    inputs: [("modelMatrix", "mat4"), ("cameraPosition", "vec3")],
    returnType: "vec3",
    code: """
        float3 raymarch_box_local_origin_(float4x4 m, float3 p) {
            float3x3 r = float3x3(m[0].xyz, m[1].xyz, m[2].xyz);
            float3 a = r[0];
            float3 b = r[1];
            float3 c = r[2];
            float3 c0 = cross(b, c);
            float3 c1 = cross(c, a);
            float3 c2 = cross(a, b);
            float det = dot(a, c0);
            float3 q = p - m[3].xyz;
            return float3(dot(c0, q), dot(c1, q), dot(c2, q)) / det;
        }
        float3 {name}(float4x4 m, float3 p) {
            return raymarch_box_local_origin_(m, p);
        }
        """,
)

/// Intersects a ray with the box from `-0.5` to `0.5` on each axis.
nonisolated(unsafe) private let raymarchBoxHit: FunctionNode = FunctionNode.native(
    "raymarchBoxHit",
    inputs: [("orig", "vec3"), ("dir", "vec3")],
    returnType: "vec2",
    code: """
        float2 {name}(float3 orig, float3 dir) {
            float3 invDir = float3(1.0) / dir;
            float3 tminTmp = (float3(-0.5) - orig) * invDir;
            float3 tmaxTmp = (float3(0.5) - orig) * invDir;
            float3 tmin = min(tminTmp, tmaxTmp);
            float3 tmax = max(tminTmp, tmaxTmp);
            float t0 = max(tmin.x, max(tmin.y, tmin.z));
            float t1 = min(tmax.x, min(tmax.y, tmax.z));
            return float2(t0, t1);
        }
        """,
)

/// A node graph that raymarches a unit box volume.
///
/// ```js
/// RaymarchingBox( steps, ( { positionRay, stepSize } ) => {
///     const density = positionRay.length();
/// } );
/// ```
///
/// ```swift
/// let box = RaymarchingBoxNode(steps: 32) { sample, builder in
///     let density = sample.positionRay.length()
///     _ = builder.build(density.mul(sample.stepSize), "float")
/// }
/// ```
public final class RaymarchingBoxNode: Node {
    /// The step count node.
    public let steps: Node

    private let originVarying: VaryingNode
    private let directionVarying: VaryingNode
    private let callback: (RaymarchingBoxSample, NodeBuilder) -> Void

    /// Creates a raymarching box node.
    public init(
        steps: Node,
        callback: @escaping (RaymarchingBoxSample, NodeBuilder) -> Void,
    ) {
        self.steps = steps
        self.callback = callback
        let localOrigin = raymarchBoxLocalOrigin.call([ModelNode(.worldMatrix), CameraNode(.position)]).vec3()
        let originVaryingNode = localOrigin.varying("raymarchBoxOrigin")
        originVarying = originVaryingNode
        let localDirection = PositionNode(.geometry).sub(originVaryingNode)
        directionVarying = localDirection.varying("raymarchBoxDirection")
        super.init("void")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] {
        [steps, originVarying, directionVarying]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "void" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        guard builder.shaderStage == .fragment else {
            builder.recordError("RaymarchingBox runs in the fragment stage only.")
            return ""
        }
        let origin = originVarying
        let direction = directionVarying
        let rayDir = direction.normalize().toVar("raymarchBoxRayDir")
        _ = builder.build(rayDir, "vec3")

        let bounds = raymarchBoxHit.call([origin.vec3(), rayDir]).toVar("raymarchBoxBounds")
        _ = builder.build(bounds, "vec2")

        let outside = IfNode(bounds.x.greaterThan(bounds.y)) { bodyBuilder in
            bodyBuilder.addLine("discard_fragment();")
        }
        _ = builder.build(outside, "void")

        let clampedBounds = bounds.x.max(ConstNode(float: 0)).vec2(bounds.y)
        _ = builder.build(bounds.assign(clampedBounds), "void")

        let incrementVector = rayDir.abs().reciprocal().vec3()
        let inc = incrementVector.toVar("raymarchBoxInc")
        _ = builder.build(inc, "vec3")
        let minimumIncrement = inc.x.min(inc.y.min(inc.z))
        let stepSize = minimumIncrement.float().toVar("raymarchBoxStepSize")
        _ = builder.build(stepSize, "float")
        _ = builder.build(stepSize.assign(stepSize.div(steps.float())), "void")

        let entryPosition = origin.add(bounds.x.mul(rayDir)).vec3()
        let positionRay = entryPosition.toVar("raymarchBoxPosition")
        _ = builder.build(positionRay, "vec3")

        let startSnippet = builder.build(bounds.x, "float")
        let endSnippet = builder.build(bounds.y, "float")
        let stepSnippet = builder.build(stepSize, "float")
        builder.addLine(
            "for (float raymarchBoxT = \(startSnippet); raymarchBoxT < \(endSnippet); raymarchBoxT += \(stepSnippet)) {"
        )
        let sample = RaymarchingBoxSample(positionRay: positionRay, stepSize: stepSize)
        callback(sample, builder)
        let advance = positionRay.assign(positionRay.add(rayDir.mul(stepSize)))
        _ = builder.build(advance, "void")
        builder.addLine("}")
        return ""
    }
}
extension Node {
    /// Performs raymarching in a unit box with a per-step callback.
    ///
    /// ```js
    /// RaymarchingBox( count, ( { positionRay } ) => {
    ///     // sample density at positionRay
    /// } );
    /// ```
    ///
    /// ```swift
    /// let finalColor = vec4(0).toVar()
    /// let box = RaymarchingBoxNode(steps: 32) { sample, builder in
    ///     let density = sample.positionRay.length()
    ///     _ = builder.build(finalColor.assign(vec4(density)), "void")
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - steps: The number of marching steps.
    ///   - callback: The closure that runs at each step.
    /// - Returns: A node that emits the raymarch loop.
    public func RaymarchingBox(
        _ callback: @escaping (RaymarchingBoxSample, NodeBuilder) -> Void
    ) -> RaymarchingBoxNode {
        RaymarchingBoxNode(steps: self, callback: callback)
    }
}

/// Performs raymarching in a unit box with a fixed step count.
///
/// ```js
/// RaymarchingBox( 32, ( { positionRay, stepSize } ) => {
///     // sample density at positionRay
/// } );
/// ```
///
/// ```swift
/// let box = RaymarchingBoxNode(steps: 32) { sample, builder in
///     let density = sample.positionRay.length()
///     _ = builder.build(density.mul(sample.stepSize), "float")
/// }
/// ```
///
/// - Parameters:
///   - steps: The number of marching steps.
///   - callback: The closure that runs at each step.
/// - Returns: A node that emits the raymarch loop.
extension RaymarchingBoxNode {
    /// Performs raymarching in a unit box with a fixed integer step count.
    public convenience init(
        steps: Int,
        callback: @escaping (RaymarchingBoxSample, NodeBuilder) -> Void,
    ) {
        self.init(steps: ConstNode(float: Float(Swift.max(1, steps))), callback: callback)
    }
}
