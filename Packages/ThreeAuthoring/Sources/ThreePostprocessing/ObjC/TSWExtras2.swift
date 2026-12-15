#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWClock)
    public final class TSWClock: NSObject {
        private let clock = Clock()
        @objc public override init() { super.init() }
        @objc public func start() { clock.start() }
        @objc public func stop() { clock.stop() }
        @objc public func getElapsedTime() -> Float { clock.getElapsedTime() }
        @objc public func getDelta() -> Float { clock.getDelta() }
        @objc public var autoStart: Bool {
            get { clock.autoStart }
            set { clock.autoStart = newValue }
        }
    }

    @objc(TSWBufferAttribute)
    public class TSWBufferAttribute: NSObject {
        let attribute: BufferAttribute
        init(attribute: BufferAttribute) {
            self.attribute = attribute
            super.init()
        }
        @objc(initWithFloatValues:itemSize:normalized:)
        public init(values: [Float], itemSize: Int, normalized: Bool) {
            attribute = BufferAttribute(TypedArray(values, kind: .float32), itemSize, normalized)
            super.init()
        }
        @objc public var name: String {
            get { attribute.name }
            set { attribute.name = newValue }
        }
        @objc public var count: Int { attribute.count }
        @objc public var itemSize: Int {
            get { attribute.itemSize }
            set { attribute.itemSize = newValue }
        }
        @objc public var normalized: Bool {
            get { attribute.normalized }
            set { attribute.normalized = newValue }
        }
        @objc public var isPacked: Bool {
            get { attribute.isPacked }
            set { attribute.isPacked = newValue }
        }
        @objc public var packingMethod: TSWAttributePackingMethod? {
            get { attribute.packingMethod.map { TSWAttributePackingMethod(value: $0) } }
            set { attribute.packingMethod = newValue?.value }
        }
        @objc public var bytes: Int {
            get { attribute.bytes ?? 0 }
            set { attribute.bytes = newValue }
        }
        @objc(getX:) public func getX(_ index: Int) -> Float { attribute.getX(index) }
        @objc(getY:) public func getY(_ index: Int) -> Float { attribute.getY(index) }
        @objc(getZ:) public func getZ(_ index: Int) -> Float { attribute.getZ(index) }
        @objc(setX:atIndex:) public func setX(_ value: Float, at index: Int) { attribute.setX(index, value) }
        @objc(setY:atIndex:) public func setY(_ value: Float, at index: Int) { attribute.setY(index, value) }
        @objc(setZ:atIndex:) public func setZ(_ value: Float, at index: Int) { attribute.setZ(index, value) }
    }

    @objc(TSWFloat32BufferAttribute)
    public final class TSWFloat32BufferAttribute: TSWBufferAttribute {
        @objc(initWithValues:itemSize:normalized:)
        public init(floatValues values: [Float], itemSize: Int, normalized: Bool) {
            super.init(attribute: Float32BufferAttribute(values, itemSize, normalized))
        }
    }

    @objc(TSWFog)
    public final class TSWFog: NSObject {
        let fog: Fog
        @objc(initWithColorHex:near:far:)
        public init(colorHex: UInt32, near: Float, far: Float) {
            fog = Fog(Color(Int(colorHex)), near, far)
            super.init()
        }
        @objc public var colorHex: UInt32 {
            get { UInt32(fog.color.getHex()) }
            set { fog.color.setHex(Int(newValue)) }
        }
        @objc public var near: Float {
            get { fog.near }
            set { fog.near = newValue }
        }
        @objc public var far: Float {
            get { fog.far }
            set { fog.far = newValue }
        }
    }

    @objc(TSWFogExp2)
    public final class TSWFogExp2: NSObject {
        let fog: FogExp2
        @objc(initWithColorHex:density:)
        public init(colorHex: UInt32, density: Float) {
            fog = FogExp2(Color(Int(colorHex)), density)
            super.init()
        }
        @objc public var colorHex: UInt32 {
            get { UInt32(fog.color.getHex()) }
            set { fog.color.setHex(Int(newValue)) }
        }
        @objc public var density: Float {
            get { fog.density }
            set { fog.density = newValue }
        }
    }

    extension TSWScene {
        @objc(setFog:) public func setFog(_ fog: TSWFog?) {
            scene.fog = fog?.fog
        }
        @objc(setFogExp2:) public func setFogExp2(_ fog: TSWFogExp2?) {
            scene.fog = fog?.fog
        }
        @objc public func clearFog() { scene.fog = nil }
    }

    @objc(TSWColorCorrectionPass)
    public final class TSWColorCorrectionPass: TSWPass {
        @objc public init() { super.init(pass: ColorCorrectionPass()) }
        @objc public var powRGB: TSWVector3 {
            get { TSWVector3(value: (pass as! ColorCorrectionPass).powRGB) }
            set { (pass as! ColorCorrectionPass).powRGB = newValue.value }
        }
        @objc public var mulRGB: TSWVector3 {
            get { TSWVector3(value: (pass as! ColorCorrectionPass).mulRGB) }
            set { (pass as! ColorCorrectionPass).mulRGB = newValue.value }
        }
        @objc public var addRGB: TSWVector3 {
            get { TSWVector3(value: (pass as! ColorCorrectionPass).addRGB) }
            set { (pass as! ColorCorrectionPass).addRGB = newValue.value }
        }
    }

    @objc(TSWDotScreenPass)
    public final class TSWDotScreenPass: TSWPass {
        @objc public init() { super.init(pass: DotScreenPass()) }
    }

    @objc(TSWFXAAPass)
    public final class TSWFXAAPass: TSWPass {
        @objc public init() { super.init(pass: FXAAPass()) }
    }

    @objc(TSWFilmPass)
    public final class TSWFilmPass: TSWPass {
        @objc(initWithIntensity:grayscale:)
        public init(intensity: Float, grayscale: Bool) {
            super.init(pass: FilmPass(intensity: intensity, grayscale: grayscale))
        }
    }

    @objc(TSWGammaCorrectionPass)
    public final class TSWGammaCorrectionPass: TSWPass {
        @objc public init() { super.init(pass: GammaCorrectionPass()) }
    }

    @objc(TSWHalftonePass)
    public final class TSWHalftonePass: TSWPass {
        @objc public init() { super.init(pass: HalftonePass()) }
    }

    @objc(TSWPixelationPass)
    public final class TSWPixelationPass: TSWPass {
        @objc(initWithPixelSize:)
        public init(pixelSize: Float) {
            super.init(pass: PixelationPass(pixelSize: pixelSize))
        }
    }

    @objc(TSWRGBShiftPass)
    public final class TSWRGBShiftPass: TSWPass {
        @objc public init() { super.init(pass: RGBShiftPass()) }
    }

    @objc(TSWSobelPass)
    public final class TSWSobelPass: TSWPass {
        @objc public init() { super.init(pass: SobelPass()) }
    }

    @objc(TSWTechnicolorPass)
    public final class TSWTechnicolorPass: TSWPass {
        @objc public init() { super.init(pass: TechnicolorPass()) }
    }

    @objc(TSWTiltShiftPass)
    public final class TSWTiltShiftPass: TSWPass {
        @objc(initWithFocus:)
        public init(focus: Float) {
            super.init(pass: TiltShiftPass(focus: focus))
        }
    }

    @objc(TSWVignettePass)
    public final class TSWVignettePass: TSWPass {
        @objc public init() { super.init(pass: VignettePass()) }
        @objc public var offset: Float {
            get { (pass as! VignettePass).offset }
            set { (pass as! VignettePass).offset = newValue }
        }
        @objc public var darkness: Float {
            get { (pass as! VignettePass).darkness }
            set { (pass as! VignettePass).darkness = newValue }
        }
    }

    @objc(TSWBokehPass)
    public final class TSWBokehPass: TSWPass {
        @objc(initWithScene:camera:focus:aperture:maxblur:)
        public init(scene: TSWScene, camera: TSWObject3D, focus: Float, aperture: Float, maxblur: Float) {
            let cameraObject = (camera.object as? Camera) ?? PerspectiveCamera()
            super.init(
                pass: BokehPass(
                    scene: scene.scene,
                    camera: cameraObject,
                    focus: focus,
                    aperture: aperture,
                    maxblur: maxblur,
                )
            )
        }
    }
#endif
