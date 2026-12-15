import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath

@_spi(ThreeSwiftInternal) @testable import ThreeGeometries

let x: Float = 2
let y: Float = 3
let z: Float = 4
let w: Float = 5
let eps: Float = 0.0001
let DegToRad: Float = .pi / 180
let RadToDeg: Float = 180 / .pi

@MainActor
extension BufferGeometry {
    func parametersJSONMatches(_ other: BufferGeometry) -> Bool {
        guard parameterValues != nil, other.parameterValues != nil else {
            return parameterValues == nil && other.parameterValues == nil
        }
        var lhs = toJSON()
        var rhs = other.toJSON()
        lhs.removeValue(forKey: "uuid")
        rhs.removeValue(forKey: "uuid")
        return TestSupportSupport.canonicalJSON(lhs) == TestSupportSupport.canonicalJSON(rhs)
    }
}
enum TestSupportSupport {
    static func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
        let limit = tolerance * max(1, abs(expected))
        #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
    }

    static func expectClose(_ actual: Vector3, _ expected: Vector3, tolerance: Float = 1e-5) {
        TestSupportSupport.expectClose(actual.x, expected.x, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.y, expected.y, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.z, expected.z, tolerance: tolerance)
    }

    static func expectElementsClose(_ actual: [Float], _ expected: [Float], tolerance: Float = 0.001) {
        #expect(actual.count == expected.count, "expected \(expected.count) elements, got \(actual.count)")
        for index in 0..<min(actual.count, expected.count) {
            TestSupportSupport.expectClose(actual[index], expected[index], tolerance: tolerance)
        }
    }

    @MainActor
    static func attributeFlattenedValues(_ attribute: any GeometryAttribute) -> [Float] {
        if let interleaved = attribute as? InterleavedBufferAttribute {
            var values: [Float] = []
            let source = interleaved.data.array
            for index in 0..<interleaved.count {
                let start = index * interleaved.data.stride + interleaved.offset
                for component in 0..<interleaved.itemSize {
                    values.append(source[start + component])
                }
            }
            return values
        }
        return attribute.array.toArray()
    }

    @MainActor
    static func bufferAttributeEquals(
        _ a: any GeometryAttribute,
        _ b: any GeometryAttribute,
        tolerance: Float = 0.0001,
    ) -> Bool {
        guard a.count == b.count, a.itemSize == b.itemSize else { return false }
        let valuesA = TestSupportSupport.attributeFlattenedValues(a)
        let valuesB = TestSupportSupport.attributeFlattenedValues(b)
        let count = min(valuesA.count, valuesB.count)
        guard valuesA.count == valuesB.count else { return false }
        for index in 0..<count where abs(valuesA[index] - valuesB[index]) > tolerance {
            return false
        }
        return true
    }

    @MainActor
    static func getBBForVertices(_ vertices: [Float]) -> Box3 {
        let geometry = BufferGeometry()
        geometry.setAttribute(.position, BufferAttribute(TypedArray(vertices, kind: .float32), 3))
        geometry.computeBoundingBox()
        return geometry.boundingBox ?? Box3()
    }

    @MainActor
    static func getBSForVertices(_ vertices: [Float]) -> Sphere {
        let geometry = BufferGeometry()
        geometry.setAttribute(.position, BufferAttribute(TypedArray(vertices, kind: .float32), 3))
        geometry.computeBoundingSphere()
        return geometry.boundingSphere ?? Sphere()
    }

    @MainActor
    static func getNormalsForVertices(_ vertices: [Float]) -> [Float] {
        let geometry = BufferGeometry()
        geometry.setAttribute(.position, BufferAttribute(TypedArray(vertices, kind: .float32), 3))
        geometry.computeVertexNormals()
        guard let normal = geometry.attributes[.normal] else {
            Issue.record("normal attribute was created")
            return []
        }
        return TestSupportSupport.attributeFlattenedValues(normal)
    }

    static func canonicalJSON(_ value: [String: Any]) -> String? {
        guard JSONSerialization.isValidJSONObject(value),
            let data = try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys])
        else { return nil }
        return String(data: data, encoding: .utf8)
    }

    @MainActor
    static func runStandardGeometryTests(_ geometries: [BufferGeometry]) {
        for geometry in geometries {
            #expect(geometry.id >= 0)
            #expect(!geometry.uuid.isEmpty)

            let copy = geometry.clone()
            #expect(copy !== geometry)
            #expect(copy.uuid != geometry.uuid, "clone uuid should differ from original")
            #expect(copy.id != geometry.id, "clone id should differ from original")
            #expect(copy.type == geometry.type)
            #expect(copy.name == geometry.name)
            #expect(copy.parametersJSONMatches(geometry))
            #expect(copy.attributes.count == geometry.attributes.count)
            for (name, attribute) in geometry.attributes {
                guard let copied = copy.attributes[name] else {
                    Issue.record("missing attribute \(name)")
                    continue
                }
                #expect(
                    TestSupportSupport.bufferAttributeEquals(attribute, copied),
                    "attribute \(name) differs after clone",
                )
            }
            #expect(copy.groups == geometry.groups)
            #expect(copy.drawRange == geometry.drawRange)
            #expect(copy.boundingBox == geometry.boundingBox)
            #expect(copy.boundingSphere == geometry.boundingSphere)

            let json = geometry.toJSON()
            #expect((json["metadata"] as? [String: Any])?["version"] as? Double == 4.7)
            #expect((json["metadata"] as? [String: Any])?["type"] as? String == "BufferGeometry")
            #expect((json["metadata"] as? [String: Any])?["generator"] as? String == "BufferGeometry.toJSON")
            #expect(json["type"] as? String == geometry.type.rawValue)
            #expect(json["uuid"] as? String == geometry.uuid)
            #expect(json["name"] as? String == geometry.name)
            #expect(json["id"] == nil)

            var originalWithoutUUID = json
            originalWithoutUUID.removeValue(forKey: "uuid")
            var cloneWithoutUUID = copy.toJSON()
            cloneWithoutUUID.removeValue(forKey: "uuid")
            #expect(
                TestSupportSupport.canonicalJSON(originalWithoutUUID)
                    == TestSupportSupport.canonicalJSON(cloneWithoutUUID)
            )
        }
    }
}
