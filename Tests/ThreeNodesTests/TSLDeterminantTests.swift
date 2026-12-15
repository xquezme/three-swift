import Testing
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL determinant calculations.
@MainActor
@Suite("TSLDeterminant")
struct TSLDeterminantTests {
    @Test("determinant of identity matrices is 1")
    func identityMatrices() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Matrix3Node(Matrix3()).determinant()), 1, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Matrix4Node(Matrix4()).determinant()), 1, 1e-5)
    }

    @Test("mat3 determinant of a diagonal scale matrix")
    func diagonalScale() throws {
        var scale = Matrix3()
        scale.set(2, 0, 0, 0, 3, 0, 0, 0, 4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(Matrix3Node(scale).determinant()), 24, 1e-4)
    }
}
