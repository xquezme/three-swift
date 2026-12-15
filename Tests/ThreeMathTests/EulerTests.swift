import CoreGraphics
import Foundation
import Testing

@_spi(ThreeSwiftInternal) @testable import ThreeMath

private let eulerZero = Euler(0, 0, 0, .xyz)
private let eulerAxyz = Euler(1, 0, 0, .xyz)
private let eulerAzyx = Euler(0, 1, 0, .zyx)

@Suite("Euler")
struct EulerTests {
    @Test("Instancing")
    func instancing() {
        let a = Euler()
        #expect(a.equals(eulerZero))
        #expect(!a.equals(eulerAxyz))
        #expect(!a.equals(eulerAzyx))
    }

    @Test("DEFAULT_ORDER")
    func defaultOrder() {
        #expect(Euler.DEFAULT_ORDER == .xyz)
        #expect(Euler.DEFAULT_ORDER.rawValue == "XYZ")
    }

    @Test("x")
    func xTest() {
        var a = Euler()
        #expect(a.x == 0)

        a = Euler(1, 2, 3)
        #expect(a.x == 1)

        a = Euler(4, 5, 6, .xyz)
        #expect(a.x == 4)

        a = Euler(7, 8, 9, .xyz)
        a.x = 10
        #expect(a.x == 10)

        a = Euler(11, 12, 13, .xyz)
        a.x = 14
        #expect(a.x == 14)
    }

    @Test("y")
    func yTest() {
        var a = Euler()
        #expect(a.y == 0)

        a = Euler(1, 2, 3)
        #expect(a.y == 2)

        a = Euler(4, 5, 6, .xyz)
        #expect(a.y == 5)

        a = Euler(7, 8, 9, .xyz)
        a.y = 10
        #expect(a.y == 10)

        a = Euler(11, 12, 13, .xyz)
        a.y = 14
        #expect(a.y == 14)
    }

    @Test("z")
    func zTest() {
        var a = Euler()
        #expect(a.z == 0)

        a = Euler(1, 2, 3)
        #expect(a.z == 3)

        a = Euler(4, 5, 6, .xyz)
        #expect(a.z == 6)

        a = Euler(7, 8, 9, .xyz)
        a.z = 10
        #expect(a.z == 10)

        a = Euler(11, 12, 13, .xyz)
        a.z = 14
        #expect(a.z == 14)
    }

    @Test("order")
    func orderTest() {
        var a = Euler()
        #expect(a.order == Euler.DEFAULT_ORDER)

        a = Euler(1, 2, 3)
        #expect(a.order == Euler.DEFAULT_ORDER)

        a = Euler(4, 5, 6, .yzx)
        #expect(a.order == .yzx)

        a = Euler(7, 8, 9, .yzx)
        a.order = .zxy
        #expect(a.order == .zxy)

        a = Euler(11, 12, 13, .yzx)
        a.order = .zxy
        #expect(a.order == .zxy)
    }

    @Test("isEuler")
    func isEuler() {
        let a = Euler()
        #expect(a.isEuler)
    }

    @Test("clone/copy/equals")
    func cloneCopyEquals() {
        let a = eulerAxyz.clone()
        #expect(a.equals(eulerAxyz))
        #expect(!a.equals(eulerZero))
        #expect(!a.equals(eulerAzyx))

        var b = a
        b.copy(eulerAzyx)
        #expect(b.equals(eulerAzyx))
        #expect(!b.equals(eulerAxyz))
        #expect(!b.equals(eulerZero))
    }

    @Test("Quaternion.setFromEuler/Euler.setFromQuaternion")
    func quaternionSetFromEulerEulerSetFromQuaternion() {
        let testValues = [eulerZero, eulerAxyz, eulerAzyx]
        for v in testValues {
            let q = TestSupportSupport.withValue(Quaternion()) { $0.setFromEuler(v) }
            var euler = Euler()
            euler.setFromQuaternion(q, v.order)
            let q2 = TestSupportSupport.withValue(Quaternion()) { $0.setFromEuler(euler) }
            #expect(EulerTestsPrivateSupport.quatEquals(q, q2))
        }
    }

