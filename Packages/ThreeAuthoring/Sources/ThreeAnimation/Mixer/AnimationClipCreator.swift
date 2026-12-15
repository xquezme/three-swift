import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath

/// Factory methods for common procedural animation clips.
///
/// ```js
/// const clip = AnimationClipCreator.CreateRotationAnimation( 100, 'y' );
/// ```
///
/// ```swift
/// let clip = AnimationClipCreator.CreateRotationAnimation(100, "y")
/// ```
public enum AnimationClipCreator: Sendable {
    /// Creates a rotation animation around one axis.
    public static func CreateRotationAnimation(_ period: Float, _ axis: String = "x") -> AnimationClip {
        let times: [Float] = [0, period]
        let values: [Float] = [0, 360]
        let track = NumberKeyframeTrack(".rotation[\(axis)]", times, values)
        return AnimationClip("", period, [track])
    }

    /// Creates a scale animation along one axis.
    public static func CreateScaleAxisAnimation(_ period: Float, _ axis: String = "x") -> AnimationClip {
        let times: [Float] = [0, period]
        let values: [Float] = [0, 1]
        let track = NumberKeyframeTrack(".scale[\(axis)]", times, values)
        return AnimationClip("", period, [track])
    }

    /// Creates a random positional shake animation.
    public static func CreateShakeAnimation(_ duration: Float, _ shakeScale: Vector3) -> AnimationClip {
        var times: [Float] = []
        var values: [Float] = []
        var tmp = Vector3()
        let count = Int(duration * 10)
        for i in 0..<count {
            times.append(Float(i) / 10)
            tmp.set(
                Float.random(in: -1...1),
                Float.random(in: -1...1),
                Float.random(in: -1...1),
            )
            tmp.multiply(shakeScale)
            values.append(contentsOf: [tmp.x, tmp.y, tmp.z])
        }
        let track = VectorKeyframeTrack(".position", times, values)
        return AnimationClip("", duration, [track])
    }

    /// Creates a random uniform pulse animation.
    public static func CreatePulsationAnimation(_ duration: Float, _ pulseScale: Vector3) -> AnimationClip {
        var times: [Float] = []
        var values: [Float] = []
        var tmp = Vector3()
        let count = Int(duration * 10)
        for i in 0..<count {
            times.append(Float(i) / 10)
            let scaleFactor = Float.random(in: 0...1)
            tmp.set(scaleFactor * pulseScale.x, scaleFactor * pulseScale.y, scaleFactor * pulseScale.z)
            values.append(contentsOf: [tmp.x, tmp.y, tmp.z])
        }
        let track = VectorKeyframeTrack(".scale", times, values)
        return AnimationClip("", duration, [track])
    }

    /// Creates a visibility toggle animation.
    public static func CreateVisibilityAnimation(_ duration: Float) -> AnimationClip {
        let times: [Float] = [0, duration / 2, duration]
        let values: [Bool] = [true, false, true]
        let track = BooleanKeyframeTrack(".visible", times, values)
        return AnimationClip("", duration, [track])
    }

    /// Creates a material color animation from a sequence of colors.
    public static func CreateMaterialColorAnimation(_ duration: Float, _ colors: [Color]) -> AnimationClip {
        var times: [Float] = []
        var values: [Float] = []
        let timeStep = colors.count > 1 ? duration / Float(colors.count - 1) : 0
        for (i, color) in colors.enumerated() {
            times.append(Float(i) * timeStep)
            values.append(contentsOf: [color.r, color.g, color.b])
        }
        let track = ColorKeyframeTrack(".material.color", times, values)
        return AnimationClip("", duration, [track])
    }
}
