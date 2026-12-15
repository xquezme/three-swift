import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL depth conversion calculations.
@MainActor
@Suite("TSLDepthConversion")
struct TSLDepthConversionTests {
    @Test("orthographic viewZ <-> depth conversion matches its formula and round trips")
    func orthographicDepth() throws {
        let near: Float = 1
        let far: Float = 100
        let viewZ: Float = -25

        let expectedDepth = (viewZ + near) / (near - far)
        let depth = ConstNode(float: viewZ).viewZToOrthographicDepth(ConstNode(float: near), ConstNode(float: far))
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(depth), expectedDepth, 1e-5)

        let expectedViewZ = (near - far) * expectedDepth - near
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: expectedDepth).orthographicDepthToViewZ(ConstNode(float: near), ConstNode(float: far))
            ),
            expectedViewZ,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(depth.orthographicDepthToViewZ(ConstNode(float: near), ConstNode(float: far))),
            viewZ,
            1e-3,
        )
    }

    @Test("reversed-orthographic viewZ to depth matches its formula")
    func reversedOrthographicDepth() throws {
        let near: Float = 1
        let far: Float = 100
        let viewZ: Float = -25
        let expected = (viewZ + far) / (far - near)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: viewZ).viewZToReversedOrthographicDepth(ConstNode(float: near), ConstNode(float: far))
            ),
            expected,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: -near).viewZToReversedOrthographicDepth(ConstNode(float: near), ConstNode(float: far))
            ),
            1,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: -far).viewZToReversedOrthographicDepth(ConstNode(float: near), ConstNode(float: far))
            ),
            0,
            1e-5,
        )
    }

    @Test("perspective viewZ <-> depth conversion matches its formula and round trips")
    func perspectiveDepth() throws {
        let near: Float = 1
        let far: Float = 100
        let viewZ: Float = -25

        let expectedDepth = ((near + viewZ) * far) / ((far - near) * viewZ)
        let depth = ConstNode(float: viewZ).viewZToPerspectiveDepth(ConstNode(float: near), ConstNode(float: far))
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(depth), expectedDepth, 1e-5)

        let expectedViewZ = (near * far) / ((far - near) * expectedDepth - far)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: expectedDepth).perspectiveDepthToViewZ(ConstNode(float: near), ConstNode(float: far))
            ),
            expectedViewZ,
            1e-3,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(depth.perspectiveDepthToViewZ(ConstNode(float: near), ConstNode(float: far))),
            viewZ,
            1e-3,
        )
    }

    @Test("reversed-perspective viewZ to depth matches its formula")
    func reversedPerspectiveDepth() throws {
        let near: Float = 1
        let far: Float = 100
        let viewZ: Float = -25
        let expected = (near * (viewZ + far)) / (viewZ * (near - far))
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: viewZ).viewZToReversedPerspectiveDepth(ConstNode(float: near), ConstNode(float: far))
            ),
            expected,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: -near).viewZToReversedPerspectiveDepth(ConstNode(float: near), ConstNode(float: far))
            ),
            1,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: -far).viewZToReversedPerspectiveDepth(ConstNode(float: near), ConstNode(float: far))
            ),
            0,
            1e-4,
        )
    }

    @Test("logarithmic viewZ <-> depth conversion matches its formula and round trips")
    func logarithmicDepth() throws {
        let near: Float = 0.1
        let far: Float = 1000
        let viewZ: Float = -25

        let expectedDepth = Foundation.log2(-viewZ / near) / Foundation.log2(far / near)
        let depth = ConstNode(float: viewZ).viewZToLogarithmicDepth(ConstNode(float: near), ConstNode(float: far))
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(depth), expectedDepth, 1e-4)

        let expectedViewZ = -(near * Foundation.exp(expectedDepth * Foundation.log(far / near)))
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: expectedDepth).logarithmicDepthToViewZ(ConstNode(float: near), ConstNode(float: far))
            ),
            expectedViewZ,
            1e-2,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(depth.logarithmicDepthToViewZ(ConstNode(float: near), ConstNode(float: far))),
            viewZ,
            1e-2,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: -near).viewZToLogarithmicDepth(ConstNode(float: near), ConstNode(float: far))
            ),
            0,
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(
                ConstNode(float: -far).viewZToLogarithmicDepth(ConstNode(float: near), ConstNode(float: far))
            ),
            1,
            1e-4,
        )
    }
}
