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

    @objc(TSWLightProbeGridWebGLBakeOptions)
    public final class TSWLightProbeGridWebGLBakeOptions: NSObject {
        @objc public var cubemapSize: Int
        @objc public var near: Float
        @objc public var far: Float
        @objc public var bounces: Int
        @objc public var start: Int
        @objc public var count: NSNumber?
        @objc public var pass: Int

        public override init() {
            let defaults = LightProbeGridWebGLBakeOptions()
            cubemapSize = defaults.cubemapSize
            near = defaults.near
            far = defaults.far
            bounces = defaults.bounces
            start = defaults.start
            count = nil
            pass = defaults.pass
            super.init()
        }

        var options: LightProbeGridWebGLBakeOptions {
            LightProbeGridWebGLBakeOptions(
                cubemapSize: cubemapSize,
                near: near,
                far: far,
                bounces: bounces,
                start: start,
                count: count?.intValue,
                pass: pass,
            )
        }
    }

    @objc(TSWLightProbeGridWebGL)
    public final class TSWLightProbeGridWebGL: TSWObject3D {
        private var grid: LightProbeGridWebGL { object as! LightProbeGridWebGL }
        public override init() { super.init(object: LightProbeGridWebGL()) }
        @objc(initWithWidth:height:depth:widthProbes:heightProbes:depthProbes:)
        public init(width: Float, height: Float, depth: Float, widthProbes: Int, heightProbes: Int, depthProbes: Int) {
            super.init(
                object: LightProbeGridWebGL(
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
        @objc public func bake(renderer: TSWRenderer, scene: TSWScene) throws {
            try grid.bake(renderer: renderer.renderer, scene: scene.scene)
        }
        @objc public func bake(
            renderer: TSWRenderer,
            scene: TSWScene,
            options: TSWLightProbeGridWebGLBakeOptions,
        ) throws {
            try grid.bake(renderer: renderer.renderer, scene: scene.scene, options: options.options)
        }
        @objc public func dispose() { grid.dispose() }
    }
#endif
