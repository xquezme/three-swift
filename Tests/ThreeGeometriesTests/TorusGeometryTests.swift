import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath

@_spi(ThreeSwiftInternal) @testable import ThreeGeometries

@MainActor
@Suite("TorusGeometry")
struct TorusGeometryTests {
    private func makeGeometries() -> [TorusGeometry] {
        [
            TorusGeometry(),
            TorusGeometry(10),
            TorusGeometry(10, 20),
            TorusGeometry(10, 20, 30),
            TorusGeometry(10, 20, 30, 10),
            TorusGeometry(10, 20, 30, 10, 2.0),
            TorusGeometry(10, 20, 30, 10, 2.0, .pi * 0.5),
            TorusGeometry(10, 20, 30, 10, 2.0, .pi * 0.5, .pi),
        ]
    }

    @Test("Extending")
    func extending() {
        #expect((TorusGeometry() as Any) is BufferGeometry)
    }

    @Test("Instancing")
    func instancing() {
        #expect(TorusGeometry().type == "TorusGeometry")
    }

    @Test("type")
    func type() {
        #expect(TorusGeometry().type == "TorusGeometry")
    }

    @Test("Standard geometry tests")
    func standardGeometryTests() {
        TestSupportSupport.runStandardGeometryTests(makeGeometries())
    }

    @Test("attributes and bounds")
    func attributesAndBounds() throws {
        let geometry = TorusGeometry()
        #expect(geometry.isTorusGeometry)
        #expect(
            geometry.parameters
                == TorusGeometry.Parameters(
                    radius: 1,
                    tube: 0.4,
                    radialSegments: 12,
                    tubularSegments: 48,
                    arc: .pi * 2,
                    thetaStart: 0,
                    thetaLength: .pi * 2,
                )
        )
        #expect(geometry.getAttribute(.position)?.count == 13 * 49)
        #expect(geometry.getAttribute(.normal)?.count == 13 * 49)
        #expect(geometry.getAttribute(.uv)?.count == 13 * 49)
        #expect(geometry.getIndex()?.count == 12 * 48 * 6)
        #expect(geometry.groups.isEmpty)

        geometry.computeBoundingBox()
        TestSupportSupport.expectClose(try #require(geometry.boundingBox).min.x, -1.4, tolerance: 0.001)
        TestSupportSupport.expectClose(try #require(geometry.boundingBox).max.x, 1.4, tolerance: 0.001)
        TestSupportSupport.expectClose(try #require(geometry.boundingBox).min.z, -0.4, tolerance: 0.001)
        TestSupportSupport.expectClose(try #require(geometry.boundingBox).max.z, 0.4, tolerance: 0.001)

        let normals = try #require(geometry.getAttribute(.normal)).array.toArray()
        for index in stride(from: 0, to: normals.count, by: 3) {
            let length = sqrt(
                normals[index] * normals[index] + normals[index + 1] * normals[index + 1] + normals[index + 2]
                    * normals[index + 2]
            )
            TestSupportSupport.expectClose(length, 1, tolerance: 0.001)
        }
    }
}
