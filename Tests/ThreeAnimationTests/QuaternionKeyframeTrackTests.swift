import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
@_spi(ThreeSwiftInternal) import ThreeMath

@MainActor
@Suite("QuaternionKeyframeTrack")
struct QuaternionKeyframeTrackTests {
    @Test("Extending")
    func extending() {
        let object = QuaternionKeyframeTrack(".rotation", [0], [0.5, 0.5, 0.5, 1])
        let base: KeyframeTrack = object
        #expect(base === object, "QuaternionKeyframeTrack extends from KeyframeTrack")
    }

    @Test("Instancing")
    func instancing() {
        let object = QuaternionKeyframeTrack(".rotation", [0], [0.5, 0.5, 0.5, 1])
        #expect(object.ValueTypeName == .quaternion)

        let objectAll = QuaternionKeyframeTrack(
            ".rotation",
            [0],
            [0.5, 0.5, 0.5, 1],
            QuaternionKeyframeTrack.DefaultInterpolation,
        )
        #expect(objectAll.getValueSize() == 4)
        #expect(objectAll.createInterpolant() is QuaternionLinearInterpolant)
    }

    @Test("linear interpolant slerps")
    func linearInterpolantSlerps() {
        let half = sin(Float.pi / 4)
        let track = QuaternionKeyframeTrack(
            ".quaternion",
            [0, 1],
            [0, 0, 0, 1, 0, half, 0, half],
        )
        var interpolant = track.createInterpolant()
        let result = interpolant.evaluate(0.5)
        let expectedY = sin(Float.pi / 8)
        let expectedW = cos(Float.pi / 8)
        TestSupportSupport.expectAnimationClose(result[0], 0, tolerance: 1e-3)
        TestSupportSupport.expectAnimationClose(result[1], expectedY, tolerance: 1e-3)
        TestSupportSupport.expectAnimationClose(result[2], 0, tolerance: 1e-3)
        TestSupportSupport.expectAnimationClose(result[3], expectedW, tolerance: 1e-3)
    }
}
