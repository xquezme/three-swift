import CoreGraphics

/// A track for boolean keyframe values.
///
/// ```js
/// const track = new THREE.BooleanKeyframeTrack( '.visible', [ 0, 1 ], [ true, false ] );
/// ```
///
/// ```swift
/// let track = BooleanKeyframeTrack(".visible", [0, 1], [true, false])
/// ```
public final class BooleanKeyframeTrack: KeyframeTrack {
    /// The keyframe values.
    public var values: [Bool] {
        get {
            if case .bools(let values) = _values { return values }
            return []
        }
        set {
            _values = .bools(newValue)
        }
    }

    public init(_ name: String, _ times: [Float], _ values: [Bool]) {
        super.init(name: name, times: times, storage: .bools(values), interpolation: .discrete)
    }

    public required init() {
        super.init()
    }

    public override var ValueTypeName: KeyframeValueType {
        .bool
    }

    public override class var DefaultInterpolation: InterpolationMode {
        .discrete
    }

    public override class var supportedInterpolations: [InterpolationMode] {
        [.discrete]
    }
}
