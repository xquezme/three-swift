import CoreGraphics
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeHelpers
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath

extension Object3D {
    /// Creates a grid helper with the given size, divisions, and line colors.
    ///
    /// Layer: `ThreeDSL`.
    public static func gridHelper(
        size: Float,
        divisions: Float = 10,
        color1: any MaterialColorConvertible = Color(0x444444),
        color2: any MaterialColorConvertible = Color(0x888888),
    ) -> GridHelper {
        GridHelper(size, divisions, color1, color2)
    }
}
