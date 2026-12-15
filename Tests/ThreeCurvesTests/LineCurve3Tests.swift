import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath

@testable import ThreeCurves

@MainActor
@Suite("LineCurve3")
struct LineCurve3Tests {
    private let points = [
        Vector3(0, 0, 0),
        Vector3(10, 10, 10),
        Vector3(-10, 10, -10),
        Vector3(-8, 5, -7),
    ]

    private func makeCurve() -> LineCurve3 {
        LineCurve3(points[0], points[1])
    }

    @Test("Extending")
    func extending() {
        let object = LineCurve3()
        #expect(object is Curve<Vector3>)
    }

    @Test("Instancing")
    func instancing() {
        let object = LineCurve3()
        #expect(object.type == "LineCurve3")
    }

    @Test("type")
    func type() {
        let object = LineCurve3()
        #expect(object.type == "LineCurve3")
    }

    @Test("isLineCurve3")
    func isLineCurve3() {
        let object = LineCurve3()
        #expect(object.isLineCurve3)
    }

    @Test("getPointAt")
    func getPointAt() {
        let curve = LineCurve3(points[0], points[3])
        let expectedPoints = [
            Vector3(0, 0, 0),
            Vector3(-2.4, 1.5, -2.1),
            Vector3(-4, 2.5, -3.5),
            Vector3(-8, 5, -7),
        ]
        let values: [Float] = [0, 0.3, 0.5, 1]
        for i in 0..<values.count {
            TestSupportSupport.expectClose(curve.getPointAt(values[i]), expectedPoints[i])
        }
    }

    @Test("Simple curve")
    func simpleCurve() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector3(0, 0, 0),
            Vector3(2, 2, 2),
            Vector3(4, 4, 4),
            Vector3(6, 6, 6),
            Vector3(8, 8, 8),
            Vector3(10, 10, 10),
        ]
        let points = curve.getPoints()
        #expect(points.count == expectedPoints.count)
        for i in 0..<expectedPoints.count {
            TestSupportSupport.expectClose(points[i], expectedPoints[i])
        }

        let second = LineCurve3(self.points[1], self.points[2])
        let secondExpected = [
            Vector3(10, 10, 10),
            Vector3(6, 10, 6),
            Vector3(2, 10, 2),
            Vector3(-2, 10, -2),
            Vector3(-6, 10, -6),
            Vector3(-10, 10, -10),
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
        TestSupportSupport.expectClose(curve.getLength(), Float(300).squareRoot())

        let lengths = curve.getLengths(5)
        let expectedLengths: [Float] = [
            0,
            Float(12).squareRoot(),
            Float(48).squareRoot(),
            Float(108).squareRoot(),
            Float(192).squareRoot(),
            Float(300).squareRoot(),
        ]
        #expect(lengths.count == expectedLengths.count)
        for i in 0..<expectedLengths.count {
            TestSupportSupport.expectClose(lengths[i], expectedLengths[i])
        }
    }

    @Test("getTangent/getTangentAt")
    func getTangentGetTangentAt() {
        let curve = makeCurve()
        let expected = Float(1.0 / 3.0).squareRoot()

        let tangent = curve.getTangent(0.5)
        TestSupportSupport.expectClose(tangent.x, expected)
        TestSupportSupport.expectClose(tangent.y, expected)
        TestSupportSupport.expectClose(tangent.z, expected)

        let tangentAt = curve.getTangentAt(0.5)
        TestSupportSupport.expectClose(tangentAt.x, expected)
        TestSupportSupport.expectClose(tangentAt.y, expected)
        TestSupportSupport.expectClose(tangentAt.z, expected)
    }

    @Test("computeFrenetFrames")
    func computeFrenetFrames() {
        let curve = makeCurve()
        let expectedBinormal = Vector3(-0.5 * Float(2).squareRoot(), 0.5 * Float(2).squareRoot(), 0)
        let expectedNormal = Vector3(
            (1.0 / 6.0).squareRoot(),
            (1.0 / 6.0).squareRoot(),
            -(2.0 / 3.0).squareRoot(),
        )
        let expectedTangent = Vector3(
            (1.0 / 3.0).squareRoot(),
            (1.0 / 3.0).squareRoot(),
            (1.0 / 3.0).squareRoot(),
        )

        let frames = curve.computeFrenetFrames(1, false)
        TestSupportSupport.expectClose(frames.binormals[0], expectedBinormal)
        TestSupportSupport.expectClose(frames.normals[0], expectedNormal)
        TestSupportSupport.expectClose(frames.tangents[0], expectedTangent)
    }

    @Test("getUtoTmapping")
    func getUtoTmapping() {
        let curve = makeCurve()
        let start = curve.getUtoTmapping(0, 0)
        let end = curve.getUtoTmapping(0, curve.getLength())
        let somewhere = curve.getUtoTmapping(0.7, 0)
        #expect(start == 0)
        #expect(end == 1)
        TestSupportSupport.expectClose(somewhere, 0.7)
    }

    @Test("getSpacedPoints")
    func getSpacedPoints() {
        let curve = makeCurve()
        let expectedPoints = [
            Vector3(0, 0, 0),
            Vector3(2.5, 2.5, 2.5),
            Vector3(5, 5, 5),
            Vector3(7.5, 7.5, 7.5),
            Vector3(10, 10, 10),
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
        let copy = curve.clone()
        #expect(copy !== curve)
        #expect(copy.type == "LineCurve3")
        TestSupportSupport.expectClose(copy.v1, points[0])
        TestSupportSupport.expectClose(copy.v2, points[1])

        let json = curve.toJSON()
        let restored = LineCurve3().fromJSON(json)
        TestSupportSupport.expectClose(restored.v1, points[0])
        TestSupportSupport.expectClose(restored.v2, points[1])
    }
}
