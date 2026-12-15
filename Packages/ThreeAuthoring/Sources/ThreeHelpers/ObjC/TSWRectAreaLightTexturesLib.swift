#if THREE_SWIFT_OBJC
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

    @objc(TSWRectAreaLightTexturesLib)
    public final class TSWRectAreaLightTexturesLib: NSObject {
        let value: RectAreaLightTexturesLib
        private init(value: RectAreaLightTexturesLib) {
            self.value = value
            super.init()
        }
        @objc(create) public static func create() -> TSWRectAreaLightTexturesLib {
            TSWRectAreaLightTexturesLib(value: RectAreaLightTexturesLib.initialize())
        }
        @objc public var ltcHalf1: TSWDataTexture { TSWDataTexture(texture: value.LTC_HALF_1) }
        @objc public var ltcHalf2: TSWDataTexture { TSWDataTexture(texture: value.LTC_HALF_2) }
        @objc public var ltcFloat1: TSWDataTexture { TSWDataTexture(texture: value.LTC_FLOAT_1) }
        @objc public var ltcFloat2: TSWDataTexture { TSWDataTexture(texture: value.LTC_FLOAT_2) }
    }
#endif
