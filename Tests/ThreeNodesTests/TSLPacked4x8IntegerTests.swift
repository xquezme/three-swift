import Testing
@_spi(ThreeSwiftInternal) import ThreeNodes

/// Tests TSL 4x8 packed integer operations.
@MainActor
@Suite("TSLPacked4x8Integer")
struct TSLPacked4x8IntegerTests {
    private func byte(_ value: Node, _ offset: Int) -> Node {
        value.shiftRight(ConstNode(uint: UInt(offset))).bitAnd(ConstNode(uint: 0xff))
    }

    @Test("packed integer dot products")
    func packedDotProducts() throws {
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(ConstNode(uint: 0x0102_0304).dot4U8Packed(ConstNode(uint: 0x0204_0405)).float()),
            42,
            1e-6,
        )

        let signedA = Node.ivec4(1, -1, 2, -2).pack4xI8()
        let signedB = Node.ivec4(3, 4, -1, -1).pack4xI8()
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(signedA.dot4I8Packed(signedB).float()), -1, 1e-6)
    }

    @Test("pack4xU8 and pack4xI8 bit layout")
    func packedBitLayout() throws {
        let packedUnsigned = Node.uvec4(1, 2, 3, 4).pack4xU8()
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedUnsigned, 0).float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedUnsigned, 8).float()), 2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedUnsigned, 16).float()), 3, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedUnsigned, 24).float()), 4, 1e-6)

        let packedSigned = Node.ivec4(-1, -2, 127, -128).pack4xI8()
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedSigned, 0).float()), 0xff, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedSigned, 8).float()), 0xfe, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedSigned, 16).float()), 0x7f, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedSigned, 24).float()), 0x80, 1e-6)

        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(byte(Node.uvec4(256, 0, 0, 0).pack4xU8(), 0).float()),
            0,
            1e-6,
        )
        TSLTestSupportSupport.expectClose(
            try TSLTestGPU.float(byte(Node.ivec4(128, 0, 0, 0).pack4xI8(), 0).float()),
            0x80,
            1e-6,
        )
    }

    @Test("pack4xU8Clamp and pack4xI8Clamp ranges")
    func packedClampRanges() throws {
        let packedUnsigned = Node.uvec4(0, 256, 1000, 255).pack4xU8Clamp()
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedUnsigned, 0).float()), 0, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedUnsigned, 8).float()), 255, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedUnsigned, 16).float()), 255, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedUnsigned, 24).float()), 255, 1e-6)

        let packedSigned = Node.ivec4(200, -200, 127, -128).pack4xI8Clamp()
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedSigned, 0).float()), 0x7f, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedSigned, 8).float()), 0x80, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedSigned, 16).float()), 0x7f, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(byte(packedSigned, 24).float()), 0x80, 1e-6)
    }

    @Test("unpack4xU8 and unpack4xI8 extension")
    func unpackExtension() throws {
        let unsigned = ConstNode(uint: 0x0403_0201).unpack4xU8()
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(unsigned.x.float()), 1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(unsigned.y.float()), 2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(unsigned.z.float()), 3, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(unsigned.w.float()), 4, 1e-6)

        let signed = ConstNode(uint: 0x807f_feff).unpack4xI8()
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(signed.x.float()), -1, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(signed.y.float()), -2, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(signed.z.float()), 127, 1e-6)
        TSLTestSupportSupport.expectClose(try TSLTestGPU.float(signed.w.float()), -128, 1e-6)
    }
}
