import CoreGraphics
import Foundation
import simd

/// A 4x4 matrix.
///
/// Arguments to the initializer and `set` are in row-major order, while `elements` is stored in column-major order. The matrix uses the same 64-byte, 16-byte-aligned layout as `simd_float4x4`.
///
/// ```js
/// const m = new THREE.Matrix4();
/// m.set( 11, 12, 13, 14,
///        21, 22, 23, 24,
///        31, 32, 33, 34,
///        41, 42, 43, 44 );
/// const elements = m.elements;
/// ```
///
/// ```swift
/// var m = Matrix4()
/// m.set(11, 12, 13, 14,
///       21, 22, 23, 24,
///       31, 32, 33, 34,
///       41, 42, 43, 44)
/// let elements = m.elements
/// ```
public struct Matrix4: Sendable, Equatable, Hashable {
    /// The type flag corresponding to Three.js `isMatrix4`.
    public var isMatrix4: Bool { true }

    @usableFromInline internal var storage: simd_float4x4

    /// The column-major matrix elements.
    @inlinable
    public var elements: [Float] {
        get {
            let columns = storage.columns
            return [
                columns.0.x, columns.0.y, columns.0.z, columns.0.w,
                columns.1.x, columns.1.y, columns.1.z, columns.1.w,
                columns.2.x, columns.2.y, columns.2.z, columns.2.w,
                columns.3.x, columns.3.y, columns.3.z, columns.3.w,
            ]
        }
        set {
            storage = simd_float4x4(
                columns: (
                    SIMD4<Float>(newValue[0], newValue[1], newValue[2], newValue[3]),
                    SIMD4<Float>(newValue[4], newValue[5], newValue[6], newValue[7]),
                    SIMD4<Float>(newValue[8], newValue[9], newValue[10], newValue[11]),
                    SIMD4<Float>(newValue[12], newValue[13], newValue[14], newValue[15]),
                )
            )
        }
    }

    @inlinable
    public init() {
        storage = matrix_identity_float4x4
    }

    public init(
        _ n11: Float,
        _ n12: Float,
        _ n13: Float,
        _ n14: Float,
        _ n21: Float,
        _ n22: Float,
        _ n23: Float,
        _ n24: Float,
        _ n31: Float,
        _ n32: Float,
        _ n33: Float,
        _ n34: Float,
        _ n41: Float,
        _ n42: Float,
        _ n43: Float,
        _ n44: Float,
    ) {
        storage = matrix_identity_float4x4
        set(
            n11,
            n12,
            n13,
            n14,
            n21,
            n22,
            n23,
            n24,
            n31,
            n32,
            n33,
            n34,
            n41,
            n42,
            n43,
            n44,
        )
    }

    /// Sets the matrix elements, given in row-major order.
    @discardableResult
    public mutating func set(
        _ n11: Float,
        _ n12: Float,
        _ n13: Float,
        _ n14: Float,
        _ n21: Float,
        _ n22: Float,
        _ n23: Float,
        _ n24: Float,
        _ n31: Float,
        _ n32: Float,
        _ n33: Float,
        _ n34: Float,
        _ n41: Float,
        _ n42: Float,
        _ n43: Float,
        _ n44: Float,
    ) -> Self {
        storage = simd_float4x4(
            columns: (
                SIMD4<Float>(n11, n21, n31, n41),
                SIMD4<Float>(n12, n22, n32, n42),
                SIMD4<Float>(n13, n23, n33, n43),
                SIMD4<Float>(n14, n24, n34, n44),
            )
        )
        return self
    }

    @inlinable
    @discardableResult
    public mutating func identity() -> Self {
        storage = matrix_identity_float4x4
        return self
    }

    @inlinable
    public func clone() -> Matrix4 {
        var result = Matrix4()
        result.storage = storage
        return result
    }

    @inlinable
    @discardableResult
    public mutating func copy(_ m: Matrix4) -> Self {
        storage = m.storage
        return self
    }

    @inlinable
    @discardableResult
    public mutating func copyPosition(_ m: Matrix4) -> Self {
        storage.columns.3.x = m.storage.columns.3.x
        storage.columns.3.y = m.storage.columns.3.y
        storage.columns.3.z = m.storage.columns.3.z
        return self
    }

