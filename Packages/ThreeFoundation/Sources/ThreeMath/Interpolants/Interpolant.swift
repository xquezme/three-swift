import CoreGraphics
import Foundation
import ThreeMacros

private enum InterpolantSeekOutcome: Sendable {
    case interval(i1: Int, t0: Float, t1: Float)
    case cachedInterval(i1: Int, t0: Float, t1: Float)
    case copy(index: Int, cachedIndex: Int)
}

/// The boundary behavior for cubic interpolation.
///
/// ```js
/// const settings = { endingStart: THREE.ZeroCurvatureEnding, endingEnd: THREE.ZeroCurvatureEnding };
/// ```
///
/// ```swift
/// let settings = InterpolantSettings(endingStart: ZeroCurvatureEnding, endingEnd: ZeroCurvatureEnding)
/// ```
public enum InterpolantEnding: Int, Sendable, Hashable {
    case zeroCurvature = 2400
    case zeroSlope = 2401
    case wrapAround = 2402
}

/// The zero-curvature ending constant.
public let ZeroCurvatureEnding: InterpolantEnding = .zeroCurvature

/// The zero-slope ending constant.
public let ZeroSlopeEnding: InterpolantEnding = .zeroSlope

/// The wrap-around ending constant.
public let WrapAroundEnding: InterpolantEnding = .wrapAround

/// The boundary settings used by an interpolant.
///
/// ```js
/// const settings = { endingStart: THREE.ZeroSlopeEnding, endingEnd: THREE.WrapAroundEnding };
/// ```
///
/// ```swift
/// let settings = InterpolantSettings(endingStart: .zeroSlope, endingEnd: .wrapAround)
/// ```
@ThreeMemberwiseInit
public struct InterpolantSettings: Sendable, Equatable, Hashable {
    @ThreeInit(default: InterpolantEnding.zeroCurvature)
    public var endingStart: InterpolantEnding
    @ThreeInit(default: InterpolantEnding.zeroCurvature)
    public var endingEnd: InterpolantEnding
}

/// An interpolant over parametric samples.
///
/// ```js
/// const interpolant = new THREE.LinearInterpolant( [ 0, 1 ], [ 0, 0, 1, 1 ], 2 );
/// const result = interpolant.evaluate( 0.5 );
/// ```
///
/// ```swift
/// var interpolant = LinearInterpolant([0, 1], [0, 0, 1, 1], 2)
/// let result = interpolant.evaluate(0.5)
/// ```
public protocol Interpolant: Sendable, Equatable, Hashable {
    var parameterPositions: [Float] { get set }
    var _cachedIndex: Int { get set }
    var resultBuffer: [Float] { get set }
    var sampleValues: [Float] { get set }
    var valueSize: Int { get set }
    var settings: InterpolantSettings? { get set }
    var DefaultSettings_: InterpolantSettings { get }

    mutating func evaluate(_ t: Float) -> [Float]
    func getSettings_() -> InterpolantSettings
    @discardableResult
    mutating func copySampleValue_(_ index: Int) -> [Float]
    mutating func interpolate_(_ i1: Int, _ t0: Float, _ t: Float, _ t1: Float) -> [Float]
    mutating func intervalChanged_(_ i1: Int, _ t0: Float, _ t1: Float)
}

extension Interpolant {
    public var DefaultSettings_: InterpolantSettings {
        InterpolantSettings()
    }

    public func getSettings_() -> InterpolantSettings {
        settings ?? DefaultSettings_
    }

    @discardableResult
    public mutating func copySampleValue_(_ index: Int) -> [Float] {
        let stride = valueSize
        let offset = index * stride
        resultBuffer.ensureSize(stride)
        let values = sampleValues
        for i in 0..<stride {
            resultBuffer[i] = values[offset + i]
        }
        return resultBuffer
    }

    public mutating func intervalChanged_(_ i1: Int, _ t0: Float, _ t1: Float) {}

    public mutating func interpolate_(_ i1: Int, _ t0: Float, _ t: Float, _ t1: Float) -> [Float] {
        fatalError("THREE.Interpolant: Call to abstract method.")
    }

    public mutating func evaluate(_ t: Float) -> [Float] {
        let pp = parameterPositions

        func ppAt(_ index: Int) -> Float? {
            index >= 0 && index < pp.count ? pp[index] : nil
        }

        func isLess(_ a: Float, _ b: Float?) -> Bool {
            guard let b else { return false }
            return a < b
        }

        func isGreaterOrEqual(_ a: Float, _ b: Float?) -> Bool {
            guard let b else { return false }
            return a >= b
        }

        var i1 = _cachedIndex
        var t1: Float? = ppAt(i1)
        var t0: Float? = ppAt(i1 - 1)
        var outcome: InterpolantSeekOutcome?
        var right = 0
        var binary = false
        var skipReverse = false

        forwardScan: do {
            if !isLess(t, t1) {
                let giveUpAt = i1 + 2
                while true {
                    if t1 == nil {
                        if isLess(t, t0) {
                            break forwardScan
                        }
                        outcome = .copy(index: pp.count - 1, cachedIndex: pp.count)
                        skipReverse = true
                        break forwardScan
                    }
                    if i1 == giveUpAt { break }
                    t0 = t1
                    i1 += 1
                    t1 = ppAt(i1)
                    if isLess(t, t1) {
                        outcome = .interval(i1: i1, t0: (t0 ?? 0), t1: (t1 ?? 0))
                        skipReverse = true
                        break forwardScan
                    }
                }
                if outcome == nil {
                    right = pp.count
                    binary = true
                }
                skipReverse = true
            }
        }

        if !skipReverse {
            if !isGreaterOrEqual(t, t0) {
                let t1global = ppAt(1)
                if isLess(t, t1global) {
                    i1 = 2
                    t0 = t1global
                }

                let giveUpAt = i1 - 2
                while true {
                    if t0 == nil {
                        outcome = .copy(index: 0, cachedIndex: 0)
                        break
                    }
                    if i1 == giveUpAt { break }
                    t1 = t0
                    i1 -= 1
                    t0 = ppAt(i1 - 1)
                    if isGreaterOrEqual(t, t0) {
                        outcome = .interval(i1: i1, t0: (t0 ?? 0), t1: (t1 ?? 0))
                        break
                    }
                }

                if outcome == nil {
                    right = i1
                    i1 = 0
                    binary = true
                }
            } else {
                outcome = .cachedInterval(i1: i1, t0: (t0 ?? 0), t1: (t1 ?? 0))
            }
        }

        if binary {
            while i1 < right {
                let mid = (i1 + right) >> 1
                if isLess(t, ppAt(mid)) {
                    right = mid
                } else {
                    i1 = mid + 1
                }
            }
            t1 = ppAt(i1)
            t0 = ppAt(i1 - 1)
            if t0 == nil {
                outcome = .copy(index: 0, cachedIndex: 0)
            } else if t1 == nil {
                outcome = .copy(index: pp.count - 1, cachedIndex: pp.count)
            } else {
                outcome = .interval(i1: i1, t0: (t0 ?? 0), t1: (t1 ?? 0))
            }
        }

        guard let outcome else { return copySampleValue_(_cachedIndex) }
        switch outcome {
        case .copy(let index, let cachedIndex):
            _cachedIndex = cachedIndex
            return copySampleValue_(index)
        case .interval(let index, let start, let end):
            _cachedIndex = index
            intervalChanged_(index, start, end)
            return interpolate_(index, start, t, end)
        case .cachedInterval(let index, let start, let end):
            _cachedIndex = index
            return interpolate_(index, start, t, end)
        }
    }
}
