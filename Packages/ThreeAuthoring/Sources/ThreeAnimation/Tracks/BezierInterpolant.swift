import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath

/// A cubic Bezier interpolant driven by explicit in/out tangent control points.
///
/// Tangent arrays store `[time, value]` pairs per keyframe and component.
///
/// ```js
/// const interpolant = new THREE.BezierInterpolant( [ 0, 1 ], [ 0, 1 ], 1 );
/// ```
///
/// ```swift
/// var interpolant = BezierInterpolant([0, 1], [0, 1], 1)
/// ```
public struct BezierInterpolant: Interpolant, Sendable {
    public var parameterPositions: [Float]
    public var _cachedIndex: Int
    public var resultBuffer: [Float]
    public var sampleValues: [Float]
    public var valueSize: Int
    public var settings: InterpolantSettings?

    /// The incoming tangent control points.
    public var inTangents: [Float]?

    /// The outgoing tangent control points.
    public var outTangents: [Float]?

    public init(
        _ parameterPositions: [Float],
        _ sampleValues: [Float],
        _ sampleSize: Int,
        _ resultBuffer: [Float]? = nil,
        inTangents: [Float]? = nil,
        outTangents: [Float]? = nil,
    ) {
        self.parameterPositions = parameterPositions
        self._cachedIndex = 0
        self.resultBuffer = resultBuffer ?? Array(repeating: 0, count: sampleSize)
        self.sampleValues = sampleValues
        self.valueSize = sampleSize
        self.settings = nil
        self.inTangents = inTangents
        self.outTangents = outTangents
    }

    public mutating func interpolate_(_ i1: Int, _ t0: Float, _ t: Float, _ t1: Float) -> [Float] {
        let values = sampleValues
        let stride = valueSize
        let offset1 = i1 * stride
        let offset0 = offset1 - stride

        resultBuffer.ensureSize(stride)

        guard let inTangents, let outTangents else {
            let weight1 = (t - t0) / (t1 - t0)
            let weight0 = 1 - weight1
            for i in 0..<stride {
                resultBuffer[i] = values[offset0 + i] * weight0 + values[offset1 + i] * weight1
            }
            return resultBuffer
        }

        let tangentStride = stride * 2
        let i0 = i1 - 1

        for i in 0..<stride {
            let v0 = values[offset0 + i]
            let v1 = values[offset1 + i]

            let outOffset = i0 * tangentStride + i * 2
            let c0x = outTangents[outOffset]
            let c0y = outTangents[outOffset + 1]

            let inOffset = i1 * tangentStride + i * 2
            let c1x = inTangents[inOffset]
            let c1y = inTangents[inOffset + 1]

            let s = (t).solveBezierParameter(t0, c0x, c1x, t1)
            resultBuffer[i] = (s).cubicBezier(v0, c0y, c1y, v1)
        }

        return resultBuffer
    }
}

extension Float {
    fileprivate func cubicBezier(_ p0: Float, _ p1: Float, _ p2: Float, _ p3: Float) -> Float {
        let k = 1 - self
        return k * k * k * p0 + 3 * k * k * self * p1 + 3 * k * self * self * p2 + self * self * self * p3
    }
}

extension Float {
    fileprivate func cubicBezierSlope(_ p0: Float, _ p1: Float, _ p2: Float, _ p3: Float) -> Float {
        let k = 1 - self
        return 3 * k * k * (p1 - p0) + 6 * k * self * (p2 - p1) + 3 * self * self * (p3 - p2)
    }
}

extension Float {
    fileprivate func solveBezierParameter(_ x0: Float, _ x1: Float, _ x2: Float, _ x3: Float) -> Float {
        var s = (self - x0) / (x3 - x0)
        if !s.isFinite {
            s = 0
        }
        for _ in 0..<8 {
            let error = (s).cubicBezier(x0, x1, x2, x3) - self
            if Swift.abs(error) < 1e-10 { break }
            let slope = (s).cubicBezierSlope(x0, x1, x2, x3)
            if Swift.abs(slope) < 1e-10 { break }
            s = Swift.max(0, Swift.min(1, s - error / slope))
        }
        return s
    }
}
