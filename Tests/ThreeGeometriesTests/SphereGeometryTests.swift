import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath

@_spi(ThreeSwiftInternal) @testable import ThreeGeometries

@MainActor
@Suite("SphereGeometry")
struct SphereGeometryTests {
    private func makeGeometries() -> [SphereGeometry] {
        [
            SphereGeometry(),
            SphereGeometry(10),
            SphereGeometry(10, 20),
            SphereGeometry(10, 20, 30),
            SphereGeometry(10, 20, 30, 0.5),
            SphereGeometry(10, 20, 30, 0.5, 1.0),
            SphereGeometry(10, 20, 30, 0.5, 1.0, 0.4),
            SphereGeometry(10, 20, 30, 0.5, 1.0, 0.4, 2.0),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((SphereGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(SphereGeometry().type == "SphereGeometry")
    }

    @Test("type")
    func type() {
        #expect(SphereGeometry().type == "SphereGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        TestSupportSupport.runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes and bounds")
    func attributesAndBounds() throws {
        let geometry = SphereGeometry()
        #expect(geometry.isSphereGeometry)
        #expect(
            geometry.parameters
                == SphereGeometry.Parameters(
                    radius: 1,
                    widthSegments: 32,
                    heightSegments: 16,
                    phiStart: 0,
                    phiLength: .pi * 2,
                    thetaStart: 0,
                    thetaLength: .pi,
                )
        )
        #expect(geometry.getAttribute(.position)?.count == 33 * 17)
        #expect(geometry.getAttribute(.normal)?.count == 33 * 17)
        #expect(geometry.getAttribute(.uv)?.count == 33 * 17)
        #expect(geometry.getIndex()?.count == 32 * 16 * 6 - 32 * 3 - 32 * 3)

        let normals = try #require(geometry.getAttribute(.normal)).array.toArray()
        for index in stride(from: 0, to: normals.count, by: 3) {
            let length = sqrt(
                normals[index] * normals[index] + normals[index + 1] * normals[index + 1] + normals[index + 2]
                    * normals[index + 2]
            )
            TestSupportSupport.expectClose(length, 1, tolerance: 0.0001)
        }

        geometry.computeBoundingBox()
        TestSupportSupport.expectClose(try #require(geometry.boundingBox).min.x, -1, tolerance: 0.001)
        TestSupportSupport.expectClose(try #require(geometry.boundingBox).max.x, 1, tolerance: 0.001)
        TestSupportSupport.expectClose(try #require(geometry.boundingBox).min.y, -1, tolerance: 0.001)
        TestSupportSupport.expectClose(try #require(geometry.boundingBox).max.y, 1, tolerance: 0.001)
        geometry.computeBoundingSphere()
        TestSupportSupport.expectClose(try #require(geometry.boundingSphere).radius, 1, tolerance: 0.001)
    }
}
