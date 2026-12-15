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

    @objc(TSWRefractorOptions)
    public final class TSWRefractorOptions: NSObject {
        @objc public var color: TSWColor = TSWColor(hex: 0x7F7F7F)
        @objc public var textureWidth: Int = 512
        @objc public var textureHeight: Int = 512
        @objc public var clipBias: Float = 0

        public override init() {
            super.init()
        }
    }

    @objc(TSWRefractor)
    public final class TSWRefractor: TSWObject3D {
        private var refractor: Refractor { object as! Refractor }

        public override init() {
            super.init(object: Refractor(geometry: PlaneGeometry(1, 1)))
        }

        @objc(initWithGeometry:options:)
        public init(geometry: TSWGeometry, options: TSWRefractorOptions) {
            super.init(
                object: Refractor(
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

        @objc public func dispose() {
            refractor.dispose()
        }
    }
#endif
