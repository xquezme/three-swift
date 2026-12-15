import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL sinc values.
@MainActor
@Suite("TSLSinc")
struct TSLSincTests {
    @Test("sinc starts and ends at zero over one full bounce period")
    func sincBouncePeriod() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 0).sinc(ConstNode(float: 1))), 0, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1).sinc(ConstNode(float: 1))), 1, 1e-4)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 2).sinc(ConstNode(float: 1))), 0, 1e-3)
    }
}
