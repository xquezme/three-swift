#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeGeometries
    import ThreeCurves
    import ThreeCore
    import ThreeMath

    @objc(TSWGeometryUtils)
    public final class TSWGeometryUtils: NSObject {
        @objc(hilbert2DWithCenter:size:iterations:) public static func hilbert2D(
            center: TSWVector3,
            size: Float,
            iterations: Int,
        ) -> [TSWVector3] {
            GeometryUtils.hilbert2D(center: center.value, size: size, iterations: iterations).map {
                TSWVector3(value: $0)
            }
        }
        @objc(hilbert3DWithCenter:size:iterations:) public static func hilbert3D(
            center: TSWVector3,
            size: Float,
            iterations: Int,
        ) -> [TSWVector3] {
            GeometryUtils.hilbert3D(center: center.value, size: size, iterations: iterations).map {
                TSWVector3(value: $0)
            }
        }
        @objc(gosperSize:) public static func gosper(size: Float) -> [Float] { GeometryUtils.gosper(size: size) }
    }
#endif
