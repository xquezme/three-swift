import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL bitcasts and bit-count operations on the Swift TSL backends.
@MainActor
@Suite("TSLBitOpsExtra")
struct TSLBitOpsExtraTests {
    @Test("bitcast reinterprets bits between int and float")
    func bitcastFloatInt() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(float: 1.0).bitcast("int")), 1_065_353_216, 1)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: 1_065_353_216).bitcast("float")),
            1.0,
            1e-5,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(float: 3.140625).bitcast("int").bitcast("float")),
            3.140625,
            1e-5,
        )
    }

    @Test("bitcast reinterprets bits between int and uint")
    func bitcastIntUint() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(int: -1).bitcast("uint")), 4_294_967_296, 1)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 4_294_967_295).bitcast("int")),
            -1,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: -42).bitcast("uint").bitcast("int")),
            -42,
            1e-6,
        )
    }

    @Test("bitcast reinterprets bits between ivec4 and uvec4")
    func bitcastVectors() throws {
        let converted = Node.ivec4(-1, 1, 2, -2).bitcast("uvec4")
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(converted.x.float()), 4_294_967_296, 1)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(converted.y.float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(converted.z.float()), 2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(converted.w.float()), 4_294_967_296, 1)

        let roundTrip = Node.ivec4(-1, 1, 2, -2).bitcast("uvec4").bitcast("ivec4")
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(roundTrip.x.float()), -1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(roundTrip.y.float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(roundTrip.z.float()), 2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(roundTrip.w.float()), -2, 1e-6)
    }

    @Test("countOneBits matches a hand-computed popcount")
    func countOneBitsValues() throws {
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(uint: 0).countOneBits().float()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(ConstNode(uint: 0xF0).countOneBits().float()), 4, 1e-6)
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 0xFFFF_FFFF).countOneBits().float()),
            32,
            1e-6,
        )
    }

    @Test("countLeadingZeros matches known bit patterns")
    func countLeadingZerosValues() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 0).countLeadingZeros().float()),
            32,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 1).countLeadingZeros().float()),
            31,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 0xF0).countLeadingZeros().float()),
            24,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 0xFFFF_FFFF).countLeadingZeros().float()),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: 0).countLeadingZeros().float()),
            32,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: 0xF0).countLeadingZeros().float()),
            24,
            1e-6,
        )
    }

    @Test("countTrailingZeros matches known bit patterns")
    func countTrailingZerosValues() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 0).countTrailingZeros().float()),
            32,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 8).countTrailingZeros().float()),
            3,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 0xF0).countTrailingZeros().float()),
            4,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 1).countTrailingZeros().float()),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: 0).countTrailingZeros().float()),
            32,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(int: 8).countTrailingZeros().float()),
            3,
            1e-6,
        )
    }
}
