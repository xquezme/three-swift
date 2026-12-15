import Foundation

/// Class representing a 3D vector.
///
/// ```js
/// const a = new THREE.Vector3( 0, 1, 0 );
/// const b = new THREE.Vector3();
/// const d = a.distanceTo( b );
/// ```
///
/// ```swift
/// var a = Vector3(0, 1, 0)
/// let b = Vector3()
/// let d = a.distanceTo(b)
/// ```
public struct Vector3: Sendable, Equatable, Hashable, Sequence {
    private var storage: SIMD3<Float>

    /// The x value of this vector.
    public var x: Float {
        get { storage.x }
        set { storage.x = newValue }
    }

    /// The y value of this vector.
    public var y: Float {
        get { storage.y }
        set { storage.y = newValue }
    }

    /// The z value of this vector.
    public var z: Float {
        get { storage.z }
        set { storage.z = newValue }
    }

    /// The type flag corresponding to Three.js `isVector3`.
    public var isVector3: Bool { true }

    public init(_ x: Float = 0, _ y: Float = 0, _ z: Float = 0) {
        storage = SIMD3<Float>(x, y, z)
    }

    @discardableResult
    public mutating func set(_ x: Float, _ y: Float, _ z: Float) -> Self {
        storage = SIMD3<Float>(x, y, z)
        return self
    }

    @discardableResult
    public mutating func set(_ x: Float, _ y: Float) -> Self {
        storage.x = x
        storage.y = y
        return self
    }

    @discardableResult
    public mutating func setScalar(_ scalar: Float) -> Self {
        storage = SIMD3<Float>(repeating: scalar)
        return self
    }

    @discardableResult
    public mutating func setX(_ x: Float) -> Self {
        storage.x = x
        return self
    }

    @discardableResult
    public mutating func setY(_ y: Float) -> Self {
        storage.y = y
        return self
    }

    @discardableResult
    public mutating func setZ(_ z: Float) -> Self {
        storage.z = z
        return self
    }

    @discardableResult
    public mutating func setComponent(_ index: Int, _ value: Float) throws -> Self {
        switch index {
        case 0: storage.x = value
        case 1: storage.y = value
        case 2: storage.z = value
        default: throw ComponentIndexError(typeName: "Vector3", index: index)
        }
        return self
    }

    public func getComponent(_ index: Int) throws -> Float {
        switch index {
        case 0: return storage.x
        case 1: return storage.y
        case 2: return storage.z
        default: throw ComponentIndexError(typeName: "Vector3", index: index)
        }
    }

    public func clone() -> Vector3 {
        Vector3(storage.x, storage.y, storage.z)
    }

    @discardableResult
    public mutating func copy(_ v: Vector3) -> Self {
        storage = v.storage
        return self
    }

    @discardableResult
    public mutating func add(_ v: Vector3) -> Self {
        storage += v.storage
        return self
    }

    @discardableResult
    public mutating func addScalar(_ s: Float) -> Self {
        storage += SIMD3<Float>(repeating: s)
        return self
    }

    @discardableResult
    public mutating func addVectors(_ a: Vector3, _ b: Vector3) -> Self {
        storage = a.storage + b.storage
        return self
    }

    @discardableResult
    public mutating func addScaledVector(_ v: Vector3, _ s: Float) -> Self {
        storage += v.storage * s
        return self
    }

    @discardableResult
    public mutating func addScaledVector(_ v: Vector4, _ s: Float) -> Self {
        storage.x += v.x * s
        storage.y += v.y * s
        storage.z += v.z * s
        return self
    }

    @discardableResult
    public mutating func sub(_ v: Vector3) -> Self {
        storage -= v.storage
        return self
    }

    @discardableResult
    public mutating func subScalar(_ s: Float) -> Self {
        storage -= SIMD3<Float>(repeating: s)
        return self
    }

    @discardableResult
    public mutating func subVectors(_ a: Vector3, _ b: Vector3) -> Self {
        storage = a.storage - b.storage
        return self
    }

    @discardableResult
    public mutating func multiply(_ v: Vector3) -> Self {
        storage *= v.storage
        return self
    }

    @discardableResult
    public mutating func multiplyScalar(_ scalar: Float) -> Self {
        storage *= scalar
        return self
    }

    @discardableResult
    public mutating func multiplyVectors(_ a: Vector3, _ b: Vector3) -> Self {
        storage = a.storage * b.storage
        return self
    }

