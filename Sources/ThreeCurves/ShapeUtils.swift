import ThreeMath

enum ShapeUtils {
    static func area(_ contour: [Vector2]) -> Float {
        let n = contour.count
        var a: Float = 0
        var p = n - 1
        for q in 0..<n {
            a += contour[p].x * contour[q].y - contour[q].x * contour[p].y
            p = q
        }
        return a * 0.5
    }

    static func isClockWise(_ pts: [Vector2]) -> Bool {
        area(pts) < 0
    }
}
