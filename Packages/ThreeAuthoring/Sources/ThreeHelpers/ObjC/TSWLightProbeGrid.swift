#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeHelpers
    import ThreeAnimation
    import ThreeAudio
    import ThreeControls
    import ThreeCurves
    import ThreeNodes
    import ThreeRenderMetal
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWLightProbeGrid)
    public final class TSWLightProbeGrid: TSWObject3D {
        private var grid: LightProbeGrid { object as! LightProbeGrid }
        public override init() { super.init(object: LightProbeGrid()) }
        @objc(initWithWidth:height:depth:widthProbes:heightProbes:depthProbes:) public init(
            width: Float,
            height: Float,
            depth: Float,
            widthProbes: Int,
            heightProbes: Int,
            depthProbes: Int,
        ) {
            super.init(
                object: LightProbeGrid(
                    width: width,
                    height: height,
                    depth: depth,
                    widthProbes: widthProbes,
                    heightProbes: heightProbes,
                    depthProbes: depthProbes,
                )
            )
        }
        @objc public var isLightProbeGrid: Bool { grid.isLightProbeGrid }
        @objc public var width: Float { grid.width }
        @objc public var height: Float { grid.height }
        @objc public var depth: Float { grid.depth }
        @objc public var priority: Int {
            get { grid.priority }
            set { grid.priority = newValue }
        }
        @objc public var resolutionX: Float { grid.resolution.x }
        @objc public var resolutionY: Float { grid.resolution.y }
        @objc public var resolutionZ: Float { grid.resolution.z }
        @objc(getProbePositionWithIx:iy:iz:) public func getProbePosition(
            _ ix: Int,
            _ iy: Int,
            _ iz: Int,
        ) -> TSWVector3 {
            TSWVector3(value: grid.getProbePosition(ix, iy, iz))
        }
        @objc public func updateBoundingBox() { grid.updateBoundingBox() }
        @objc public func dispose() { grid.dispose() }
    }

    @objc(TSWLightProbeGridHelper)
    public final class TSWLightProbeGridHelper: TSWObject3D {
        private var helper: LightProbeGridHelper { object as! LightProbeGridHelper }
        public override init() { super.init(object: LightProbeGridHelper()) }
        @objc(initWithProbes:sphereSize:) public init(probes: TSWLightProbeGrid, sphereSize: Float) {
            super.init(object: LightProbeGridHelper(probes: probes.object as! LightProbeGrid, sphereSize: sphereSize))
        }
        @objc public var probeCount: Int { Int(helper.probes?.resolution.x ?? 0) }
        @objc public func update() { helper.update() }
        @objc public func dispose() { helper.dispose() }
    }
#endif
