import ThreeMath

/// Utility functions for 2D shapes and contours.
///
/// ```js
/// const clockwise = THREE.ShapeUtils.isClockWise( contour );
/// const faces = THREE.ShapeUtils.triangulateShape( contour, holes );
/// ```
///
/// ```swift
/// let clockwise = ShapeUtils.isClockWise(contour)
/// let faces = ShapeUtils.triangulateShape(contour, holes)
/// ```
public enum ShapeUtils {
    /// Calculates the signed area of a 2D contour.
    ///
    /// Counter-clockwise contours have a positive area and clockwise contours
    /// have a negative area.
    public static func area(_ contour: [Vector2]) -> Float {
        let n = contour.count
        var a: Float = 0
        var p = n - 1
        for q in 0..<n {
            a += contour[p].x * contour[q].y - contour[q].x * contour[p].y
            p = q
        }
        return a * 0.5
    }

    /// Returns `true` if the contour uses a clockwise winding order.
    public static func isClockWise(_ pts: [Vector2]) -> Bool {
        area(pts) < 0
    }

    /// Removes a trailing point that duplicates the first point of the contour.
    public static func removeDupEndPts(_ points: inout [Vector2]) {
        let l = points.count
        if l > 2, points[l - 1].equals(points[0]) {
            points.removeLast()
        }
    }

    /// Appends the coordinates of a contour to a flat vertex array.
    public static func addContour(_ vertices: inout [Float], _ contour: [Vector2]) {
        vertices.reserveCapacity(vertices.count + contour.count * 2)
        for point in contour {
            vertices.append(point.x)
            vertices.append(point.y)
        }
    }

    /// Triangulates a shape contour with optional holes.
    ///
    /// The coordinates of `contour` and every hole are triangulated with
    /// `Earcut`; the returned faces are arrays of three vertex indices into
    /// the concatenated `[contour, holes...]` vertex order.
    public static func triangulateShape(
        _ contour: [Vector2],
        _ holes: [[Vector2]]
    ) -> [[Int]] {
        var contour = contour
        var holes = holes
        var vertices: [Float] = []
        var holeIndices: [Int] = []
        var faces: [[Int]] = []

        removeDupEndPts(&contour)
        addContour(&vertices, contour)

        var holeIndex = contour.count
        for index in holes.indices {
            removeDupEndPts(&holes[index])
            holeIndices.append(holeIndex)
            holeIndex += holes[index].count
            addContour(&vertices, holes[index])
        }

        let triangles = Earcut.triangulate(vertices, holeIndices)
        var i = 0
        while i < triangles.count {
            faces.append([triangles[i], triangles[i + 1], triangles[i + 2]])
            i += 3
        }
        return faces
    }
}
