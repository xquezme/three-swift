import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("LineCurve")
struct LineCurveTests {
    private let points = [
        Vector2(0, 0),
        Vector2(10, 10),
        Vector2(-10, 10),
        Vector2(-8, 5),
    ]

    private func makeCurve() -> LineCurve {
        LineCurve(points[0], points[1])
    }

    @Test("Extending")
    func extending() {
        let object = LineCurve()
        #expect(object is Curve<Vector2>)
    }

    @Test("Instancing")
    func instancing() {
        let object = LineCurve()
        #expect(object.type == "LineCurve")
        #expect(object.v1.equals(Vector2(0, 0)))
        #expect(object.v2.equals(Vector2(0, 0)))
    }

    @Test("type")
    func type() {
        let object = LineCurve()
        #expect(object.type == "LineCurve")
    }

    @Test("isLineCurve")
    func isLineCurve() {
        let object = LineCurve()
        #expect(object.isLineCurve)
    }

    @Test("getPointAt")
    func getPointAt() {
        let curve = LineCurve(points[0], points[3])
        let expectedPoints = [
            Vector2(0, 0),
            Vector2(-2.4, 1.5),
            Vector2(-4, 2.5),
            Vector2(-8, 5),
        ]
        let values: [Float] = [0, 0.3, 0.5, 1]
        for i in 0..<values.count {
            TestSupportSupport.expectClose(curve.getPointAt(values[i]), expectedPoints[i])
        }
    }

    @Test("getTangent/getTangentAt")
    func getTangentGetTangentAt() {
        let curve = makeCurve()
        let tangent = curve.getTangent(0)
        let expectedTangent = Float(0.5).squareRoot()
        TestSupportSupport.expectClose(tangent.x, expectedTangent)
        TestSupportSupport.expectClose(tangent.y, expectedTangent)

        let tangentAt = curve.getTangentAt(0)
        TestSupportSupport.expectClose(tangentAt.x, expectedTangent)
        TestSupportSupport.expectClose(tangentAt.y, expectedTangent)
    }

    @Test("Simple curve")
    func simpleCurve() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(0, 0),
            Vector2(2, 2),
            Vector2(4, 4),
            Vector2(6, 6),
            Vector2(8, 8),
            Vector2(10, 10),
        ]
        let points = curve.getPoints()
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            TestSupportSupport.expectClose(points[i], expectedPoints[i])
        }

        let second = LineCurve(self.points[1], self.points[2])
        let secondExpected = [
            Vector2(10, 10),
            Vector2(6, 10),
            Vector2(2, 10),
            Vector2(-2, 10),
            Vector2(-6, 10),
            Vector2(-10, 10),
        ]
        let secondPoints = second.getPoints()
        #expect(secondPoints.count == secondExpected.count)
        for i in 0..<secondExpected.count {
            TestSupportSupport.expectClose(secondPoints[i], secondExpected[i])
        }
    }

    @Test("getLength/getLengths")
    func getLengthGetLengths() {
        let curve = makeCurve()
        TestSupportSupport.expectClose(curve.getLength(), Float(200).squareRoot())

        let lengths = curve.getLengths(5)
        let expectedLengths: [Float] = [
            0,
            Float(8).squareRoot(),
            Float(32).squareRoot(),
            Float(72).squareRoot(),
            Float(128).squareRoot(),
            Float(200).squareRoot(),
        ]
        #expect(lengths.count == expectedLengths.count)
        for i in 0..<expectedLengths.count {
            TestSupportSupport.expectClose(lengths[i], expectedLengths[i])
        }
    }

    @Test("getUtoTmapping")
    func getUtoTmapping() {
        let curve = makeCurve()
        let start = curve.getUtoTmapping(0, 0)
        let end = curve.getUtoTmapping(0, curve.getLength())
        let somewhere = curve.getUtoTmapping(0.3, 0)
        #expect(start == 0)
        #expect(end == 1)
        TestSupportSupport.expectClose(somewhere, 0.3)
    }

    @Test("getSpacedPoints")
    func getSpacedPoints() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector2(0, 0),
            Vector2(2.5, 2.5),
            Vector2(5, 5),
            Vector2(7.5, 7.5),
            Vector2(10, 10),
        ]
        let points = curve.getSpacedPoints(4)
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            TestSupportSupport.expectClose(points[i], expectedPoints[i])
        }
    }

    @Test("copy, clone and JSON")
    func copyAndJSON() {
        let curve = makeCurve()
        curve.arcLengthDivisions = 50
        let copy = curve.clone()
        #expect(copy !== curve)
        #expect(copy.arcLengthDivisions == 50)
        TestSupportSupport.expectClose(copy.v1, points[0])
        TestSupportSupport.expectClose(copy.v2, points[1])

        let json = curve.toJSON()
        #expect(json["type"] as? String == "LineCurve")
        let restored = LineCurve().fromJSON(json)
        TestSupportSupport.expectClose(restored.v1, points[0])
        TestSupportSupport.expectClose(restored.v2, points[1])
        #expect(restored.arcLengthDivisions == 50)
    }
}
