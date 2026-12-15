import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath

@testable import ThreeCurves

enum TestSupportSupport {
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

    static func expectClose(_ actual: [Float], _ expected: [Float], tolerance: Float = 1e-5) {
        #expect(actual.count == expected.count)
        for i in 0..<min(actual.count, expected.count) {
            TestSupportSupport.expectClose(actual[i], expected[i], tolerance: tolerance)
        }
    }
}
