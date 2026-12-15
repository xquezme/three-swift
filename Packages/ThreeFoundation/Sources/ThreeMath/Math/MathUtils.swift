import CoreGraphics
import Foundation
import Synchronization

/// A collection of math utility functions.
///
/// ```js
/// const clamped = THREE.MathUtils.clamp( 1.5, 0, 1 );
/// const radians = THREE.MathUtils.degToRad( 90 );
/// ```
///
/// ```swift
/// let clamped = MathUtils.clamp(1.5, 0, 1)
/// let radians = MathUtils.degToRad(90)
/// ```
public enum MathUtils: Sendable {
    /// The number of degrees in one radian.
    public static let RAD2DEG: Float = 180 / .pi

    /// The number of radians in one degree.
    public static let DEG2RAD: Float = .pi / 180

    /// Identifies the component storage used by the normalization helpers.
    ///
    /// ```js
    /// const normalized = THREE.MathUtils.normalize( 0.5, new Uint8Array() );
    /// ```
    ///
    /// ```swift
    /// let normalized = MathUtils.normalize(0.5, .uint8)
    /// ```
    public enum TypedArrayKind: Sendable, Hashable {
        case float32
        case float64
        case uint32
        case uint16
        case uint8
        case uint8Clamped
        case int32
        case int16
        case int8
    }

    /// Identifies the axis order used by `setQuaternionFromProperEuler(_:_:_:_:_:)`.
    ///
    /// ```js
    /// THREE.MathUtils.setQuaternionFromProperEuler( q, a, b, c, 'XYX' );
    /// ```
    ///
    /// ```swift
    /// MathUtils.setQuaternionFromProperEuler(&q, a, b, c, .xyx)
    /// ```
    public enum ProperEulerOrder: String, Sendable, Hashable {
        case xyx = "XYX"
        case yzy = "YZY"
        case zxz = "ZXZ"
        case xzx = "XZX"
        case yxy = "YXY"
        case zyz = "ZYZ"
    }

    private static let seed = Mutex<UInt32>(1_234_567)

    /// Generates a version 4 UUID string.
    public static func generateUUID() -> String {
        UUID().uuidString.lowercased()
    }

    /// Clamps the given value between min and max.
    @inlinable
    public static func clamp(_ value: Float, _ min: Float, _ max: Float) -> Float {
        Swift.max(min, Swift.min(max, value))
    }

    /// Computes the Euclidean modulo of the given parameters that is `( ( n % m ) + m ) % m`.
    @inlinable
    public static func euclideanModulo(_ n: Float, _ m: Float) -> Float {
        ((n.truncatingRemainder(dividingBy: m)) + m).truncatingRemainder(dividingBy: m)
    }

    /// Performs a linear mapping from range `<a1, a2>` to range `<b1, b2>` for the given value.
    @inlinable
    public static func mapLinear(_ x: Float, _ a1: Float, _ a2: Float, _ b1: Float, _ b2: Float) -> Float {
        b1 + (x - a1) * (b2 - b1) / (a2 - a1)
    }

    /// Returns the percentage in the closed interval `[0, 1]` of the given value between start and end.
    @inlinable
    public static func inverseLerp(_ x: Float, _ y: Float, _ value: Float) -> Float {
        x != y ? (value - x) / (y - x) : 0
    }

    /// Returns a value linearly interpolated from two known points based on the given interval.
    @inlinable
    public static func lerp(_ x: Float, _ y: Float, _ t: Float) -> Float {
        (1 - t) * x + t * y
    }

    /// Smoothly interpolates a number from `x` to `y` toward a target using a frame-rate independent damping factor.
    @inlinable
    public static func damp(_ x: Float, _ y: Float, _ lambda: Float, _ dt: Float) -> Float {
        lerp(x, y, 1 - Foundation.exp(-lambda * dt))
    }

    /// Returns a value that alternates between `0` and the given `length`.
    @inlinable
    public static func pingpong(_ x: Float, _ length: Float = 1) -> Float {
        length - Swift.abs(euclideanModulo(x, length * 2) - length)
    }

    /// Returns a smooth Hermite interpolation between `0` and `1` for the given range.
    @inlinable
    public static func smoothstep(_ x: Float, _ min: Float, _ max: Float) -> Float {
        if x <= min { return 0 }
        if x >= max { return 1 }
        let t = (x - min) / (max - min)
        return t * t * (3 - 2 * t)
    }

    /// Returns a smoother Hermite interpolation with zero first and second derivatives at the bounds.
    @inlinable
    public static func smootherstep(_ x: Float, _ min: Float, _ max: Float) -> Float {
        if x <= min { return 0 }
        if x >= max { return 1 }
        let t = (x - min) / (max - min)
        return t * t * t * (t * (t * 6 - 15) + 10)
    }

