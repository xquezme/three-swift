#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeLoaders
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeCurves
    import ThreeMaterials
    import ThreeTextures
    import ThreeCodecs
    import ThreeCore
    import ThreeMath

    @objc(TSWVOXChunk)
    public final class TSWVOXChunk: NSObject {
        var value: VOXChunk
        public override init() {
            value = VOXChunk()
            super.init()
        }
        @objc public var data: [UInt8] {
            get { value.data }
            set { value.data = newValue }
        }
        @objc public var palette: [UInt32] {
            get { value.palette }
            set { value.palette = newValue }
        }
    }

    @objc(TSWVOXMesh)
    public final class TSWVOXMesh: TSWObject3D {
        public override init() { super.init(object: VOXMesh()) }
        @objc(initWithChunk:) public init(chunk: TSWVOXChunk) {
            super.init(object: VOXMesh(chunk: chunk.value))
        }
    }

    @objc(TSWVOXData3DTexture)
    public final class TSWVOXData3DTexture: NSObject {
        let value: VOXData3DTexture
        public override init() {
            value = VOXData3DTexture()
            super.init()
        }
        @objc(initWithChunk:) public init(chunk: TSWVOXChunk) {
            value = VOXData3DTexture(chunk: chunk.value)
            super.init()
        }
    }

    @objc(TSWSkyMesh)
    public final class TSWSkyMesh: TSWObject3D {
        public override init() { super.init(object: SkyMesh()) }
        private var sky: SkyMesh { object as! SkyMesh }
        @objc public var turbidity: Float {
            get { sky.turbidity }
            set { sky.turbidity = newValue }
        }
        @objc public var rayleigh: Float {
            get { sky.rayleigh }
            set { sky.rayleigh = newValue }
        }
        @objc public var mieCoefficient: Float {
            get { sky.mieCoefficient }
            set { sky.mieCoefficient = newValue }
        }
        @objc public var mieDirectionalG: Float {
            get { sky.mieDirectionalG }
            set { sky.mieDirectionalG = newValue }
        }
        @objc public var cloudCoverage: Float {
            get { sky.cloudCoverage }
            set { sky.cloudCoverage = newValue }
        }
        @objc public var showSunDisc: Float {
            get { sky.showSunDisc }
            set { sky.showSunDisc = newValue }
        }
    }

    @objc(TSWWaterMeshOptions)
    public final class TSWWaterMeshOptions: NSObject {
        @objc public var resolutionScale: Float = 0.5
        @objc public var alpha: Float = 1
        @objc public var size: Float = 1
        @objc public var distortionScale: Float = 20
        public override init() { super.init() }
    }

    @objc(TSWWaterMesh)
    public final class TSWWaterMesh: TSWObject3D {
        public override init() { super.init(object: WaterMesh(geometry: PlaneGeometry(1, 1))) }
        @objc(initWithGeometry:options:) public init(geometry: TSWGeometry, options: TSWWaterMeshOptions) {
            super.init(
                object: WaterMesh(
                    geometry: geometry.geometry,
                    options: .init(
                        resolutionScale: options.resolutionScale,
                        alpha: options.alpha,
                        size: options.size,
                        distortionScale: options.distortionScale,
                    ),
                )
            )
        }
        private var water: WaterMesh { object as! WaterMesh }
        @objc public var alpha: Float {
            get { water.alpha }
            set { water.alpha = newValue }
        }
        @objc public var size: Float {
            get { water.size }
            set { water.size = newValue }
        }
        @objc public var distortionScale: Float {
            get { water.distortionScale }
            set { water.distortionScale = newValue }
        }
    }

    @objc(TSWWater2MeshOptions)
    public final class TSWWater2MeshOptions: NSObject {
        @objc public var flowSpeed: Float = 0.03
        @objc public var reflectivity: Float = 0.02
        @objc public var scale: Float = 1
        public override init() { super.init() }
    }

    @objc(TSWWater2Mesh)
    public final class TSWWater2Mesh: TSWObject3D {
        public override init() { super.init(object: Water2Mesh(geometry: PlaneGeometry(1, 1))) }
        @objc(initWithGeometry:options:) public init(geometry: TSWGeometry, options: TSWWater2MeshOptions) {
            super.init(
                object: Water2Mesh(
                    geometry: geometry.geometry,
                    options: .init(
                        flowSpeed: options.flowSpeed,
                        reflectivity: options.reflectivity,
                        scale: options.scale,
                    ),
                )
            )
        }
        private var water: Water2Mesh { object as! Water2Mesh }
        @objc public var flowSpeed: Float {
            get { water.flowSpeed }
            set { water.flowSpeed = newValue }
        }
        @objc public var reflectivity: Float {
            get { water.reflectivity }
            set { water.reflectivity = newValue }
        }
        @objc public var normalScale: Float {
            get { water.normalScale }
            set { water.normalScale = newValue }
        }
    }
#endif
