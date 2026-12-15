/// Options for baking a `LightProbeGridWebGL` probe atlas.
public struct LightProbeGridWebGLBakeOptions: Sendable, Equatable {
    /// The cubemap face size in pixels.
    public var cubemapSize: Int
    /// The near plane distance for cubemap renders.
    public var near: Float
    /// The far plane distance for cubemap renders.
    public var far: Float
    /// The number of indirect bounce passes.
    public var bounces: Int
    /// The first probe index to bake.
    public var start: Int
    /// The number of probes to bake. `nil` bakes the remaining probes.
    public var count: Int?
    /// The indirect pass index.
    public var pass: Int

    /// Creates bake options with the default values.
    public init(
        cubemapSize: Int = 8,
        near: Float = 0.1,
        far: Float = 100,
        bounces: Int = 0,
        start: Int = 0,
        count: Int? = nil,
        pass: Int = 0,
    ) {
        self.cubemapSize = cubemapSize
        self.near = near
        self.far = far
        self.bounces = bounces
        self.start = start
        self.count = count
        self.pass = pass
    }
}