    /// Returns a random integer from the inclusive `<low, high>` interval.
    public static func randInt(_ low: Int, _ high: Int) -> Int {
        Int.random(in: low...high)
    }

    /// Returns a random float from the `<low, high>` interval.
    @inlinable
    public static func randFloat(_ low: Float, _ high: Float) -> Float {
        low + Float.random(in: 0..<1) * (high - low)
    }

    /// Returns a random float from the `<-range/2, range/2>` interval.
    @inlinable
    public static func randFloatSpread(_ range: Float) -> Float {
        range * (0.5 - Float.random(in: 0..<1))
    }

    /// Returns a deterministic pseudo-random float in the interval `[0, 1]`.
    public static func seededRandom(_ s: Int? = nil) -> Float {
        seed.withLock { state in
            if let s {
                state = UInt32(truncatingIfNeeded: s)
            }
            state = state &+ 0x6D2B_79F5
            var t = state
            t = (t ^ (t >> 15)) &* (t | 1)
            t = t ^ (t &+ ((t ^ (t >> 7)) &* (t | 61)))
            return Float(t ^ (t >> 14)) / 4_294_967_296
        }
    }

    /// Converts degrees to radians.
    @inlinable
    public static func degToRad(_ degrees: Float) -> Float {
        degrees * DEG2RAD
    }

    /// Converts radians to degrees.
    @inlinable
    public static func radToDeg(_ radians: Float) -> Float {
        radians * RAD2DEG
    }

    /// Returns `true` if the given integer value is a power of two.
    public static func isPowerOfTwo(_ value: Float) -> Bool {
        guard value > 0, value.isFinite, value.rounded(.towardZero) == value else { return false }
        return Double(value).bitPattern & 0x000F_FFFF_FFFF_FFFF == 0
    }

    /// Returns the smallest power of two that is greater than or equal to the given number.
    public static func ceilPowerOfTwo(_ value: Float) -> Float {
        Foundation.pow(2, Foundation.ceil(log2(value)))
    }

    /// Returns the largest power of two that is less than or equal to the given number.
    public static func floorPowerOfTwo(_ value: Float) -> Float {
        Foundation.pow(2, Foundation.floor(log2(value)))
    }

    /// Sets the given quaternion from intrinsic proper Euler angles in the given order.
    public static func setQuaternionFromProperEuler(
        _ q: inout Quaternion,
        _ a: Float,
        _ b: Float,
        _ c: Float,
        _ order: ProperEulerOrder,
    ) {
        let c2 = Foundation.cos(b / 2)
        let s2 = Foundation.sin(b / 2)
        let c13 = Foundation.cos((a + c) / 2)
        let s13 = Foundation.sin((a + c) / 2)
        let c1_3 = Foundation.cos((a - c) / 2)
        let s1_3 = Foundation.sin((a - c) / 2)
        let c3_1 = Foundation.cos((c - a) / 2)
        let s3_1 = Foundation.sin((c - a) / 2)

        switch order {
        case .xyx:
            q.set(c2 * s13, s2 * c1_3, s2 * s1_3, c2 * c13)
        case .yzy:
            q.set(s2 * s1_3, c2 * s13, s2 * c1_3, c2 * c13)
        case .zxz:
            q.set(s2 * c1_3, s2 * s1_3, c2 * s13, c2 * c13)
        case .xzx:
            q.set(c2 * s13, s2 * s3_1, s2 * c3_1, c2 * c13)
        case .yxy:
            q.set(s2 * c3_1, c2 * s13, s2 * s3_1, c2 * c13)
        case .zyz:
            q.set(s2 * s3_1, s2 * c3_1, c2 * s13, c2 * c13)
        }
    }

    /// Returns the normalization factor for the given component kind, or `nil` for floating point storage.
    public static func getNormalizationScale(_ kind: TypedArrayKind) -> Float? {
        switch kind {
        case .uint32: 4294967295.0
        case .uint16: 65535.0
        case .uint8, .uint8Clamped: 255.0
        case .int32: 2147483647.0
        case .int16: 32767.0
        case .int8: 127.0
        case .float32, .float64: nil
        }
    }

    /// Normalizes a floating point value to the range of the given component kind.
    public static func normalize(_ value: Float, _ kind: TypedArrayKind) -> Float {
        guard let scale = getNormalizationScale(kind) else { return value }
        return (value * scale + 0.5).rounded(.down)
    }

    /// Denormalizes a component value according to the given component kind.
    public static func denormalize(_ value: Float, _ kind: TypedArrayKind) -> Float {
        guard let scale = getNormalizationScale(kind) else { return value }
        return Swift.max(value / scale, -1.0)
    }
}
