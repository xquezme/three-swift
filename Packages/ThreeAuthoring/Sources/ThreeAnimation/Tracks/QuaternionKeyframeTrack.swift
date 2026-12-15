import CoreGraphics
@_spi(ThreeSwiftInternal) import ThreeMath

/// A track for quaternion keyframe values.
///
/// ```js
/// const track = new THREE.QuaternionKeyframeTrack( '.quaternion', [ 0, 1 ], [ 0, 0, 0, 1, 0, 0, 1, 0 ] );
/// ```
///
/// ```swift
/// let track = QuaternionKeyframeTrack(".quaternion", [0, 1], [0, 0, 0, 1, 0, 0, 1, 0])
/// ```
public final class QuaternionKeyframeTrack: KeyframeTrack {
    /// The keyframe values stored as a flat array.
    public var values: [Float] {
        get {
            if case .floats(let values) = _values { return values }
            return []
        }
        set {
            _values = .floats(newValue)
        }
    }

    public override init(
        _ name: String,
        _ times: [Float],
        _ values: [Float],
        _ interpolation: InterpolationMode? = nil,
    ) {
        super.init(name: name, times: times, storage: .floats(values), interpolation: interpolation)
    }

    public required init() {
        super.init()
    }

    public override var ValueTypeName: KeyframeValueType {
        .quaternion
    }

    public override class var supportedInterpolations: [InterpolationMode] {
        [.discrete, .linear, .bezier]
    }

    public override func createInterpolant(_ result: [Float]? = nil) -> any Interpolant {
        if getInterpolation() == .linear {
            return QuaternionLinearInterpolant(times, numericValues, getValueSize(), result)
        }
        return super.createInterpolant(result)
    }

    override func makeLinearInterpolant(
        _ times: [Float],
        _ values: [Float],
        _ stride: Int,
        _ result: [Float]?,
    ) -> any Interpolant {
        QuaternionLinearInterpolant(times, values, stride, result)
    }
}
