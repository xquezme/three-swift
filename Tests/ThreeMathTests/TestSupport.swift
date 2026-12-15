import CoreGraphics
import Foundation
import Testing

@_spi(ThreeSwiftInternal) @testable import ThreeMath

let x: Float = 2
let y: Float = 3
let z: Float = 4
let w: Float = 5
let eps: Float = 0.0001

let negInf2 = Vector2(-Float.infinity, -Float.infinity)
let posInf2 = Vector2(Float.infinity, Float.infinity)
let negOne2 = Vector2(-1, -1)
let zero2 = Vector2()
let one2 = Vector2(1, 1)
let two2 = Vector2(2, 2)

let negInf3 = Vector3(-Float.infinity, -Float.infinity, -Float.infinity)
let posInf3 = Vector3(Float.infinity, Float.infinity, Float.infinity)
let zero3 = Vector3()
let one3 = Vector3(1, 1, 1)
let two3 = Vector3(2, 2, 2)

struct TestBufferAttribute: BufferAttributeReadable {
    let data: [Float]
    let itemSize: Int

    init(_ data: [Float], _ itemSize: Int) {
        self.data = data
        self.itemSize = itemSize
    }

    var count: Int {
        data.count / itemSize
    }

    func getX(_ index: Int) -> Float {
        data[index * itemSize]
    }

    func getY(_ index: Int) -> Float {
        itemSize > 1 ? data[index * itemSize + 1] : 0
    }

    func getZ(_ index: Int) -> Float {
        itemSize > 2 ? data[index * itemSize + 2] : 0
    }

    func getW(_ index: Int) -> Float {
        itemSize > 3 ? data[index * itemSize + 3] : 0
    }
}

struct TestPerspectiveCamera: CameraMatrixSource {
    let matrixWorldInverse: Matrix4
    let projectionMatrix: Matrix4
    let projectionMatrixInverse: Matrix4
    let matrixWorld: Matrix4

    init(_ fov: Float, _ aspect: Float, _ near: Float, _ far: Float) {
        let top = near * tan(MathUtils.degToRad(0.5 * fov))
        let height = 2 * top
        let width = aspect * height
        let left = -0.5 * width

        var projection = Matrix4()
        projection.makePerspective(left, left + width, top, top - height, near, far)
        projectionMatrix = projection

        var inverse = projection
        inverse.invert()
        projectionMatrixInverse = inverse

        matrixWorldInverse = Matrix4()
        matrixWorld = Matrix4()
    }
}

private let colorManagementTestLock = NSLock()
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

    static func expectClose(_ actual: Vector4, _ expected: Vector4, tolerance: Float = 1e-5) {
        TestSupportSupport.expectClose(actual.x, expected.x, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.y, expected.y, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.z, expected.z, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.w, expected.w, tolerance: tolerance)
    }

    static func expectClose(_ actual: Quaternion, _ expected: Quaternion, tolerance: Float = 1e-5) {
        TestSupportSupport.expectClose(actual.x, expected.x, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.y, expected.y, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.z, expected.z, tolerance: tolerance)
        TestSupportSupport.expectClose(actual.w, expected.w, tolerance: tolerance)
    }

    static func expectMatrixClose(_ a: Matrix3, _ b: Matrix3, tolerance: Float = 0.0001) {
        let ae = a.elements
        let be = b.elements
        #expect(ae.count == be.count)
        for i in 0..<min(ae.count, be.count) {
            TestSupportSupport.expectClose(ae[i], be[i], tolerance: tolerance)
        }
    }

    static func expectMatrixClose(_ a: Matrix4, _ b: Matrix4, tolerance: Float = 0.0001) {
        let ae = a.elements
        let be = b.elements
        #expect(ae.count == be.count)
        for i in 0..<min(ae.count, be.count) {
            TestSupportSupport.expectClose(ae[i], be[i], tolerance: tolerance)
        }
    }

    static func expectElementsClose(_ a: [Float], _ b: [Float], tolerance: Float = 0.0001) {
        #expect(a.count == b.count)
        for i in 0..<min(a.count, b.count) {
            TestSupportSupport.expectClose(a[i], b[i], tolerance: tolerance)
        }
    }

    static func withColorManagement(_ enabled: Bool, _ body: () -> Void) {
        colorManagementTestLock.lock()
        let previous = ColorManagement.enabled
        ColorManagement.enabled = enabled
        defer {
            ColorManagement.enabled = previous
            colorManagementTestLock.unlock()
        }
        body()
    }

    static func expectThrows(_ messagePart: String, _ body: () throws -> Void) {
        var thrown = false
        do {
            try body()
        } catch {
            thrown = true
            #expect("\(error)".contains(messagePart))
        }
        #expect(thrown)
    }

    static func withValue<T>(_ value: T, _ body: (inout T) -> Void) -> T {
        var copy = value
        body(&copy)
        return copy
    }

    static func withColorManagementTestLock(_ body: () -> Void) {
        colorManagementTestLock.lock()
        defer { colorManagementTestLock.unlock() }
        body()
    }

    static func compareBox(_ a: Box3, _ b: Box3, threshold: Float = 0.0001) -> Bool {
        a.min.distanceTo(b.min) < threshold && a.max.distanceTo(b.max) < threshold
    }

    static func comparePlane(_ a: Plane, _ b: Plane, threshold: Float = 0.0001) -> Bool {
        a.normal.distanceTo(b.normal) < threshold && abs(a.constant - b.constant) < threshold
    }
}
