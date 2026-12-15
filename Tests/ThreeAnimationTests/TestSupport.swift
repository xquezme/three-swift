import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

enum TestSupportSupport {
    static func expectAnimationClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-4) {
        let limit = tolerance * max(1, abs(expected))
        #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
    }

    static func expectAnimationClose(_ actual: Vector3, _ expected: Vector3, tolerance: Float = 1e-4) {
        TestSupportSupport.expectAnimationClose(actual.x, expected.x, tolerance: tolerance)
        TestSupportSupport.expectAnimationClose(actual.y, expected.y, tolerance: tolerance)
        TestSupportSupport.expectAnimationClose(actual.z, expected.z, tolerance: tolerance)
    }

    @MainActor
    static func createAnimationFixture() -> (
        root: Object3D,
        mixer: AnimationMixer,
        track: NumberKeyframeTrack,
        clip: AnimationClip,
        animationAction: AnimationAction
    ) {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let track = NumberKeyframeTrack(".rotation[x]", [0, 1000], [0, 360])
        let clip = AnimationClip("clip1", 1000, [track])
        let animationAction = mixer.clipAction(clip)
        return (root, mixer, track, clip, animationAction)
    }

    @MainActor
    static func createTwoAnimationsFixture() -> (
        root: Object3D,
        mixer: AnimationMixer,
        track: NumberKeyframeTrack,
        clip: AnimationClip,
        animationAction: AnimationAction,
        track2: NumberKeyframeTrack,
        clip2: AnimationClip,
        animationAction2: AnimationAction
    ) {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let track = NumberKeyframeTrack(".rotation[x]", [0, 1000], [0, 360])
        let clip = AnimationClip("clip1", 1000, [track])
        let animationAction = mixer.clipAction(clip)

        let track2 = NumberKeyframeTrack(".rotation[y]", [0, 1000], [0, 360])
        let clip2 = AnimationClip("clip2", 1000, [track2])
        let animationAction2 = mixer.clipAction(clip2)

        return (root, mixer, track, clip, animationAction, track2, clip2, animationAction2)
    }
}
