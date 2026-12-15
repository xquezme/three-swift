import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL rotation helpers.
@MainActor
@Suite("TSLRotate")
struct TSLRotateTests {
    @Test("rotate on a 2D position by known angles")
    func rotate2D() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector2Node(1, 0).rotate(ConstNode(float: Float.pi / 2))),
            SIMD2<Float>(0, 1),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector2Node(3, -2).rotate(ConstNode(float: Float.pi * 2))),
            SIMD2<Float>(3, -2),
            1e-3,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector2(Vector2Node(5, 7).rotate(ConstNode(float: 0))),
            SIMD2<Float>(5, 7),
            1e-5,
        )
    }

    @Test("rotate on a 3D position about the Z axis matches the 2D case")
    func rotate3DZ() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 0, 5).rotate(Vector3Node(0, 0, Float.pi / 2))),
            SIMD3<Float>(0, 1, 5),
            1e-4,
        )
    }

    @Test("rotate on a 3D position about the X axis only matches the 2D case")
    func rotate3DX() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(5, 1, 0).rotate(Vector3Node(Float.pi / 2, 0, 0))),
            SIMD3<Float>(5, 0, 1),
            1e-4,
        )
    }

    @Test("rotate on a 3D position about the Y axis only matches the 2D case")
    func rotate3DY() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 5, 0).rotate(Vector3Node(0, Float.pi / 2, 0))),
            SIMD3<Float>(0, 5, -1),
            1e-4,
        )
    }

    @Test("rotate default order is XYZ")
    func rotateDefaultOrder() throws {
        let position = Vector3Node(1, 0, 0)
        let rotation = Vector3Node(Float.pi / 2, Float.pi / 4, 0)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(position.rotate(rotation)),
            try TSLTestGPU.vector3(position.rotate(rotation, "XYZ")),
            1e-5,
        )
    }

    @Test("rotate with order XYZ applies Rx*Ry*Rz")
    func rotateOrderXYZ() throws {
        let halfSqrt = Float(1) / Float(2).squareRoot()
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 0, 0).rotate(Vector3Node(Float.pi / 2, Float.pi / 4, 0), "XYZ")),
            SIMD3<Float>(halfSqrt, halfSqrt, 0),
            1e-4,
        )
    }

    @Test("rotate with order YXZ applies Ry*Rx*Rz")
    func rotateOrderYXZ() throws {
        let halfSqrt = Float(1) / Float(2).squareRoot()
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, 0, 0).rotate(Vector3Node(Float.pi / 2, Float.pi / 4, 0), "YXZ")),
            SIMD3<Float>(halfSqrt, 0, -halfSqrt),
            1e-4,
        )
    }

    @Test("rotate zero rotation is identity for non-default orders")
    func rotateZeroOrders() throws {
        let value = Vector3Node(3, -2, 7)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(value.rotate(Vector3Node(0, 0, 0), "YXZ")),
            SIMD3<Float>(3, -2, 7),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(value.rotate(Vector3Node(0, 0, 0), "ZYX")),
            SIMD3<Float>(3, -2, 7),
            1e-5,
        )
    }
}
