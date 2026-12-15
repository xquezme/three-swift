import CoreGraphics
import Foundation

/// Shared polygon helpers for curves and geometry builders.
@_spi(ThreeSwiftInternal) public enum PolygonUtils: Sendable {
    /// Returns the signed area of a 2D contour.
    @_spi(ThreeSwiftInternal) public static func area(_ contour: [Vector2]) -> Float {
        let n = contour.count
        var a: Float = 0
        var p = n - 1
        for q in 0..<n {
            a += contour[p].x * contour[q].y - contour[q].x * contour[p].y
            p = q
        }
        return a * 0.5
    }

    /// Returns `true` if the contour uses clockwise winding.
    @_spi(ThreeSwiftInternal) public static func isClockWise(_ points: [Vector2]) -> Bool {
        area(points) < 0
    }

    /// Removes a trailing point that duplicates the first contour point.
    @_spi(ThreeSwiftInternal) public static func removeDuplicateEndPoint(_ points: inout [Vector2]) {
        let count = points.count
        if count > 2, points[count - 1].equals(points[0]) {
            points.removeLast()
        }
    }

    /// Appends contour coordinates to a flat vertex array.
    @_spi(ThreeSwiftInternal) public static func addContour(_ vertices: inout [Float], _ contour: [Vector2]) {
        vertices.reserveCapacity(vertices.count + contour.count * 2)
        for point in contour {
            vertices.append(point.x)
            vertices.append(point.y)
        }
    }
}
