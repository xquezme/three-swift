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

    @objc(TSWLensflareElement)
    public final class TSWLensflareElement: NSObject {
        let value: LensflareElement

        @objc(initWithTexture:size:distance:)
        public init(texture: TSWTexture, size: Float, distance: Float) {
            value = LensflareElement(texture: texture.texture, size: size, distance: distance)
            super.init()
        }

        @objc public var size: Float {
            get { value.size }
            set { value.size = newValue }
        }

        @objc public var distance: Float {
            get { value.distance }
            set { value.distance = newValue }
        }

        @objc public var color: TSWColor {
            get { TSWColor(value: value.color) }
            set { value.color = newValue.value }
        }
    }
#endif
