#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeCore
    import ThreeMath

    @objc(TSWColorUtils)
    public final class TSWColorUtils: NSObject {
        @objc(setKelvin:kelvin:)
        public static func setKelvin(_ color: TSWColor, kelvin: Float) -> TSWColor {
            ColorUtils.setKelvin(&color.value, kelvin)
            return color
        }
    }
#endif
