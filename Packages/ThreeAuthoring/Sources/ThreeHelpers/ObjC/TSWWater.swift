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

    @objc(TSWWaterOptions)
    public final class TSWWaterOptions: NSObject {
        @objc public var textureWidth: Int = 512
        @objc public var textureHeight: Int = 512
        @objc public var clipBias: Float = 0
        @objc public var alpha: Float = 1
        @objc public var time: Float = 0
        @objc public var sunDirection: TSWVector3 = TSWVector3(x: 0.70707, y: 0.70707, z: 0)
        @objc public var sunColor: TSWColor = TSWColor(hex: 0xffffff)
        @objc public var waterColor: TSWColor = TSWColor(hex: 0x7F7F7F)
        @objc public var distortionScale: Float = 20

        public override init() { super.init() }
    }

    @objc(TSWWater)
    public final class TSWWater: TSWObject3D {
        private var water: Water { object as! Water }

        public override init() {
            super.init(object: Water(geometry: PlaneGeometry(1, 1)))
        }

        @objc(initWithGeometry:options:)
        public init(geometry: TSWGeometry, options: TSWWaterOptions) {
            super.init(
                object: Water(
                    geometry: geometry.geometry,
                    options: .init(
                        textureWidth: options.textureWidth,
                        textureHeight: options.textureHeight,
                        clipBias: options.clipBias,
                        alpha: options.alpha,
                        time: options.time,
                        sunDirection: options.sunDirection.value,
                        sunColor: options.sunColor.value,
                        waterColor: options.waterColor.value,
                        distortionScale: options.distortionScale,
                    ),
                )
            )
        }

        @objc(setTime:)
        public func setTime(_ time: Float) {
            water.setTime(time)
        }

        @objc public func dispose() {
            water.dispose()
        }
    }
#endif
