import ThreeMath

/// The Frenet frames computed for a 3D curve.
///
/// ```js
/// const frames = curve.computeFrenetFrames( 8, false );
/// const tangent = frames.tangents[ 0 ];
/// ```
///
/// ```swift
/// let frames = curve.computeFrenetFrames(8, false)
/// let tangent = frames.tangents[0]
/// ```
public struct FrenetFrames: Sendable, Equatable {
    /// The tangent vectors at each sampled position.
    public var tangents: [Vector3]

    /// The normal vectors at each sampled position.
    public var normals: [Vector3]

    /// The binormal vectors at each sampled position.
    public var binormals: [Vector3]

    public init(
        tangents: [Vector3] = [],
        normals: [Vector3] = [],
        binormals: [Vector3] = []
    ) {
        self.tangents = tangents
        self.normals = normals
        self.binormals = binormals
    }
}
