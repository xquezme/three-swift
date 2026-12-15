import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL utility functions.
@MainActor
@Suite("TSLUtilsMisc")
struct TSLUtilsMiscTests {
    private func equirectUVFloat(_ x: Float, _ y: Float, _ z: Float) -> SIMD2<Float> {
        let u = Foundation.atan2(z, x) / (Float.pi * 2) + 0.5
        let v = Foundation.asin(Swift.min(Swift.max(y, -1), 1)) / Float.pi + 0.5
        return SIMD2(u, v)
    }

    private func equirectDirectionFloat(_ u: Float, _ v: Float) -> SIMD3<Float> {
        let theta = (u - 0.5) * Float.pi * 2
        let phi = (v - 0.5) * Float.pi
        let cosPhi = Foundation.cos(phi)
        return SIMD3(cosPhi * Foundation.cos(theta), Foundation.sin(phi), cosPhi * Foundation.sin(theta))
    }

    @Test("equirectUV matches its spherical-coordinate formula")
    func equirectUVValues() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector3Node(1, 0, 0).equirectUV()),
            equirectUVFloat(1, 0, 0),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector3Node(0, 0, 1).equirectUV()),
            equirectUVFloat(0, 0, 1),
            1e-5,
        )
        let a = Float(1) / Float(3).squareRoot()
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector3Node(a, a, a).equirectUV()),
            equirectUVFloat(a, a, a),
            1e-5,
        )
    }

    @Test("equirectDirection matches its spherical-coordinate formula")
    func equirectDirectionValues() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector2Node(0.3, 0.4).equirectDirection()),
            equirectDirectionFloat(0.3, 0.4),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector2Node(0.75, 0.5).equirectDirection()),
            equirectDirectionFloat(0.75, 0.5),
            1e-5,
        )
    }

    @Test("equirectUV and equirectDirection round-trip each other")
    func equirectRoundTrip() throws {
        let a = Float(1) / Float(3).squareRoot()
        let dir = Vector3Node(a, a, a)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(dir.equirectUV().equirectDirection()),
            SIMD3<Float>(a, a, a),
            1e-4,
        )
        let uvCoord = Vector2Node(0.3, 0.4)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(uvCoord.equirectDirection().equirectUV()),
            SIMD2<Float>(0.3, 0.4),
            1e-4,
        )
    }

    @Test("equirectUV and equirectDirection handle the poles")
    func equirectPoles() throws {
        let pole = Vector3Node(0, 1, 0).toVar()
        let southPole = Vector3Node(0, -1, 0).toVar()

        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(pole.equirectUV().y), 1, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(pole.equirectUV().x), 0.5, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(southPole.equirectUV().y), 0, 1e-5)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(pole.equirectUV().equirectDirection()),
            SIMD3<Float>(0, 1, 0),
            1e-4,
        )
    }

    @Test("spritesheetUV maps a frame index to its sub-rectangle")
    func spritesheetUVValues() throws {
        func expected(width: Float, height: Float, u: Float, v: Float, frame: Float) -> SIMD2<Float> {
            let area = width * height
            let wrapped = frame.truncatingRemainder(dividingBy: area)
            let positive = wrapped < 0 ? wrapped + area : wrapped
            let frameNum = positive.rounded(.down)
            let column = frameNum.truncatingRemainder(dividingBy: width)
            let row = height - Foundation.ceil((frameNum + 1) / width)
            return SIMD2((u + column) / width, (v + row) / height)
        }

        let cases: [(Float, Float, Float, Float, Float)] = [
            (6, 6, 0, 0, 0),
            (6, 6, 0, 0, 5),
            (6, 6, 0, 0, 6),
            (2, 2, 0.5, 0.5, 0),
            (6, 6, 0, 0, 36),
        ]
        for (width, height, u, v, frame) in cases {
            TSLTestSupportSupport.expectClose(
                try TSLTestGPU.vector2(
                    Vector2Node(width, height).spritesheetUV(Vector2Node(u, v), ConstNode(float: frame))
                ),
                expected(width: width, height: height, u: u, v: v, frame: frame),
                1e-5,
            )
        }
    }

    @Test("interleavedGradientNoise matches the Jimenez 2014 formula")
    func interleavedGradientNoiseValues() throws {
        func expected(_ x: Float, _ y: Float) -> Float {
            let inner = (x * 0.06711056 + y * 0.00583715)
            let dotFloor = inner - Foundation.floor(inner)
            let scaled = 52.9829189 * dotFloor
            return scaled - Foundation.floor(scaled)
        }

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(Vector2Node(0, 0).interleavedGradientNoise()),
            expected(0, 0),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(Vector2Node(1, 1).interleavedGradientNoise()),
            expected(1, 1),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(Vector2Node(12.9, 47.3).interleavedGradientNoise()),
            expected(12.9, 47.3),
            1e-3,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(Vector2Node(3.7, 8.2).interleavedGradientNoise()),
            try TSLTestGPU.float(Vector2Node(3.7, 8.2).interleavedGradientNoise()),
            1e-6,
        )
    }

    @Test("vogelDiskSample matches the golden-angle disk-sampling formula")
    func vogelDiskSampleValues() throws {
        func expected(index: Float, count: Float, phi: Float) -> SIMD2<Float> {
            let goldenAngle: Float = 2.399963229728653
            let r = ((index + 0.5) / count).squareRoot()
            let theta = index * goldenAngle + phi
            return SIMD2(Foundation.cos(theta) * r, Foundation.sin(theta) * r)
        }

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(ConstNode(int: 0).vogelDiskSample(ConstNode(int: 8), ConstNode(float: 0))),
            expected(index: 0, count: 8, phi: 0),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(ConstNode(int: 3).vogelDiskSample(ConstNode(int: 8), ConstNode(float: 0.5))),
            expected(index: 3, count: 8, phi: 0.5),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(ConstNode(int: 11).vogelDiskSample(ConstNode(int: 12), ConstNode(float: 2.1))),
            expected(index: 11, count: 12, phi: 2.1),
            1e-4,
        )

        for index in [0, 4, 7] {
            let sample = ConstNode(int: index).vogelDiskSample(ConstNode(int: 8), ConstNode(float: 1.3))
            let lengthValue = try TSLTestGPU.float(sample.dot(sample).sqrt())
            #expect(lengthValue <= 1.0001)
        }
    }

    @Test("getScreenPosition matches the clip-space projection formula")
    func screenPositionValues() throws {
        let identity = Matrix4Node(Matrix4())
        func expected(_ x: Float, _ y: Float, _ w: Float = 1) -> SIMD2<Float> {
            SIMD2((x / w) * 0.5 + 0.5, 1 - ((y / w) * 0.5 + 0.5))
        }

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector3Node(0, 0, -5).getScreenPosition(identity)),
            expected(0, 0),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector3Node(0.4, -0.6, -5).getScreenPosition(identity)),
            expected(0.4, -0.6),
            1e-5,
        )
    }

    @Test("getScreenPositionFromClip matches the clip-space projection formula")
    func screenPositionFromClipValues() throws {
        func expected(_ x: Float, _ y: Float, _ w: Float) -> SIMD2<Float> {
            SIMD2((x / w) * 0.5 + 0.5, 1 - ((y / w) * 0.5 + 0.5))
        }

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector4Node(0, 0, 1, 3).getScreenPositionFromClip()),
            expected(0, 0, 3),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector4Node(1, 2, 3, 4).getScreenPositionFromClip()),
            expected(1, 2, 4),
            1e-5,
        )
    }
}
