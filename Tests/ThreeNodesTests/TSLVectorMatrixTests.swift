import Testing
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL vector and matrix operations.
@MainActor
@Suite("TSLVectorMatrix")
struct TSLVectorMatrixTests {
    @Test("dot/cross/length/distance with hand-computed values")
    func vectorFunctions() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(Vector3Node(1, 2, 3).dot(Vector3Node(4, 5, 6))),
            32,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Vector3Node(3, 4, 0).length()), 5, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Vector3Node(3, 4, 0).length()), 5, 1e-5)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(Vector3Node(0, 0, 0).distance(Vector3Node(3, 4, 0))),
            5,
            1e-5,
        )

        let x = Vector3Node(1, 0, 0)
        let y = Vector3Node(0, 1, 0)
        let c = x.cross(y)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.vector3(c), SIMD3<Float>(0, 0, 1), 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(c.dot(x)), 0, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(c.dot(y)), 0, 1e-5)
    }

    @Test("normalize produces a unit vector pointing the same direction")
    func normalizeVector() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(5, 0, 0).normalize()),
            SIMD3<Float>(1, 0, 0),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Vector3Node(3, -4, 12).normalize().length()), 1, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Vector3Node(1e-6, 0, 0).normalize().length()), 1, 1e-3)
    }

    @Test("reflect and refract off axis-aligned and grazing planes")
    func reflectAndRefract() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(1, -1, 0).reflect(Vector3Node(0, 1, 0))),
            SIMD3<Float>(1, 1, 0),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Vector3Node(0, -1, 0).refract(Vector3Node(0, 1, 0), ConstNode(float: 0.9))),
            SIMD3<Float>(0, -1, 0),
            1e-4,
        )
        let grazing = Vector3Node(0.99, -0.1411, 0).normalize()
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(grazing.refract(Vector3Node(0, 1, 0), ConstNode(float: 1.5))),
            SIMD3<Float>(0, 0, 0),
            1e-5,
        )
    }

    @Test("mat3 nine-scalar constructor takes row-major arguments")
    func mat3RowMajor() throws {
        var matrix = Matrix3()
        matrix.set(1, 2, 3, 4, 5, 6, 7, 8, 9)
        let m = Matrix3Node(matrix)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(m.mul(Vector3Node(1, 0, 0))),
            SIMD3<Float>(1, 4, 7),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(m.mul(Vector3Node(0, 1, 0))),
            SIMD3<Float>(2, 5, 8),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(m.mul(Vector3Node(0, 0, 1))),
            SIMD3<Float>(3, 6, 9),
            1e-5,
        )
    }

    @Test("mat3 transpose of a known non-symmetric matrix")
    func mat3Transpose() throws {
        var matrix = Matrix3()
        matrix.set(1, 2, 3, 4, 5, 6, 7, 8, 9)
        let t = Matrix3Node(matrix).transpose()
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(t.mul(Vector3Node(1, 0, 0))),
            SIMD3<Float>(1, 2, 3),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(t.mul(Vector3Node(0, 1, 0))),
            SIMD3<Float>(4, 5, 6),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(t.mul(Vector3Node(0, 0, 1))),
            SIMD3<Float>(7, 8, 9),
            1e-5,
        )
    }

    @Test("mat3 inverse of a diagonal scale matrix has reciprocal diagonal entries")
    func mat3Inverse() throws {
        var matrix = Matrix3()
        matrix.set(2, 0, 0, 0, 4, 0, 0, 0, 5)
        let inv = Matrix3Node(matrix).inverse()
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(inv.mul(Vector3Node(1, 0, 0))),
            SIMD3<Float>(0.5, 0, 0),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(inv.mul(Vector3Node(0, 1, 0))),
            SIMD3<Float>(0, 0.25, 0),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(inv.mul(Vector3Node(0, 0, 1))),
            SIMD3<Float>(0, 0, 0.2),
            1e-5,
        )
    }

    @Test("mat4 M * inverse(M) recovers the identity")
    func mat4Inverse() throws {
        var matrix = Matrix4()
        matrix.set(
            1,
            0,
            0,
            0,
            0.5,
            1,
            0,
            0,
            0,
            0.25,
            1,
            0,
            3,
            -2,
            1,
            1,
        )
        let product = Matrix4Node(matrix).mul(Matrix4Node(matrix).inverse())
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(product.mul(Vector4Node(1, 0, 0, 0))),
            SIMD4<Float>(1, 0, 0, 0),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(product.mul(Vector4Node(0, 1, 0, 0))),
            SIMD4<Float>(0, 1, 0, 0),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(product.mul(Vector4Node(0, 0, 1, 0))),
            SIMD4<Float>(0, 0, 1, 0),
            1e-4,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector4(product.mul(Vector4Node(0, 0, 0, 1))),
            SIMD4<Float>(0, 0, 0, 1),
            1e-4,
        )
    }

    @Test("mat3 times vec3 transforms using known column data")
    func mat3TimesVector() throws {
        var matrix = Matrix3()
        matrix.set(1, 0, 0, 0, 2, 0, 0, 0, 3)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(Matrix3Node(matrix).mul(Vector3Node(1, 1, 1))),
            SIMD3<Float>(1, 2, 3),
            1e-5,
        )
    }

    @Test("mat3(vec3, vec3, vec3) is column-major")
    func mat3ColumnConstructor() throws {
        let m = Vector3Node(1, 2, 3).mat3(Vector3Node(4, 5, 6), Vector3Node(7, 8, 9))
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(m.mul(Vector3Node(1, 0, 0))),
            SIMD3<Float>(1, 2, 3),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(m.mul(Vector3Node(1, 0, 0))),
            SIMD3<Float>(1, 2, 3),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(m.mul(Vector3Node(0, 1, 0))),
            SIMD3<Float>(4, 5, 6),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(m.transpose().mul(Vector3Node(1, 0, 0))),
            SIMD3<Float>(1, 4, 7),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(m.transpose().mul(Vector3Node(0, 1, 0))),
            SIMD3<Float>(2, 5, 8),
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.vector3(m.transpose().mul(Vector3Node(0, 0, 1))),
            SIMD3<Float>(3, 6, 9),
            1e-5,
        )
    }
}
