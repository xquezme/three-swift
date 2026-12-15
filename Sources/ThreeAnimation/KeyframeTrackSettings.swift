import Foundation

/// Tangent settings for Bezier keyframe tracks.
///
/// ```js
/// track.settings = {
///   inTangents: new Float32Array( [ 0, 0, 1, 1 ] ),
///   outTangents: new Float32Array( [ 0.5, 0, 1.5, 1 ] )
/// };
/// ```
///
/// ```swift
/// track.settings = KeyframeTrackSettings(
///     inTangents: [0, 0, 1, 1],
///     outTangents: [0.5, 0, 1.5, 1]
/// )
/// ```
public struct KeyframeTrackSettings: Sendable, Equatable, Hashable {
    /// The incoming tangent control points stored as `[time, value]` pairs.
    public var inTangents: [Float]?

    /// The outgoing tangent control points stored as `[time, value]` pairs.
    public var outTangents: [Float]?

    public init(inTangents: [Float]? = nil, outTangents: [Float]? = nil) {
        self.inTangents = inTangents
        self.outTangents = outTangents
    }
}
