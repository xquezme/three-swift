import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath

/// An abstract base class for analytic curves with interpolation helpers.
///
/// ```js
/// const curve = new THREE.LineCurve( new THREE.Vector2( 0, 0 ), new THREE.Vector2( 1, 1 ) );
/// const point = curve.getPoint( 0.5 );
/// const spaced = curve.getSpacedPoints( 4 );
/// ```
///
/// ```swift
/// let curve = LineCurve(Vector2(0, 0), Vector2(1, 1))
/// let point = curve.getPoint(0.5)
/// let spaced = curve.getSpacedPoints(4)
/// ```
open class Curve<Point: MetalPoint> {
    /// The type used for serialization and type detection.
    public var type: CurveType = .curve

    /// The number of divisions used when computing cumulative segment lengths.
    public var arcLengthDivisions: Int = 200

    /// Set to `true` when curve parameters change so cached lengths are recomputed.
    public var needsUpdate: Bool = false

    var cacheArcLengths: [Float]?

    /// Creates a new curve.
    public required init() {}

    /// Returns a point on the curve for the interpolation factor `t` in `[0, 1]`.
    open func getPoint(_ t: Float) -> Point {
        fatalError("THREE.Curve: .getPoint() not implemented.")
    }

    /// Returns a point on the curve, writing the result into `optionalTarget`.
    @discardableResult
    public func getPoint(_ t: Float, _ optionalTarget: inout Point) -> Point {
        let point = getPoint(t)
        optionalTarget = point
        return point
    }

    /// Returns a point at the arc-length parameter `u` in `[0, 1]`.
    open func getPointAt(_ u: Float) -> Point {
        let t = getUtoTmapping(u)
        return getPoint(t)
    }

    /// Returns a point at the arc-length parameter `u`, writing into `optionalTarget`.
    @discardableResult
    public func getPointAt(_ u: Float, _ optionalTarget: inout Point) -> Point {
        let point = getPointAt(u)
        optionalTarget = point
        return point
    }

    /// Samples the curve at `divisions + 1` evenly spaced parameter values.
    open func getPoints(_ divisions: Int = 5) -> [Point] {
        guard divisions >= 0 else { return [] }
        var points: [Point] = []
        points.reserveCapacity(divisions + 1)
        for d in 0...divisions {
            points.append(getPoint(Float(d) / Float(divisions)))
        }
        return points
    }

    /// Samples the curve at `divisions + 1` equally spaced arc lengths.
    open func getSpacedPoints(_ divisions: Int = 5) -> [Point] {
        guard divisions >= 0 else { return [] }
        var points: [Point] = []
        points.reserveCapacity(divisions + 1)
        for d in 0...divisions {
            points.append(getPointAt(Float(d) / Float(divisions)))
        }
        return points
    }

    /// Returns the total arc length of the curve.
    open func getLength() -> Float {
        let lengths = getLengths()
        return lengths.last ?? 0
    }

    /// Returns cumulative segment lengths using `arcLengthDivisions`.
    open func getLengths() -> [Float] {
        getLengths(arcLengthDivisions)
    }

    /// Returns cumulative segment lengths sampled over `divisions` intervals.
    open func getLengths(_ divisions: Int) -> [Float] {
        if let cacheArcLengths,
            cacheArcLengths.count == divisions + 1,
            !needsUpdate
        {
            return cacheArcLengths
        }

        needsUpdate = false

        var cache: [Float] = [0]
        var last = getPoint(0)
        var sum: Float = 0

        if divisions > 0 {
            for p in 1...divisions {
                let current = getPoint(Float(p) / Float(divisions))
                sum += current.distanceTo(last)
                cache.append(sum)
                last = current
            }
        }

        cacheArcLengths = cache
        return cache
    }

    /// Invalidates and recomputes the cumulative segment length cache.
    open func updateArcLengths() {
        needsUpdate = true
        _ = getLengths()
    }

    /// Maps an arc-length parameter `u` to a curve parameter `t`.
    open func getUtoTmapping(_ u: Float, _ distance: Float? = nil) -> Float {
        let arcLengths = getLengths()
        let il = arcLengths.count
        guard il > 1 else { return 0 }

        let targetArcLength: Float
        if let distance, distance != 0, !distance.isNaN {
            targetArcLength = distance
        } else {
            targetArcLength = u * arcLengths[il - 1]
        }

        var low = 0
        var high = il - 1
        var i = 0

        while low <= high {
            i = low + (high - low) / 2
            let comparison = arcLengths[i] - targetArcLength
            if comparison < 0 {
                low = i + 1
            } else if comparison > 0 {
                high = i - 1
            } else {
                high = i
                break
            }
        }

        i = high
        if i < 0 {
            return 0
        }
        if i >= il - 1 {
            return 1
        }
        if arcLengths[i] == targetArcLength {
            return Float(i) / Float(il - 1)
        }

        let lengthBefore = arcLengths[i]
        let lengthAfter = arcLengths[i + 1]
        let segmentLength = lengthAfter - lengthBefore
        let segmentFraction =
            segmentLength == 0
            ? 0
            : (targetArcLength - lengthBefore) / segmentLength

        return (Float(i) + segmentFraction) / Float(il - 1)
    }

