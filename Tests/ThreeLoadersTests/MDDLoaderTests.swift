import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeLoaders
@_spi(ThreeSwiftInternal) import ThreeMath

@MainActor
@Suite("MDDLoader")
struct MDDLoaderTests {
    private func bigEndian(_ value: UInt32) -> [UInt8] {
        [
            UInt8((value >> 24) & 0xff),
            UInt8((value >> 16) & 0xff),
            UInt8((value >> 8) & 0xff),
            UInt8(value & 0xff),
        ]
    }

    private func bigEndian(_ value: Float) -> [UInt8] {
        bigEndian(value.floatBitPattern)
    }

    @Test("Parses frames, morph targets, and influence clip")
    func parse() throws {
        var bytes: [UInt8] = []
        bytes += bigEndian(UInt32(2))
        bytes += bigEndian(UInt32(2))
        bytes += bigEndian(Float(0))
        bytes += bigEndian(Float(1))
        bytes += bigEndian(Float(1)) + bigEndian(Float(2)) + bigEndian(Float(3))
        bytes += bigEndian(Float(4)) + bigEndian(Float(5)) + bigEndian(Float(6))
        bytes += bigEndian(Float(7)) + bigEndian(Float(8)) + bigEndian(Float(9))
        bytes += bigEndian(Float(10)) + bigEndian(Float(11)) + bigEndian(Float(12))
        let result = try MDDLoader().parse(Data(bytes))
        #expect(result.morphTargets.count == 2)
        #expect(result.morphTargets[0].name == "morph_0")
        #expect(result.morphTargets[0].toArray() == [1, 2, 3, 4, 5, 6])
        #expect(result.morphTargets[1].toArray() == [7, 8, 9, 10, 11, 12])
        #expect(result.clip.name == "default")
        #expect(result.clip.duration == 1)
        #expect(result.clip.tracks.count == 1)
        #expect(result.clip.tracks[0].name == ".morphTargetInfluences")
        #expect((result.clip.tracks[0].toJSON()["values"] as? [Float]) == [1, 0, 0, 1])
    }

    @Test("Rejects truncated data")
    func truncated() {
        #expect(throws: (any Error).self) {
            _ = try MDDLoader().parse(Data([0, 0]))
        }
    }
}
