import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("Path")
struct PathTests {
    @Test("Extending")
    func extending() {
        let object = Path()
        #expect(object is CurvePath<Vector2>)
    }

    @Test("Instancing")
    func instancing() {
        let object = Path()
        #expect(object.type == "Path")
        #expect(object.curves.isEmpty)
        #expect(object.currentPoint.equals(Vector2(0, 0)))
    }

    @Test("type")
    func type() {
        let object = Path()
        #expect(object.type == "Path")
    }

    @Test("setFromPoints")
    func setFromPoints() {
        let path = Path()
        path.setFromPoints([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1)])
        #expect(path.curves.count == 2)
        #expect(path.curves[0] is LineCurve)
        TestSupportSupport.expectClose(path.currentPoint, Vector2(1, 1))
        TestSupportSupport.expectClose(path.getLength(), 2)

        let initialized = Path([Vector2(0, 0), Vector2(3, 4)])
        #expect(initialized.curves.count == 1)
        TestSupportSupport.expectClose(initialized.currentPoint, Vector2(3, 4))
    }

    @Test("moveTo and lineTo")
    func moveToAndLineTo() {
        let path = Path()
        path.moveTo(1, 2)
        TestSupportSupport.expectClose(path.currentPoint, Vector2(1, 2))
        path.lineTo(4, 6)
        #expect(path.curves.count == 1)
        let line = path.curves[0] as! LineCurve
        TestSupportSupport.expectClose(line.v1, Vector2(1, 2))
        TestSupportSupport.expectClose(line.v2, Vector2(4, 6))
        TestSupportSupport.expectClose(path.currentPoint, Vector2(4, 6))
    }

    @Test("quadraticCurveTo and bezierCurveTo")
    func curveTo() {
        let path = Path()
        path.moveTo(0, 0)
        path.quadraticCurveTo(5, 10, 10, 0)
        #expect(path.curves.count == 1)
        #expect(path.curves[0] is QuadraticBezierCurve)
        TestSupportSupport.expectClose(path.currentPoint, Vector2(10, 0))

        path.bezierCurveTo(12, 2, 14, 2, 16, 0)
        #expect(path.curves.count == 2)
        #expect(path.curves[1] is CubicBezierCurve)
        TestSupportSupport.expectClose(path.currentPoint, Vector2(16, 0))
        let bezier = path.curves[1] as! CubicBezierCurve
        TestSupportSupport.expectClose(bezier.v0, Vector2(10, 0))
        TestSupportSupport.expectClose(bezier.v3, Vector2(16, 0))
    }

    @Test("splineThru")
    func splineThru() {
        let path = Path()
        path.moveTo(0, 0)
        path.splineThru([Vector2(1, 1), Vector2(2, 0)])
        #expect(path.curves.count == 1)
        let spline = path.curves[0] as! SplineCurve
        #expect(spline.points.count == 3)
        TestSupportSupport.expectClose(spline.points[0], Vector2(0, 0))
        TestSupportSupport.expectClose(path.currentPoint, Vector2(2, 0))
    }

    @Test("arc and absarc")
    func arcAndAbsarc() {
        let relative = Path()
        relative.moveTo(5, 5)
        relative.arc(0, 0, 2, 0, .pi, false)
        #expect(relative.curves.count == 1)
        let arc = relative.curves[0] as! EllipseCurve
        #expect(arc.aX == 5)
        #expect(arc.aY == 5)
        #expect(arc.xRadius == 2)
        TestSupportSupport.expectClose(relative.currentPoint, Vector2(3, 5))

        let joined = Path()
        joined.moveTo(0, 0)
        joined.absarc(0, 0, 1, 0, .pi, false)
        #expect(joined.curves.count == 1)
        joined.absarc(5, 0, 1, 0, .pi, false)
        #expect(joined.curves.count == 3)
        #expect(joined.curves[1] is LineCurve)
        #expect(joined.curves[2] is EllipseCurve)
        let connector = joined.curves[1] as! LineCurve
        TestSupportSupport.expectClose(connector.v1, Vector2(-1, 0), tolerance: 1e-4)
        TestSupportSupport.expectClose(connector.v2, Vector2(6, 0))

        let absolute = Path()
        absolute.moveTo(0, 0)
        absolute.absarc(5, 0, 1, 0, 2 * .pi, false)
        #expect(absolute.curves.count == 1)
        let fullArc = absolute.curves[0] as! EllipseCurve
        #expect(fullArc.aX == 5)
        #expect(fullArc.xRadius == 1)
        #expect(fullArc.yRadius == 1)
        TestSupportSupport.expectClose(absolute.currentPoint, Vector2(6, 0), tolerance: 1e-4)

        let defaultArc = Path()
        defaultArc.arc()
        #expect(defaultArc.curves.count == 1)
        let fullCircle = defaultArc.curves[0] as! EllipseCurve
        #expect(fullCircle.xRadius == 1)
        TestSupportSupport.expectClose(defaultArc.currentPoint, Vector2(1, 0), tolerance: 1e-4)
    }

    @Test("ellipse and absellipse")
    func ellipseAndAbsellipse() {
        let path = Path()
        path.moveTo(0, 0)
        path.absellipse(0, 0, 4, 2, 0, 2 * .pi, false, 0)
        #expect(path.curves.count == 1)
        let ellipse = path.curves[0] as! EllipseCurve
        #expect(ellipse.xRadius == 4)
        #expect(ellipse.yRadius == 2)
        TestSupportSupport.expectClose(path.currentPoint, Vector2(4, 0), tolerance: 1e-4)

        let relative = Path()
        relative.moveTo(3, 4)
        relative.ellipse(1, 1, 2, 1, 0, .pi, false, 0)
        #expect(relative.curves.count == 1)
        let relativeEllipse = relative.curves[0] as! EllipseCurve
        TestSupportSupport.expectClose(Vector2(relativeEllipse.aX, relativeEllipse.aY), Vector2(4, 5))
        TestSupportSupport.expectClose(relative.currentPoint, Vector2(2, 5))
    }

    @Test("copy, clone and JSON")
    func copyAndJSON() {
        let path = Path()
        path.moveTo(1, 2)
        path.lineTo(4, 6)
        path.quadraticCurveTo(5, 7, 8, 9)

        let copied = path.clone()
        #expect(copied !== path)
        #expect(copied.type == "Path")
        #expect(copied.curves.count == 2)
        TestSupportSupport.expectClose(copied.currentPoint, Vector2(8, 9))

        let json = path.toJSON()
        #expect(json["type"] as? String == "Path")
        #expect(json["currentPoint"] as? [Float] == [8, 9])
        let restored = Path().fromJSON(json)
        #expect(restored.curves.count == 2)
        #expect(restored.curves[1] is QuadraticBezierCurve)
        TestSupportSupport.expectClose(restored.currentPoint, Vector2(8, 9))
        TestSupportSupport.expectClose(restored.getLength(), path.getLength())
    }

    @Test("Polygon utility area orientation")
    func polygonUtilityArea() {
        let ccw = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
        let cw = [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)]
        TestSupportSupport.expectClose(PolygonUtils.area(ccw), 1)
        TestSupportSupport.expectClose(PolygonUtils.area(cw), -1)
        #expect(PolygonUtils.isClockWise(cw))
        #expect(!PolygonUtils.isClockWise(ccw))
    }
}