    /// Returns a unit tangent vector at the parameter `t`.
    open func getTangent(_ t: Float) -> Point {
        let delta: Float = 0.0001
        var t1 = t - delta
        var t2 = t + delta

        if t1 < 0 { t1 = 0 }
        if t2 > 1 { t2 = 1 }

        let pt1 = getPoint(t1)
        let pt2 = getPoint(t2)

        var tangent = pt2
        _ = tangent.sub(pt1)
        _ = tangent.normalize()
        return tangent
    }

    /// Returns a unit tangent vector at the parameter `t`, writing into `optionalTarget`.
    @discardableResult
    public func getTangent(_ t: Float, _ optionalTarget: inout Point) -> Point {
        let tangent = getTangent(t)
        optionalTarget = tangent
        return tangent
    }

    /// Returns a unit tangent vector at the arc-length parameter `u`.
    open func getTangentAt(_ u: Float) -> Point {
        let t = getUtoTmapping(u)
        return getTangent(t)
    }

    /// Returns a unit tangent vector at `u`, writing into `optionalTarget`.
    @discardableResult
    public func getTangentAt(_ u: Float, _ optionalTarget: inout Point) -> Point {
        let tangent = getTangentAt(u)
        optionalTarget = tangent
        return tangent
    }

    /// Returns a new curve of the same type with copied values.
    open func clone() -> Self {
        let copied = Self.init()
        copied.copy(self)
        return copied
    }

    /// Copies the values of `source` into this curve.
    @discardableResult
    open func copy(_ source: Curve<Point>) -> Self {
        arcLengthDivisions = source.arcLengthDivisions
        cacheArcLengths = nil
        return self
    }

    /// Serializes the curve into a JSON-compatible dictionary.
    open func toJSON() -> [String: Any] {
        [
            "metadata": [
                "version": 4.7,
                "type": "Curve",
                "generator": "Curve.toJSON",
            ],
            "arcLengthDivisions": arcLengthDivisions,
            "type": type.rawValue,
        ]
    }

    /// Restores the curve from a serialized dictionary.
    @discardableResult
    open func fromJSON(_ json: [String: Any]) -> Self {
        if let divisions = JSONSupport.int(json["arcLengthDivisions"]) {
            arcLengthDivisions = divisions
        }
        cacheArcLengths = nil
        return self
    }
}
extension Curve where Point == Vector3 {
    /// Computes Frenet frames along a 3D curve.
    public func computeFrenetFrames(_ segments: Int, _ closed: Bool = false) -> FrenetFrames {
        let epsilon = Float.ulpOfOne
        var normal = Vector3()
        var tangents: [Vector3] = []
        var normals: [Vector3] = []
        var binormals: [Vector3] = []
        var vec = Vector3()
        var mat = Matrix4()

        tangents.reserveCapacity(segments + 1)
        for i in 0...segments {
            let u = Float(i) / Float(segments)
            tangents.append(getTangentAt(u))
        }

        normals.append(Vector3())
        binormals.append(Vector3())
        var min = Float.greatestFiniteMagnitude
        let tx = Swift.abs(tangents[0].x)
        let ty = Swift.abs(tangents[0].y)
        let tz = Swift.abs(tangents[0].z)

        if tx <= min {
            min = tx
            normal.set(1, 0, 0)
        }
        if ty <= min {
            min = ty
            normal.set(0, 1, 0)
        }
        if tz <= min {
            normal.set(0, 0, 1)
        }

        vec.crossVectors(tangents[0], normal)
        vec.normalize()
        normals[0].crossVectors(tangents[0], vec)
        binormals[0].crossVectors(tangents[0], normals[0])

        if segments >= 1 {
            for i in 1...segments {
                normals.append(normals[i - 1].clone())
                binormals.append(binormals[i - 1].clone())
                vec.crossVectors(tangents[i - 1], tangents[i])

                if vec.length() > epsilon {
                    vec.normalize()
                    let theta = acos(MathUtils.clamp(tangents[i - 1].dot(tangents[i]), -1, 1))
                    mat.makeRotationAxis(vec, theta)
                    normals[i].applyMatrix4(mat)
                }

                binormals[i].crossVectors(tangents[i], normals[i])
            }
        }

        if closed {
            var theta = acos(MathUtils.clamp(normals[0].dot(normals[segments]), -1, 1))
            theta /= Float(segments)

            vec.crossVectors(normals[0], normals[segments])
            if tangents[0].dot(vec) > 0 {
                theta = -theta
            }

            if segments >= 1 {
                for i in 1...segments {
                    mat.makeRotationAxis(tangents[i], theta * Float(i))
                    normals[i].applyMatrix4(mat)
                    binormals[i].crossVectors(tangents[i], normals[i])
                }
            }
        }

        return FrenetFrames(tangents: tangents, normals: normals, binormals: binormals)
    }
}