    @discardableResult
    public mutating func applyEuler(_ euler: Euler) -> Self {
        var q = Quaternion()
        q.setFromEuler(euler)
        return applyQuaternion(q)
    }

    @discardableResult
    public mutating func applyAxisAngle(_ axis: Vector3, _ angle: Float) -> Self {
        var q = Quaternion()
        q.setFromAxisAngle(axis, angle)
        return applyQuaternion(q)
    }

    @discardableResult
    public mutating func applyMatrix3(_ m: Matrix3) -> Self {
        let x = storage.x, y = storage.y, z = storage.z
        let e = m.elements

        storage.x = e[0] * x + e[3] * y + e[6] * z
        storage.y = e[1] * x + e[4] * y + e[7] * z
        storage.z = e[2] * x + e[5] * y + e[8] * z
        return self
    }

    @discardableResult
    public mutating func applyNormalMatrix(_ m: Matrix3) -> Self {
        applyMatrix3(m)
        return normalize()
    }

    @discardableResult
    public mutating func applyMatrix4(_ m: Matrix4) -> Self {
        let x = storage.x, y = storage.y, z = storage.z
        let e = m.elements

        let w = 1 / (e[3] * x + e[7] * y + e[11] * z + e[15])

        storage.x = (e[0] * x + e[4] * y + e[8] * z + e[12]) * w
        storage.y = (e[1] * x + e[5] * y + e[9] * z + e[13]) * w
        storage.z = (e[2] * x + e[6] * y + e[10] * z + e[14]) * w
        return self
    }

    @discardableResult
    public mutating func applyQuaternion(_ q: Quaternion) -> Self {
        let vx = storage.x, vy = storage.y, vz = storage.z
        let qx = q.x, qy = q.y, qz = q.z, qw = q.w

        let tx = 2 * (qy * vz - qz * vy)
        let ty = 2 * (qz * vx - qx * vz)
        let tz = 2 * (qx * vy - qy * vx)

        storage.x = vx + qw * tx + qy * tz - qz * ty
        storage.y = vy + qw * ty + qz * tx - qx * tz
        storage.z = vz + qw * tz + qx * ty - qy * tx
        return self
    }

    @discardableResult
    public mutating func project(_ camera: any CameraMatrixSource) -> Self {
        applyMatrix4(camera.matrixWorldInverse)
        return applyMatrix4(camera.projectionMatrix)
    }

    @discardableResult
    public mutating func unproject(_ camera: any CameraMatrixSource) -> Self {
        applyMatrix4(camera.projectionMatrixInverse)
        return applyMatrix4(camera.matrixWorld)
    }

    @discardableResult
    public mutating func transformDirection(_ m: Matrix4) -> Self {
        let x = storage.x, y = storage.y, z = storage.z
        let e = m.elements

        storage.x = e[0] * x + e[4] * y + e[8] * z
        storage.y = e[1] * x + e[5] * y + e[9] * z
        storage.z = e[2] * x + e[6] * y + e[10] * z
        return normalize()
    }

    @discardableResult
    public mutating func divide(_ v: Vector3) -> Self {
        storage /= v.storage
        return self
    }

    @discardableResult
    public mutating func divideScalar(_ scalar: Float) -> Self {
        multiplyScalar(1 / scalar)
    }

    @discardableResult
    public mutating func min(_ v: Vector3) -> Self {
        storage = SIMD3<Float>(Swift.min(storage.x, v.x), Swift.min(storage.y, v.y), Swift.min(storage.z, v.z))
        return self
    }

    @discardableResult
    public mutating func max(_ v: Vector3) -> Self {
        storage = SIMD3<Float>(Swift.max(storage.x, v.x), Swift.max(storage.y, v.y), Swift.max(storage.z, v.z))
        return self
    }

    @discardableResult
    public mutating func clamp(_ min: Vector3, _ max: Vector3) -> Self {
        storage.x = MathUtils.clamp(storage.x, min.x, max.x)
        storage.y = MathUtils.clamp(storage.y, min.y, max.y)
        storage.z = MathUtils.clamp(storage.z, min.z, max.z)
        return self
    }

    @discardableResult
    public mutating func clampScalar(_ minVal: Float, _ maxVal: Float) -> Self {
        storage.x = MathUtils.clamp(storage.x, minVal, maxVal)
        storage.y = MathUtils.clamp(storage.y, minVal, maxVal)
        storage.z = MathUtils.clamp(storage.z, minVal, maxVal)
        return self
    }