    @Test("Matrix4.makeRotationFromEuler/Euler.setFromRotationMatrix")
    func matrix4MakeRotationFromEulerEulerSetFromRotationMatrix() {
        let testValues = [eulerZero, eulerAxyz, eulerAzyx]
        for v in testValues {
            let m = TestSupportSupport.withValue(Matrix4()) { $0.makeRotationFromEuler(v) }
            var euler = Euler()
            euler.setFromRotationMatrix(m, v.order)
            let m2 = TestSupportSupport.withValue(Matrix4()) { $0.makeRotationFromEuler(euler) }
            TestSupportSupport.expectMatrixClose(m, m2, tolerance: 0.0001)
        }
    }

    @Test("reorder")
    func reorder() {
        let testValues = [eulerZero, eulerAxyz, eulerAzyx]
        for v in testValues {
            var euler = v
            let q = TestSupportSupport.withValue(Quaternion()) { $0.setFromEuler(euler) }

            euler.reorder(.yzx)
            let q2 = TestSupportSupport.withValue(Quaternion()) { $0.setFromEuler(euler) }
            #expect(EulerTestsPrivateSupport.quatEquals(q, q2))

            euler.reorder(.zxy)
            let q3 = TestSupportSupport.withValue(Quaternion()) { $0.setFromEuler(euler) }
            #expect(EulerTestsPrivateSupport.quatEquals(q, q3))
        }
    }

    @Test("set/get properties, check callbacks")
    func setGetProperties() {
        var a = Euler()
        a.x = 1
        a.y = 2
        a.z = 3
        a.order = .zyx

        #expect(a.x == 1)
        #expect(a.y == 2)
        #expect(a.z == 3)
        #expect(a.order == .zyx)
    }

    @Test("clone/copy, check callbacks")
    func cloneCopy() {
        var a = Euler(1, 2, 3, .zxy)
        let b = Euler(4, 5, 6, .xzy)

        a = b.clone()
        #expect(a.equals(b))

        a = Euler(1, 2, 3, .zxy)
        a.copy(b)
        #expect(a.equals(b))
    }

    @Test("toArray")
    func toArray() {
        let a = Euler(x, y, z, .yxz)

        var array = a.toArray()
        #expect(array[0] == x)
        #expect(array[1] == y)
        #expect(array[2] == z)
        #expect(array.count == 3)

        array = []
        a.toArray(&array)
        #expect(array[0] == x)
        #expect(array[1] == y)
        #expect(array[2] == z)

        array = []
        a.toArray(&array, 1)
        #expect(array.count == 4)
        #expect(array[0] == 0)
        #expect(array[1] == x)
        #expect(array[2] == y)
        #expect(array[3] == z)
    }

    @Test("fromArray")
    func fromArray() {
        var a = Euler()
        let array: [Float] = [x, y, z]
        a.fromArray(array)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
        #expect(a.order == .xyz)

        a = Euler()
        a.fromArray(array, order: .zxy)
        #expect(a.x == x)
        #expect(a.y == y)
        #expect(a.z == z)
        #expect(a.order == .zxy)
    }

    @Test("iterable")
    func iterable() {
        let e = Euler(0.5, 0.75, 1, .yzx)
        let array = Array(e)
        #expect(array[0] == 0.5)
        #expect(array[1] == 0.75)
        #expect(array[2] == 1)
        #expect(array.count == 3)
    }
}
private enum EulerTestsPrivateSupport {
    static func quatEquals(_ a: Quaternion, _ b: Quaternion, tolerance: Float = 0.0001) -> Bool {
        let diff = abs(a.x - b.x) + abs(a.y - b.y) + abs(a.z - b.z) + abs(a.w - b.w)
        return diff < tolerance
    }
}
