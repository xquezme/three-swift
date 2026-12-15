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

    @objc(TSWCSMMode)
    public final class TSWCSMMode: NSObject {
        let value: CSMMode
        let valid: Bool

        @objc(initWithRawValue:)
        public init(rawValue: String) {
            if let resolved = CSMMode(rawValue: rawValue) {
                value = resolved
                valid = true
            } else {
                value = .practical
                valid = false
            }
            super.init()
        }

        init(value: CSMMode) {
            self.value = value
            valid = true
            super.init()
        }

        @objc public var rawValue: String { value.rawValue }
        @objc public var isValid: Bool { valid }

        @objc(equals:)
        public func equals(_ other: TSWCSMMode) -> Bool {
            value == other.value
        }

        @objc public static var practical: TSWCSMMode { TSWCSMMode(value: .practical) }
        @objc public static var uniform: TSWCSMMode { TSWCSMMode(value: .uniform) }
        @objc public static var optimized: TSWCSMMode { TSWCSMMode(value: .optimized) }
    }

    @objc(TSWCSMOptions)
    public final class TSWCSMOptions: NSObject {
        var camera: TSWPerspectiveCamera?
        var parent: TSWObject3D?
        @objc public var cascades: Int = 3
        @objc public var maxFar: Float = 100000
        @objc public var mode: TSWCSMMode = TSWCSMMode(value: .practical)
        @objc public var shadowMapSize: Int = 2048
        @objc public var shadowBias: Float = 0.000001
        @objc public var lightDirection = TSWVector3()
        @objc public var lightIntensity: Float = 3
        @objc public var lightNear: Float = 1
        @objc public var lightFar: Float = 2000
        @objc public var lightMargin: Float = 200
        @objc public override init() { super.init() }
        @objc(initWithCamera:parent:) public init(camera: TSWPerspectiveCamera, parent: TSWObject3D) {
            self.camera = camera
            self.parent = parent
            super.init()
        }
    }

    @objc(TSWCSM)
    public final class TSWCSM: NSObject {
        let csm: CSM
        @objc(initWithOptions:) public init(options: TSWCSMOptions) {
            var value = CSM.Options(
                camera: options.camera?.camera ?? PerspectiveCamera(),
                parent: options.parent?.object ?? Object3D(),
            )
            value.cascades = options.cascades
            value.maxFar = options.maxFar
            value.mode = options.mode.value
            value.shadowMapSize = options.shadowMapSize
            value.shadowBias = options.shadowBias
            value.lightDirection = options.lightDirection.value
            value.lightIntensity = options.lightIntensity
            value.lightNear = options.lightNear
            value.lightFar = options.lightFar
            value.lightMargin = options.lightMargin
            csm = CSM(parameters: value)
            super.init()
        }
        @objc public var cascades: Int { csm.cascades }
        @objc public var breaks: [Float] { csm.breaks }
        @objc public var lightCount: Int { csm.lights.count }
        @objc public var fade: Bool {
            get { csm.fade }
            set { csm.fade = newValue }
        }
        @objc public func update() { csm.update() }
        @objc(setupMaterial:) public func setupMaterial(_ material: TSWMaterial) {
            csm.setupMaterial(material.material)
        }
        @objc public func remove() { csm.remove() }
        @objc public func dispose() { csm.dispose() }
    }
#endif
