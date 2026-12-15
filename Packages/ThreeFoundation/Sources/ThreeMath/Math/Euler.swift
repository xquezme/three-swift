import CoreGraphics
import Foundation
import ThreeMacros

/// A class representing Euler angles.
///
/// ```js
/// const a = new THREE.Euler( 0, 1, 1.57, 'XYZ' );
/// const b = new THREE.Vector3( 1, 0, 1 );
/// b.applyEuler( a );
/// ```
///
/// ```swift
/// let a = Euler(0, 1, 1.57, .xyz)
/// var b = Vector3(1, 0, 1)
/// b.applyEuler(a)
/// ```
@ThreeMemberwiseInit
public struct Euler: Sendable, Equatable, Hashable, Sequence {
    /// The default Euler angle order.
    public static let DEFAULT_ORDER: EulerOrder = .xyz

    /// The angle of the x axis in radians.
    @ThreeInit(label: "_", default: 0)
    public var x: Float
    /// The angle of the y axis in radians.
    @ThreeInit(label: "_", default: 0)
    public var y: Float
    /// The angle of the z axis in radians.
    @ThreeInit(label: "_", default: 0)
    public var z: Float
    /// The order in which rotations are applied.
    @ThreeInit(label: "_", default: Euler.DEFAULT_ORDER)
    public var order: EulerOrder

    /// The type flag corresponding to Three.js `isEuler`.
    public var isEuler: Bool { true }

    @discardableResult
    public mutating func set(_ x: Float, _ y: Float, _ z: Float, _ order: EulerOrder? = nil) -> Self {
        self.x = x
        self.y = y
        self.z = z
        if let order {
            self.order = order
        }
        return self
    }

    public func clone() -> Euler {
        Euler(x, y, z, order)
    }

    @discardableResult
    public mutating func copy(_ euler: Euler) -> Self {
        x = euler.x
        y = euler.y
        z = euler.z
        order = euler.order
        return self
    }

    @discardableResult
    public mutating func setFromRotationMatrix(
        _ m: Matrix4,
        _ order: EulerOrder? = nil,
        _ update: Bool = true,
    ) -> Self {
        let resolvedOrder = order ?? self.order
        let te = m.elements
        let m11 = te[0]
        let m12 = te[4]
        let m13 = te[8]
        let m21 = te[1]
        let m22 = te[5]
        let m23 = te[9]
        let m31 = te[2]
        let m32 = te[6]
        let m33 = te[10]

        switch resolvedOrder {
        case .xyz:
            y = asin(MathUtils.clamp(m13, -1, 1))

            if Swift.abs(m13) < 0.9999999 {
                x = Foundation.atan2(-m23, m33)
                z = Foundation.atan2(-m12, m11)
            } else {
                x = Foundation.atan2(m32, m22)
                z = 0
            }

        case .yxz:
            x = asin(-MathUtils.clamp(m23, -1, 1))

            if Swift.abs(m23) < 0.9999999 {
                y = Foundation.atan2(m13, m33)
                z = Foundation.atan2(m21, m22)
            } else {
                y = Foundation.atan2(-m31, m11)
                z = 0
            }

        case .zxy:
            x = asin(MathUtils.clamp(m32, -1, 1))

            if Swift.abs(m32) < 0.9999999 {
                y = Foundation.atan2(-m31, m33)
                z = Foundation.atan2(-m12, m22)
            } else {
                y = 0
                z = Foundation.atan2(m21, m11)
            }

        case .zyx:
            y = asin(-MathUtils.clamp(m31, -1, 1))

            if Swift.abs(m31) < 0.9999999 {
                x = Foundation.atan2(m32, m33)
                z = Foundation.atan2(m21, m11)
            } else {
                x = 0
                z = Foundation.atan2(-m12, m22)
            }

        case .yzx:
            z = asin(MathUtils.clamp(m21, -1, 1))

            if Swift.abs(m21) < 0.9999999 {
                x = Foundation.atan2(-m23, m22)
                y = Foundation.atan2(-m31, m11)
            } else {
                x = 0
                y = Foundation.atan2(m13, m33)
            }

        case .xzy:
            z = asin(-MathUtils.clamp(m12, -1, 1))

            if Swift.abs(m12) < 0.9999999 {
                x = Foundation.atan2(m32, m22)
                y = Foundation.atan2(m13, m11)
            } else {
                x = Foundation.atan2(-m23, m33)
                y = 0
            }
        }

        self.order = resolvedOrder
        return self
    }

    @discardableResult
    public mutating func setFromQuaternion(
        _ q: Quaternion,
        _ order: EulerOrder? = nil,
        _ update: Bool = true,
    ) -> Self {
        var matrix = Matrix4()
        matrix.makeRotationFromQuaternion(q)
        return setFromRotationMatrix(matrix, order, update)
    }

    @discardableResult
    public mutating func setFromVector3(_ v: Vector3, _ order: EulerOrder? = nil) -> Self {
        set(v.x, v.y, v.z, order ?? self.order)
    }

    @discardableResult
    public mutating func reorder(_ newOrder: EulerOrder? = nil) -> Self {
        var quaternion = Quaternion()
        quaternion.setFromEuler(self)
        return setFromQuaternion(quaternion, newOrder)
    }

    public func equals(_ euler: Euler) -> Bool {
        euler.x == x && euler.y == y && euler.z == z && euler.order == order
    }

    @discardableResult
    public mutating func fromArray<Scalar: BinaryFloatingPoint>(
        _ array: [Scalar],
        order: EulerOrder? = nil,
    ) -> Self {
        guard array.count >= 3 else { return self }
        x = Float(array[0])
        y = Float(array[1])
        z = Float(array[2])
        if let order {
            self.order = order
        }
        return self
    }

    @discardableResult
    public func toArray(_ array: inout [Float], _ offset: Int = 0) -> [Float] {
        if array.count < offset + 3 {
            array.append(contentsOf: Array(repeating: 0, count: offset + 3 - array.count))
        }
        array[offset] = x
        array[offset + 1] = y
        array[offset + 2] = z
        return array
    }

    public func toArray() -> [Float] {
        [x, y, z]
    }

    public func makeIterator() -> IndexingIterator<[Float]> {
        [x, y, z].makeIterator()
    }
}
