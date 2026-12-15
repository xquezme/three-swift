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

    @objc(TSWReflectorOptions)
    public final class TSWReflectorOptions: NSObject {
        @objc public var color: TSWColor = TSWColor(hex: 0x7F7F7F)
        @objc public var textureWidth: Int = 512
        @objc public var textureHeight: Int = 512
        @objc public var clipBias: Float = 0

        public override init() {
            super.init()
        }
    }

    @objc(TSWReflector)
    public final class TSWReflector: TSWObject3D {
        private var reflector: Reflector { object as! Reflector }

        public override init() {
            super.init(object: Reflector(geometry: PlaneGeometry(1, 1)))
        }

        @objc(initWithGeometry:options:)
        public init(geometry: TSWGeometry, options: TSWReflectorOptions) {
            super.init(
                object: Reflector(
                    geometry: geometry.geometry,
                    options: .init(
                        color: options.color.value,
                        textureWidth: options.textureWidth,
                        textureHeight: options.textureHeight,
                        clipBias: options.clipBias,
                    ),
                )
            )
        }

        @objc public var forceUpdate: Bool {
            get { reflector.forceUpdate }
            set { reflector.forceUpdate = newValue }
        }

        @objc public func dispose() {
            reflector.dispose()
        }
    }
#endif
