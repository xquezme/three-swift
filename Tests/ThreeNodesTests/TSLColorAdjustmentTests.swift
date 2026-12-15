import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL color adjustment calculations on the Swift TSL backends.
@MainActor
@Suite("TSLColorAdjustment")
struct TSLColorAdjustmentTests {
    private let rec709 = (0.2126, 0.7152, 0.0722)

    @Test("luminance matches hand-computed Rec.709 dot product")
    func computesLuminance() throws {
        let coefficients = Vector3Node(0.2126, 0.7152, 0.0722)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(Vector3Node(1, 0, 0).luminance(coefficients)),
            0.2126,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(Vector3Node(0, 1, 0).luminance(coefficients)),
            0.7152,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(Vector3Node(0, 0, 1).luminance(coefficients)),
            0.0722,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(Vector3Node(1, 1, 1).luminance(coefficients)),
            1.0,
            1e-5,
        )
    }

    @Test("grayscale returns scalar luminance")
    func computesGrayscaleScalar() throws {
        let gray = try TSLTestGPU.float(Vector3Node(1, 0, 0).grayscale())
        TSLTestSupportSupport.expectClose(gray, 0.2126, 2e-3)
    }

    @Test("saturation endpoints")
    func saturationEndpoints() throws {
        let color = Vector3Node(0.8, 0.2, 0.4)
        let gray: Float = 0.8 * 0.2126 + 0.2 * 0.7152 + 0.4 * 0.0722
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(color.saturation(ConstNode(float: 0))),
            SIMD3<Float>(repeating: gray),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(color.saturation(ConstNode(float: 1))),
            SIMD3<Float>(0.8, 0.2, 0.4),
            1e-5,
        )
    }

    @Test("hue rotation identities")
    func hueRotationIdentities() throws {
        let color = Vector3Node(0.8, 0.2, 0.4)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(color.hue(ConstNode(float: 0))),
            SIMD3<Float>(0.8, 0.2, 0.4),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(color.hue(ConstNode(float: Float.pi * 2))),
            SIMD3<Float>(0.8, 0.2, 0.4),
            1e-3,
        )
    }

    @Test("posterize known step counts")
    func posterizesSteps() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.37).posterize(ConstNode(float: 4))),
            0.25,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 1.0).posterize(ConstNode(float: 4))),
            1.0,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.0).posterize(ConstNode(float: 4))),
            0.0,
            1e-5,
        )
    }

    @Test("remap and remapClamp")
    func remapsAndClamps() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.4).remap(ConstNode(float: 0.3), ConstNode(float: 0.5))),
            0.5,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: 5).remap(
                    ConstNode(float: 0),
                    ConstNode(float: 10),
                    ConstNode(float: 100),
                    ConstNode(float: 200),
                )
            ),
            150,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: 20).remap(
                    ConstNode(float: 0),
                    ConstNode(float: 10),
                    ConstNode(float: 0),
                    ConstNode(float: 1),
                )
            ),
            2,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: 20).remapClamp(
                    ConstNode(float: 0),
                    ConstNode(float: 10),
                    ConstNode(float: 0),
                    ConstNode(float: 1),
                )
            ),
            1,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: -20).remapClamp(
                    ConstNode(float: 0),
                    ConstNode(float: 10),
                    ConstNode(float: 0),
                    ConstNode(float: 1),
                )
            ),
            0,
            1e-5,
        )
    }

    @Test("vibrance pushes less-saturated channels toward the max channel")
    func pushesChannelsTowardMax() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.2, 0.5, 0.8).vibrance(ConstNode(float: 0))),
            SIMD3<Float>(0.2, 0.5, 0.8),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0.2, 0.5, 0.8).vibrance(ConstNode(float: 0.5))),
            SIMD3<Float>(0, 0.365, 0.8),
            1e-4,
        )
        let blue = try TSLTestGPU.vector3(Vector3Node(0.2, 0.5, 0.8).vibrance(ConstNode(float: 2))).z
        TSLTestSupportSupport.expectClose(blue, 0.8, 1e-4)
    }

    @Test("cdl applies slope, offset, power, then saturation")
    func appliesCDL() throws {
        let lumCoeff = Vector3Node(0.2126, 0.7152, 0.0722)
        let identity = Vector4Node(0.2, 0.5, 0.8, 1)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(
                identity.cdl(
                    Vector3Node(1, 1, 1),
                    Vector3Node(0, 0, 0),
                    Vector3Node(1, 1, 1),
                    ConstNode(float: 1),
                    lumCoeff,
                )
            ),
            SIMD4<Float>(0.2, 0.5, 0.8, 1),
            1e-4,
        )

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(
                Vector4Node(0.1, 0.2, 0.3, 1).cdl(
                    Vector3Node(2, 2, 2),
                    Vector3Node(0, 0, 0),
                    Vector3Node(1, 1, 1),
                    ConstNode(float: 1),
                    lumCoeff,
                )
            ),
            SIMD4<Float>(0.2, 0.4, 0.6, 1),
            1e-4,
        )

        let luma: Float = 0.2 * 0.2126 + 0.5 * 0.7152 + 0.8 * 0.0722
        let expected = SIMD4<Float>(
            max(2 * 0.2 - luma, 0),
            2 * 0.5 - luma,
            2 * 0.8 - luma,
            1,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(
                Vector4Node(0.2, 0.5, 0.8, 1).cdl(
                    Vector3Node(1, 1, 1),
                    Vector3Node(0, 0, 0),
                    Vector3Node(1, 1, 1),
                    ConstNode(float: 2),
                    lumCoeff,
                )
            ),
            expected,
            1e-4,
        )

        let alpha = try TSLTestGPU.vector4(
            Vector4Node(0.2, 0.5, 0.8, 0.37).cdl(
                Vector3Node(3, 3, 3),
                Vector3Node(0.1, 0.1, 0.1),
                Vector3Node(1.5, 1.5, 1.5),
                ConstNode(float: 0.5),
                lumCoeff,
            )
        ).w
        TSLTestSupportSupport.expectClose(alpha, 0.37, 1e-6)
    }

    @Test("gain keeps endpoints and midpoint fixed")
    func keepsGainEndpoints() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.2).gain(ConstNode(float: 1))),
            0.2,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.7).gain(ConstNode(float: 1))),
            0.7,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).gain(ConstNode(float: 3))), 0, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1).gain(ConstNode(float: 3))), 1, 1e-5)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0.5).gain(ConstNode(float: 3))),
            0.5,
            1e-4,
        )
    }

    @Test("pcurve matches its documented formula")
    func matchesPcurveFormula() throws {
        let x: Float = 0.3
        let a: Float = 2
        let b: Float = 3
        let dx = Double(x)
        let da = Double(a)
        let db = Double(b)
        let expected = Float(pow(pow(dx, da) / (pow(dx, da) + pow(1 - dx, db)), 1 / da))
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: x).pcurve(ConstNode(float: a), ConstNode(float: b))),
            expected,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 0).pcurve(ConstNode(float: 2), ConstNode(float: 3))),
            0,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 1).pcurve(ConstNode(float: 2), ConstNode(float: 3))),
            1,
            1e-4,
        )
    }
}
