import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL bitwise helpers on the Swift TSL backends.
/// Swift exposes the reciprocal-square-root helper as `inverseSqrt()`.
@MainActor
@Suite("TSLBitOps")
struct TSLBitOpsTests {
    @Test("inverseSqrt is 1/sqrt(x)")
    func inverseSqrtValues() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 4).inverseSqrt()), 0.5, 1e-5)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0.25).inverseSqrt()), 2, 1e-4)
    }
}
