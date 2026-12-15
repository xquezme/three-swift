import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath

@_spi(ThreeSwiftInternal) @testable import ThreeGeometries

@MainActor
@Suite("OctahedronGeometry")
struct OctahedronGeometryTests {
    @Test("Extending")
    func extending() {
        #expect((OctahedronGeometry() as Any) is PolyhedronGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(OctahedronGeometry().type == "OctahedronGeometry")
    }

    @Test("type")
    func type() {
        #expect(OctahedronGeometry().type == "OctahedronGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        TestSupportSupport.runStandardGeometryTests([
            OctahedronGeometry(),
            OctahedronGeometry(10),
            OctahedronGeometry(10, 0),
        ])
    }

    @Test("attributes and bounds")
    func attributesAndBounds() throws {
        let geometry = OctahedronGeometry()
        #expect(geometry.isOctahedronGeometry)
        #expect(geometry.parameters.radius == 1)
        #expect(geometry.parameters.detail == 0)
        #expect(geometry.getAttribute(.position)?.count == 24)
        #expect(geometry.getAttribute(.normal)?.count == 24)
        #expect(OctahedronGeometry(1, 1).getAttribute(.position)?.count == 96)

        geometry.computeBoundingBox()
        TestSupportSupport.expectClose(try #require(geometry.boundingBox).min.x, -1 / sqrt(Float(1)), tolerance: 0.001)
        TestSupportSupport.expectClose(try #require(geometry.boundingBox).max.x, 1, tolerance: 0.001)
        geometry.computeBoundingSphere()
        TestSupportSupport.expectClose(try #require(geometry.boundingSphere).radius, 1, tolerance: 0.001)
    }
}
