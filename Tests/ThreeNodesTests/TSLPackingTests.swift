import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL packing helpers.
@MainActor
@Suite("TSLPacking")
struct TSLPackingTests {
    @Test("packSnorm2x16 <-> unpackSnorm2x16 round trip")
    func snorm2x16RoundTrip() throws {
        let value = Vector2Node(0.5, -0.25)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(value.packSnorm2x16().unpackSnorm2x16()),
            SIMD2<Float>(0.5, -0.25),
            2e-4,
        )

        let edge = Vector2Node(1.0, -1.0)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(edge.packSnorm2x16().unpackSnorm2x16()),
            SIMD2<Float>(1, -1),
            2e-4,
        )

        let outOfRange = Vector2Node(2.0, -3.0)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(outOfRange.packSnorm2x16().unpackSnorm2x16()),
            SIMD2<Float>(1, -1),
            2e-4,
        )
    }

    @Test("packUnorm2x16 <-> unpackUnorm2x16 round trip")
    func unorm2x16RoundTrip() throws {
        let value = Vector2Node(0.75, 0.1)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(value.packUnorm2x16().unpackUnorm2x16()),
            SIMD2<Float>(0.75, 0.1),
            2e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector2Node(0.0, 1.0).packUnorm2x16().unpackUnorm2x16()),
            SIMD2<Float>(0, 1),
            2e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector2Node(-1.0, 2.0).packUnorm2x16().unpackUnorm2x16()),
            SIMD2<Float>(0, 1),
            2e-4,
        )
    }

    @Test("packHalf2x16 <-> unpackHalf2x16 round trip and bit pattern")
    func half2x16RoundTrip() throws {
        let value = Vector2Node(123.5, -0.0009765625)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(value.packHalf2x16().unpackHalf2x16()),
            SIMD2<Float>(123.5, -0.0009765625),
            1e-3,
        )

        let packed = value.packHalf2x16()
        let lo = Float16(123.5).bitPattern
        let hi = Float16(-0.0009765625).bitPattern
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(packed.bitAnd(ConstNode(uint: 0xffff)).float()),
            Float(lo),
            1.0,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(packed.shiftRight(ConstNode(uint: 16)).float()),
            Float(hi),
            1.0,
        )
    }

    @Test("packSnorm4x8 <-> unpackSnorm4x8 round trip")
    func snorm4x8RoundTrip() throws {
        let value = Vector4Node(1.0, 0.5, -0.5, -1.0)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(value.packSnorm4x8().unpackSnorm4x8()),
            SIMD4<Float>(1.0, 0.5, -0.5, -1.0),
            1e-2,
        )
    }

    @Test("packUnorm4x8 <-> unpackUnorm4x8 round trip")
    func unorm4x8RoundTrip() throws {
        let value = Vector4Node(0.0, 0.25, 0.75, 1.0)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(value.packUnorm4x8().unpackUnorm4x8()),
            SIMD4<Float>(0.0, 0.25, 0.75, 1.0),
            1e-2,
        )
    }

    @Test("packNormalToRGB <-> unpackRGBToNormal round trip and known values")
    func normalRGBRoundTrip() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0, 0, 1).packNormalToRGB()),
            SIMD3<Float>(0.5, 0.5, 1.0),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(-1, -1, -1).packNormalToRGB()),
            SIMD3<Float>(0, 0, 0),
            1e-6,
        )

        let normal = Vector3Node(0.6, -0.8, 0.0)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(normal.packNormalToRGB().unpackRGBToNormal()),
            SIMD3<Float>(0.6, -0.8, 0.0),
            1e-5,
        )
    }

    @Test("unpackNormal reconstructs Z on the unit hemisphere")
    func unpackNormalValues() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector2Node(0, 0).unpackNormal()),
            SIMD3<Float>(0, 0, 1),
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector2Node(0.6, 0.8).unpackNormal()),
            SIMD3<Float>(0.6, 0.8, 0),
            1e-5,
        )

        let outside = Vector2Node(2, 0).unpackNormal()
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(outside), SIMD3<Float>(2, 0, 0), 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(outside.dot(outside).sqrt()), 2, 1e-5)
    }

    @Test("hash output stays in [0, 1)")
    func hashRange() throws {
        for seed in 1...8 {
            let value = try TSLTestGPU.float(ConstNode(float: Float(seed)).hash())
            #expect(value >= 0)
            #expect(value < 1)
        }
    }

    @Test("hash is a pure function of its seed")
    func hashPure() throws {
        let seed = ConstNode(float: 1.5)
        let first = try TSLTestGPU.float(seed.hash())
        let second = try TSLTestGPU.float(seed.hash())
        TSLTestSupportSupport.expectClose(first, second, 0)
    }

    @Test("hash is sensitive to its seed")
    func hashSensitive() throws {
        let a = try TSLTestGPU.float(ConstNode(float: 1).hash())
        let b = try TSLTestGPU.float(ConstNode(float: 100000).hash())
        let difference = a >= b ? a - b : b - a
        #expect(difference > 1e-6)
    }
}