    @discardableResult
    public mutating func clampLength(_ min: Float, _ max: Float) -> Self {
        let length = self.length()
        let divisor = (length == 0 || length.isNaN) ? 1 : length
        divideScalar(divisor)
        return multiplyScalar(MathUtils.clamp(length, min, max))
    }

    @discardableResult
    public mutating func floor() -> Self {
        storage = SIMD3<Float>(storage.x.rounded(.down), storage.y.rounded(.down), storage.z.rounded(.down))
        return self
    }

    @discardableResult
    public mutating func ceil() -> Self {
        storage = SIMD3<Float>(storage.x.rounded(.up), storage.y.rounded(.up), storage.z.rounded(.up))
        return self
    }

    @discardableResult
    public mutating func round() -> Self {
        storage = SIMD3<Float>(jsRound(storage.x), jsRound(storage.y), jsRound(storage.z))
        return self
    }

    @discardableResult
    public mutating func roundToZero() -> Self {
        storage = SIMD3<Float>(storage.x.rounded(.towardZero), storage.y.rounded(.towardZero), storage.z.rounded(.towardZero))
        return self
    }

    @discardableResult
    public mutating func negate() -> Self {
        storage = -storage
        return self
    }

    public func dot(_ v: Vector3) -> Float {
        storage.x * v.x + storage.y * v.y + storage.z * v.z
    }

    public func lengthSq() -> Float {
        storage.x * storage.x + storage.y * storage.y + storage.z * storage.z
    }

    public func length() -> Float {
        lengthSq().squareRoot()
    }

    public func manhattanLength() -> Float {
        abs(storage.x) + abs(storage.y) + abs(storage.z)
    }

    @discardableResult
    public mutating func normalize() -> Self {
        let length = self.length()
        return divideScalar((length == 0 || length.isNaN) ? 1 : length)
    }

    @discardableResult
    public mutating func setLength(_ length: Float = .nan) -> Self {
        normalize()
        return multiplyScalar(length)
    }

    @discardableResult
    public mutating func lerp(_ v: Vector3, _ alpha: Float) -> Self {
        storage.x += (v.x - storage.x) * alpha
        storage.y += (v.y - storage.y) * alpha
        storage.z += (v.z - storage.z) * alpha
        return self
    }

    @discardableResult
    public mutating func lerpVectors(_ v1: Vector3, _ v2: Vector3, _ alpha: Float) -> Self {
        storage.x = v1.x + (v2.x - v1.x) * alpha
        storage.y = v1.y + (v2.y - v1.y) * alpha
        storage.z = v1.z + (v2.z - v1.z) * alpha
        return self
    }

    @discardableResult
    public mutating func cross(_ v: Vector3) -> Self {
        let ax = x, ay = y, az = z
        let bx = v.x, by = v.y, bz = v.z

        storage.x = ay * bz - az * by
        storage.y = az * bx - ax * bz
        storage.z = ax * by - ay * bx
        return self
    }

    @discardableResult
    public mutating func crossVectors(_ a: Vector3, _ b: Vector3) -> Self {
        let ax = a.x, ay = a.y, az = a.z
        let bx = b.x, by = b.y, bz = b.z

        storage.x = ay * bz - az * by
        storage.y = az * bx - ax * bz
        storage.z = ax * by - ay * bx
        return self
    }

    @discardableResult
    public mutating func projectOnVector(_ v: Vector3) -> Self {
        let denominator = v.lengthSq()
        if denominator == 0 { return set(0, 0, 0) }

        let scalar = v.dot(self) / denominator
        copy(v)
        return multiplyScalar(scalar)
    }

    @discardableResult
    public mutating func projectOnPlane(_ planeNormal: Vector3) -> Self {
        var projected = self
        projected.projectOnVector(planeNormal)
        return sub(projected)
    }

    @discardableResult
    public mutating func reflect(_ normal: Vector3) -> Self {
        var temp = normal
        temp.multiplyScalar(2 * dot(normal))
        return sub(temp)
    }

    public func angleTo(_ v: Vector3) -> Float {
        let denominator = (lengthSq() * v.lengthSq()).squareRoot()
        if denominator == 0 { return .pi / 2 }
        let theta = dot(v) / denominator
        return acos(MathUtils.clamp(theta, -1, 1))
    }