    @discardableResult
    public mutating func setFromMatrix3(_ m: Matrix3) -> Self {
        let me = m.elements
        return set(
            me[0],
            me[3],
            me[6],
            0,
            me[1],
            me[4],
            me[7],
            0,
            me[2],
            me[5],
            me[8],
            0,
            0,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func extractBasis(_ xAxis: inout Vector3, _ yAxis: inout Vector3, _ zAxis: inout Vector3) -> Self {
        if determinantAffine() == 0 {
            xAxis.set(1, 0, 0)
            yAxis.set(0, 1, 0)
            zAxis.set(0, 0, 1)
            return self
        }
        xAxis.setFromMatrixColumn(self, 0)
        yAxis.setFromMatrixColumn(self, 1)
        zAxis.setFromMatrixColumn(self, 2)
        return self
    }

    @discardableResult
    public mutating func makeBasis(_ xAxis: Vector3, _ yAxis: Vector3, _ zAxis: Vector3) -> Self {
        set(
            xAxis.x,
            yAxis.x,
            zAxis.x,
            0,
            xAxis.y,
            yAxis.y,
            zAxis.y,
            0,
            xAxis.z,
            yAxis.z,
            zAxis.z,
            0,
            0,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func extractRotation(_ m: Matrix4) -> Self {
        if m.determinantAffine() == 0 {
            return identity()
        }

        var te = elements
        let me = m.elements

        var v = Vector3()
        let scaleX = 1 / v.setFromMatrixColumn(m, 0).length()
        let scaleY = 1 / v.setFromMatrixColumn(m, 1).length()
        let scaleZ = 1 / v.setFromMatrixColumn(m, 2).length()

        te[0] = me[0] * scaleX
        te[1] = me[1] * scaleX
        te[2] = me[2] * scaleX
        te[3] = 0

        te[4] = me[4] * scaleY
        te[5] = me[5] * scaleY
        te[6] = me[6] * scaleY
        te[7] = 0

        te[8] = me[8] * scaleZ
        te[9] = me[9] * scaleZ
        te[10] = me[10] * scaleZ
        te[11] = 0

        te[12] = 0
        te[13] = 0
        te[14] = 0
        te[15] = 1

        elements = te
        return self
    }

    @discardableResult
    public mutating func makeRotationFromEuler(_ euler: Euler) -> Self {
        var te = [Float](repeating: 0, count: 16)

        let x = euler.x
        let y = euler.y
        let z = euler.z
        let a = Foundation.cos(x)
        let b = Foundation.sin(x)
        let c = Foundation.cos(y)
        let d = Foundation.sin(y)
        let e = Foundation.cos(z)
        let f = Foundation.sin(z)

        switch euler.order {
        case .xyz:
            let ae = a * e
            let af = a * f
            let be = b * e
            let bf = b * f

            te[0] = c * e
            te[4] = -c * f
            te[8] = d

            te[1] = af + be * d
            te[5] = ae - bf * d
            te[9] = -b * c

            te[2] = bf - ae * d
            te[6] = be + af * d
            te[10] = a * c

        case .yxz:
            let ce = c * e
            let cf = c * f
            let de = d * e
            let df = d * f

            te[0] = ce + df * b
            te[4] = de * b - cf
            te[8] = a * d

            te[1] = a * f
            te[5] = a * e
            te[9] = -b

            te[2] = cf * b - de
            te[6] = df + ce * b
            te[10] = a * c

        case .zxy:
            let ce = c * e
            let cf = c * f
            let de = d * e
            let df = d * f

            te[0] = ce - df * b
            te[4] = -a * f
            te[8] = de + cf * b

            te[1] = cf + de * b
            te[5] = a * e
            te[9] = df - ce * b

            te[2] = -a * d
            te[6] = b
            te[10] = a * c

        case .zyx:
            let ae = a * e
            let af = a * f
            let be = b * e
            let bf = b * f

            te[0] = c * e
            te[4] = be * d - af
            te[8] = ae * d + bf

            te[1] = c * f
            te[5] = bf * d + ae
            te[9] = af * d - be

            te[2] = -d
            te[6] = b * c
            te[10] = a * c

        case .yzx:
            let ac = a * c
            let ad = a * d
            let bc = b * c
            let bd = b * d

            te[0] = c * e
            te[4] = bd - ac * f
            te[8] = bc * f + ad

            te[1] = f
            te[5] = a * e
            te[9] = -b * e

            te[2] = -d * e
            te[6] = ad * f + bc
            te[10] = ac - bd * f

        case .xzy:
            let ac = a * c
            let ad = a * d
            let bc = b * c
            let bd = b * d

            te[0] = c * e
            te[4] = -f
            te[8] = d * e

            te[1] = ac * f + bd
            te[5] = a * e
            te[9] = ad * f - bc

            te[2] = bc * f - ad
            te[6] = b * e
            te[10] = bd * f + ac
        }

        te[3] = 0
        te[7] = 0
        te[11] = 0

        te[12] = 0
        te[13] = 0
        te[14] = 0
        te[15] = 1

        elements = te
        return self
    }

    @discardableResult
    public mutating func makeRotationFromQuaternion(_ q: Quaternion) -> Self {
        compose(Vector3(0, 0, 0), q, Vector3(1, 1, 1))
    }

    @discardableResult
    public mutating func lookAt(_ eye: Vector3, _ target: Vector3, _ up: Vector3) -> Self {
        var te = elements

        var z = Vector3()
        z.subVectors(eye, target)

        if z.lengthSq() == 0 {
            z.z = 1
        }

        z.normalize()
        var x = Vector3()
        x.crossVectors(up, z)

        if x.lengthSq() == 0 {
            if Swift.abs(up.z) == 1 {
                z.x += 0.0001
            } else {
                z.z += 0.0001
            }

            z.normalize()
            x.crossVectors(up, z)
        }

        x.normalize()
        var y = Vector3()
        y.crossVectors(z, x)

        te[0] = x.x
        te[4] = y.x
        te[8] = z.x
        te[1] = x.y
        te[5] = y.y
        te[9] = z.y
        te[2] = x.z
        te[6] = y.z
        te[10] = z.z

        elements = te
        return self
    }

    @discardableResult
    public mutating func multiply(_ m: Matrix4) -> Self {
        let a = self
        return multiplyMatrices(a, m)
    }

    @discardableResult
    public mutating func premultiply(_ m: Matrix4) -> Self {
        let b = self
        return multiplyMatrices(m, b)
    }

    @inlinable
    @discardableResult
    public mutating func multiplyMatrices(_ a: Matrix4, _ b: Matrix4) -> Self {
        storage = simd_mul(a.storage, b.storage)
        return self
    }

    @discardableResult
    public mutating func multiplyScalar(_ s: Float) -> Self {
        elements = elements.map { $0 * s }
        return self
    }

    public func determinant() -> Float {
        let te = elements

        let n11 = te[0]
        let n12 = te[4]
        let n13 = te[8]
        let n14 = te[12]
        let n21 = te[1]
        let n22 = te[5]
        let n23 = te[9]
        let n24 = te[13]
        let n31 = te[2]
        let n32 = te[6]
        let n33 = te[10]
        let n34 = te[14]
        let n41 = te[3]
        let n42 = te[7]
        let n43 = te[11]
        let n44 = te[15]

        let t11 = n23 * n34 - n24 * n33
        let t12 = n22 * n34 - n24 * n32
        let t13 = n22 * n33 - n23 * n32

        let t21 = n21 * n34 - n24 * n31
        let t22 = n21 * n33 - n23 * n31
        let t23 = n21 * n32 - n22 * n31

        return n11 * (n42 * t11 - n43 * t12 + n44 * t13)
            - n12 * (n41 * t11 - n43 * t21 + n44 * t22)
            + n13 * (n41 * t12 - n42 * t21 + n44 * t23)
            - n14 * (n41 * t13 - n42 * t22 + n43 * t23)
    }

    public func determinantAffine() -> Float {
        let te = elements

        let n11 = te[0]
        let n12 = te[4]
        let n13 = te[8]
        let n21 = te[1]
        let n22 = te[5]
        let n23 = te[9]
        let n31 = te[2]
        let n32 = te[6]
        let n33 = te[10]

        return n11 * (n22 * n33 - n23 * n32)
            - n12 * (n21 * n33 - n23 * n31)
            + n13 * (n21 * n32 - n22 * n31)
    }

    @discardableResult
    public mutating func transpose() -> Self {
        var te = elements
        te.swapAt(1, 4)
        te.swapAt(2, 8)
        te.swapAt(6, 9)

        te.swapAt(3, 12)
        te.swapAt(7, 13)
        te.swapAt(11, 14)
        elements = te
        return self
    }

    @inlinable
    @discardableResult
    public mutating func setPosition(_ x: Float, _ y: Float, _ z: Float) -> Self {
        storage.columns.3.x = x
        storage.columns.3.y = y
        storage.columns.3.z = z
        return self
    }

    @discardableResult
    public mutating func setPosition(_ v: Vector3) -> Self {
        setPosition(v.x, v.y, v.z)
    }

    @discardableResult
    public mutating func invert() -> Self {
        let te = elements

        let n11 = te[0]
        let n21 = te[1]
        let n31 = te[2]
        let n41 = te[3]
        let n12 = te[4]
        let n22 = te[5]
        let n32 = te[6]
        let n42 = te[7]
        let n13 = te[8]
        let n23 = te[9]
        let n33 = te[10]
        let n43 = te[11]
        let n14 = te[12]
        let n24 = te[13]
        let n34 = te[14]
        let n44 = te[15]

        let t1 = n11 * n22 - n21 * n12
        let t2 = n11 * n32 - n31 * n12
        let t3 = n11 * n42 - n41 * n12
        let t4 = n21 * n32 - n31 * n22
        let t5 = n21 * n42 - n41 * n22
        let t6 = n31 * n42 - n41 * n32
        let t7 = n13 * n24 - n23 * n14
        let t8 = n13 * n34 - n33 * n14
        let t9 = n13 * n44 - n43 * n14
        let t10 = n23 * n34 - n33 * n24
        let t11 = n23 * n44 - n43 * n24
        let t12 = n33 * n44 - n43 * n34

        let det = t1 * t12 - t2 * t11 + t3 * t10 + t4 * t9 - t5 * t8 + t6 * t7

        if det == 0 {
            return set(
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
            )
        }

        let detInv = 1 / det

        elements = [
            (n22 * t12 - n32 * t11 + n42 * t10) * detInv,
            (n31 * t11 - n21 * t12 - n41 * t10) * detInv,
            (n24 * t6 - n34 * t5 + n44 * t4) * detInv,
            (n33 * t5 - n23 * t6 - n43 * t4) * detInv,

            (n32 * t9 - n12 * t12 - n42 * t8) * detInv,
            (n11 * t12 - n31 * t9 + n41 * t8) * detInv,
            (n34 * t3 - n14 * t6 - n44 * t2) * detInv,
            (n13 * t6 - n33 * t3 + n43 * t2) * detInv,

            (n12 * t11 - n22 * t9 + n42 * t7) * detInv,
            (n21 * t9 - n11 * t11 - n41 * t7) * detInv,
            (n14 * t5 - n24 * t3 + n44 * t1) * detInv,
            (n23 * t3 - n13 * t5 - n43 * t1) * detInv,

            (n22 * t8 - n12 * t10 - n32 * t7) * detInv,
            (n11 * t10 - n21 * t8 + n31 * t7) * detInv,
            (n24 * t2 - n14 * t4 - n34 * t1) * detInv,
            (n13 * t4 - n23 * t2 + n33 * t1) * detInv,
        ]
        return self
    }

    @discardableResult
    public mutating func scale(_ v: Vector3) -> Self {
        var te = elements
        let x = v.x
        let y = v.y
        let z = v.z

        te[0] *= x
        te[4] *= y
        te[8] *= z
        te[1] *= x
        te[5] *= y
        te[9] *= z
        te[2] *= x
        te[6] *= y
        te[10] *= z
        te[3] *= x
        te[7] *= y
        te[11] *= z

        elements = te
        return self
    }

    public func getMaxScaleOnAxis() -> Float {
        let te = elements

        let scaleXSq = te[0] * te[0] + te[1] * te[1] + te[2] * te[2]
        let scaleYSq = te[4] * te[4] + te[5] * te[5] + te[6] * te[6]
        let scaleZSq = te[8] * te[8] + te[9] * te[9] + te[10] * te[10]

        return Swift.max(scaleXSq, scaleYSq, scaleZSq).squareRoot()
    }

    @discardableResult
    public mutating func makeTranslation(_ x: Float, _ y: Float, _ z: Float) -> Self {
        set(
            1,
            0,
            0,
            x,
            0,
            1,
            0,
            y,
            0,
            0,
            1,
            z,
            0,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func makeTranslation(_ v: Vector3) -> Self {
        makeTranslation(v.x, v.y, v.z)
    }

    @discardableResult
    public mutating func makeRotationX(_ theta: Float) -> Self {
        let c = Foundation.cos(theta)
        let s = Foundation.sin(theta)

        return set(
            1,
            0,
            0,
            0,
            0,
            c,
            -s,
            0,
            0,
            s,
            c,
            0,
            0,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func makeRotationY(_ theta: Float) -> Self {
        let c = Foundation.cos(theta)
        let s = Foundation.sin(theta)

        return set(
            c,
            0,
            s,
            0,
            0,
            1,
            0,
            0,
            -s,
            0,
            c,
            0,
            0,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func makeRotationZ(_ theta: Float) -> Self {
        let c = Foundation.cos(theta)
        let s = Foundation.sin(theta)

        return set(
            c,
            -s,
            0,
            0,
            s,
            c,
            0,
            0,
            0,
            0,
            1,
            0,
            0,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func makeRotationAxis(_ axis: Vector3, _ angle: Float) -> Self {
        let c = Foundation.cos(angle)
        let s = Foundation.sin(angle)
        let t = 1 - c
        let x = axis.x
        let y = axis.y
        let z = axis.z
        let tx = t * x
        let ty = t * y

        return set(
            tx * x + c,
            tx * y - s * z,
            tx * z + s * y,
            0,
            tx * y + s * z,
            ty * y + c,
            ty * z - s * x,
            0,
            tx * z - s * y,
            ty * z + s * x,
            t * z * z + c,
            0,
            0,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func makeScale(_ x: Float, _ y: Float, _ z: Float) -> Self {
        set(
            x,
            0,
            0,
            0,
            0,
            y,
            0,
            0,
            0,
            0,
            z,
            0,
            0,
            0,
            0,
            1,
        )
    }

    @discardableResult
    public mutating func makeShear(
        _ xy: Float,
        _ xz: Float,
        _ yx: Float,
        _ yz: Float,
        _ zx: Float,
        _ zy: Float,
    ) -> Self {
        set(
            1,
            yx,
            zx,
            0,
            xy,
            1,
            zy,
            0,
            xz,
            yz,
            1,
            0,
            0,
            0,
            0,
            1,
        )
    }

    @inlinable
    @discardableResult
    public mutating func compose(_ position: Vector3, _ quaternion: Quaternion, _ scale: Vector3) -> Self {
        let x = quaternion.x
        let y = quaternion.y
        let z = quaternion.z
        let w = quaternion.w
        let x2 = x + x
        let y2 = y + y
        let z2 = z + z
        let xx = x * x2
        let xy = x * y2
        let xz = x * z2
        let yy = y * y2
        let yz = y * z2
        let zz = z * z2
        let wx = w * x2
        let wy = w * y2
        let wz = w * z2
        let sx = scale.x
        let sy = scale.y
        let sz = scale.z
        storage = simd_float4x4(
            columns: (
                SIMD4<Float>((1 - (yy + zz)) * sx, (xy + wz) * sx, (xz - wy) * sx, 0),
                SIMD4<Float>((xy - wz) * sy, (1 - (xx + zz)) * sy, (yz + wx) * sy, 0),
                SIMD4<Float>((xz + wy) * sz, (yz - wx) * sz, (1 - (xx + yy)) * sz, 0),
                SIMD4<Float>(position.x, position.y, position.z, 1),
            )
        )
        return self
    }

    @discardableResult
    public mutating func decompose(
        _ position: inout Vector3,
        _ quaternion: inout Quaternion,
        _ scale: inout Vector3,
    ) -> Self {
        let te = elements

        position.x = te[12]
        position.y = te[13]
        position.z = te[14]

        let det = determinantAffine()

        if det == 0 {
            scale.set(1, 1, 1)
            quaternion.identity()
            return self
        }

        var v = Vector3()
        var sx = v.set(te[0], te[1], te[2]).length()
        let sy = v.set(te[4], te[5], te[6]).length()
        let sz = v.set(te[8], te[9], te[10]).length()

        if det < 0 { sx = -sx }

        var m1 = self

        let invSX = 1 / sx
        let invSY = 1 / sy
        let invSZ = 1 / sz

        var m1e = m1.elements
        m1e[0] *= invSX
        m1e[1] *= invSX
        m1e[2] *= invSX

        m1e[4] *= invSY
        m1e[5] *= invSY
        m1e[6] *= invSY

        m1e[8] *= invSZ
        m1e[9] *= invSZ
        m1e[10] *= invSZ
        m1.elements = m1e

        quaternion.setFromRotationMatrix(m1)

        scale.x = sx
        scale.y = sy
        scale.z = sz

        return self
    }

    @inlinable
    @discardableResult
    public mutating func makePerspective(
        _ left: Float,
        _ right: Float,
        _ top: Float,
        _ bottom: Float,
        _ near: Float,
        _ far: Float,
        _ coordinateSystem: CoordinateSystem = CoordinateSystem.standard,
        _ reversedDepth: Bool = false,
    ) -> Self {
        let x = 2 * near / (right - left)
        let y = 2 * near / (top - bottom)

        let a = (right + left) / (right - left)
        let b = (top + bottom) / (top - bottom)

        let c: Float
        let d: Float

        if reversedDepth {
            c = near / (far - near)
            d = (far * near) / (far - near)
        } else {
            switch coordinateSystem {
            case .standard:
                c = -(far + near) / (far - near)
                d = (-2 * far * near) / (far - near)
            case .metal:
                c = -far / (far - near)
                d = (-far * near) / (far - near)
            }
        }

        storage = simd_float4x4(
            columns: (
                SIMD4<Float>(x, 0, 0, 0),
                SIMD4<Float>(0, y, 0, 0),
                SIMD4<Float>(a, b, c, -1),
                SIMD4<Float>(0, 0, d, 0),
            )
        )
        return self
    }

    @inlinable
    @discardableResult
    public mutating func makeOrthographic(
        _ left: Float,
        _ right: Float,
        _ top: Float,
        _ bottom: Float,
        _ near: Float,
        _ far: Float,
        _ coordinateSystem: CoordinateSystem = CoordinateSystem.standard,
        _ reversedDepth: Bool = false,
    ) -> Self {
        let x = 2 / (right - left)
        let y = 2 / (top - bottom)

        let a = -(right + left) / (right - left)
        let b = -(top + bottom) / (top - bottom)

        let c: Float
        let d: Float

        if reversedDepth {
            c = 1 / (far - near)
            d = far / (far - near)
        } else {
            switch coordinateSystem {
            case .standard:
                c = -2 / (far - near)
                d = -(far + near) / (far - near)
            case .metal:
                c = -1 / (far - near)
                d = -near / (far - near)
            }
        }

        storage = simd_float4x4(
            columns: (
                SIMD4<Float>(x, 0, 0, 0),
                SIMD4<Float>(0, y, 0, 0),
                SIMD4<Float>(0, 0, c, 0),
                SIMD4<Float>(a, b, d, 1),
            )
        )
        return self
    }

    public func equals(_ matrix: Matrix4) -> Bool {
        elements == matrix.elements
    }

    @discardableResult
    public mutating func fromArray(_ array: [Float], _ offset: Int = 0) -> Self {
        var te = elements
        for i in 0..<16 {
            te[i] = array[i + offset]
        }
        elements = te
        return self
    }

    @discardableResult
    public func toArray(_ array: inout [Float], _ offset: Int = 0) -> [Float] {
        let te = elements
        array.ensureSize(offset + 16)
        for i in 0..<16 {
            array[offset + i] = te[i]
        }
        return array
    }

    public func toArray() -> [Float] {
        var array: [Float] = []
        return toArray(&array)
    }

    public static func == (lhs: Matrix4, rhs: Matrix4) -> Bool {
        lhs.elements == rhs.elements
    }

    public func hash(into hasher: inout Hasher) {
        for element in elements {
            hasher.combine(element)
        }
    }
}
