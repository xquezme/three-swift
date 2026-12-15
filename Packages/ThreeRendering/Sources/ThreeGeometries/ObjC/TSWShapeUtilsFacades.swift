#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeGeometries
    import ThreeCurves
    import ThreeCore
    import ThreeMath

    @objc(TSWShapeUtils)
    public final class TSWShapeUtils: NSObject {
        @objc(area:) public static func area(_ contour: [TSWVector2]) -> Float { ShapeUtils.area(contour.map(\.value)) }
        @objc(isClockWise:) public static func isClockWise(_ pts: [TSWVector2]) -> Bool {
            ShapeUtils.isClockWise(pts.map(\.value))
        }
        @objc(triangulateShape:holes:) public static func triangulateShape(
            _ contour: [TSWVector2],
            holes: [[TSWVector2]],
        ) -> [NSNumber] {
            ShapeUtils.triangulateShape(contour.map(\.value), holes.map { $0.map(\.value) }).flatMap { $0 }.map {
                NSNumber(value: $0)
            }
        }
    }

    @objc(TSWEarcut)
    public final class TSWEarcut: NSObject {
        @objc(triangulate:holeIndices:dim:) public static func triangulate(
            _ data: [Float],
            holeIndices: [Int],
            dim: Int,
        ) -> [NSNumber] {
            Earcut.triangulate(data, holeIndices, dim).map { NSNumber(value: $0) }
        }
    }
#endif
