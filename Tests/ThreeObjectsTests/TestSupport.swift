import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeTextures

enum TestSupportSupport {
    static func translationMatrix(_ x: Float, _ y: Float, _ z: Float) -> Matrix4 {
        var matrix = Matrix4()
        matrix.makeTranslation(x, y, z)
        return matrix
    }

    static func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
        let limit = tolerance * max(1, abs(expected))
        #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
    }

    static func expectClose(_ actual: Vector2, _ expected: Vector2, tolerance: Float = 1e-5) {
        TestSupportSupport.expectClose(actual.x, expected.x, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.y, expected.y, tolerance: tolerance)
    }

    static func expectClose(_ actual: Vector3, _ expected: Vector3, tolerance: Float = 1e-5) {
        TestSupportSupport.expectClose(actual.x, expected.x, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.y, expected.y, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.z, expected.z, tolerance: tolerance)
    }

    static func expectClose(_ actual: Quaternion, _ expected: Quaternion, tolerance: Float = 1e-5) {
        TestSupportSupport.expectClose(actual.x, expected.x, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.y, expected.y, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.z, expected.z, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.w, expected.w, tolerance: tolerance)
    }

    static func expectMatrixClose(
        _ actual: Matrix4,
        _ expected: Matrix4,
        tolerance: Float = 0.0001,
    ) {
        let a = actual.elements
        let e = expected.elements
        for index in 0..<16 {
            TestSupportSupport.expectClose(a[index], e[index], tolerance: tolerance)
        }
    }
}