    public func distanceTo(_ v: Vector3) -> Float {
        distanceToSquared(v).squareRoot()
    }

    public func distanceToSquared(_ v: Vector3) -> Float {
        let dx = storage.x - v.x, dy = storage.y - v.y, dz = storage.z - v.z
        return dx * dx + dy * dy + dz * dz
    }

    public func manhattanDistanceTo(_ v: Vector3) -> Float {
        abs(storage.x - v.x) + abs(storage.y - v.y) + abs(storage.z - v.z)
    }

    @discardableResult
    public mutating func setFromSpherical(_ s: Spherical) -> Self {
        setFromSphericalCoords(s.radius, s.phi, s.theta)
    }

    @discardableResult
    public mutating func setFromSphericalCoords(_ radius: Float, _ phi: Float, _ theta: Float) -> Self {
        let sinPhiRadius = sin(phi) * radius
        storage.x = sinPhiRadius * sin(theta)
        storage.y = cos(phi) * radius
        storage.z = sinPhiRadius * cos(theta)
        return self
    }

    @discardableResult
    public mutating func setFromCylindrical(_ c: Cylindrical) -> Self {
        setFromCylindricalCoords(c.radius, c.theta, c.y)
    }

    @discardableResult
    public mutating func setFromCylindricalCoords(_ radius: Float, _ theta: Float, _ y: Float) -> Self {
        storage.x = radius * sin(theta)
        storage.y = y
        storage.z = radius * cos(theta)
        return self
    }

    @discardableResult
    public mutating func setFromMatrixPosition(_ m: Matrix4) -> Self {
        let e = m.elements
        storage.x = e[12]
        storage.y = e[13]
        storage.z = e[14]
        return self
    }

    @discardableResult
    public mutating func setFromMatrixScale(_ m: Matrix4) -> Self {
        var v = Vector3()
        let sx = v.setFromMatrixColumn(m, 0).length()
        let sy = v.setFromMatrixColumn(m, 1).length()
        let sz = v.setFromMatrixColumn(m, 2).length()
        return set(sx, sy, sz)
    }

    @discardableResult
    public mutating func setFromMatrixColumn(_ m: Matrix4, _ index: Int) -> Self {
        fromArray(m.elements, index * 4)
    }

    @discardableResult
    public mutating func setFromMatrix3Column(_ m: Matrix3, _ index: Int) -> Self {
        fromArray(m.elements, index * 3)
    }

    @discardableResult
    public mutating func setFromEuler(_ e: Euler) -> Self {
        set(e.x, e.y, e.z)
    }

    @discardableResult
    public mutating func setFromColor(_ c: Color) -> Self {
        set(c.r, c.g, c.b)
    }

    public func equals(_ v: Vector3) -> Bool {
        v.x == x && v.y == y && v.z == z
    }

    @discardableResult
    public mutating func fromArray(_ array: [Float], _ offset: Int = 0) -> Self {
        storage.x = array[offset]
        storage.y = array[offset + 1]
        storage.z = array[offset + 2]
        return self
    }

    @discardableResult
    public func toArray(_ array: inout [Float], _ offset: Int = 0) -> [Float] {
        array.ensureSize(offset + 3)
        array[offset] = storage.x
        array[offset + 1] = storage.y
        array[offset + 2] = storage.z
        return array
    }

    public func toArray() -> [Float] {
        var array: [Float] = []
        return toArray(&array)
    }

    @discardableResult
    public mutating func fromBufferAttribute(_ attribute: BufferAttributeReadable, _ index: Int) -> Self {
        storage.x = attribute.getX(index)
        storage.y = attribute.getY(index)
        storage.z = attribute.getZ(index)
        return self
    }

    @discardableResult
    public mutating func random() -> Self {
        storage = SIMD3<Float>(Float.random(in: 0..<1), Float.random(in: 0..<1), Float.random(in: 0..<1))
        return self
    }

    @discardableResult
    public mutating func randomDirection() -> Self {
        let theta = Float.random(in: 0..<1) * .pi * 2
        let u = Float.random(in: 0..<1) * 2 - 1
        let c = (1 - u * u).squareRoot()

        storage.x = c * cos(theta)
        storage.y = u
        storage.z = c * sin(theta)
        return self
    }

    public func makeIterator() -> IndexingIterator<[Float]> {
        [storage.x, storage.y, storage.z].makeIterator()
    }
}
