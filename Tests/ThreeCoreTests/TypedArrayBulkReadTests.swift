import Testing
@_spi(ThreeSwiftInternal) import ThreeCore

@Suite("TypedArray bulk reads")
struct TypedArrayBulkReadTests {
    @Test("Copies float32 values without conversion")
    func readsFloat32() {
        let array = TypedArray([1.5, -2, 3.25], kind: .float32)
        #expect(array.float32Array() == [1.5, -2, 3.25])
        #expect(array.toArray() == [1.5, -2, 3.25])
    }

    @Test("Converts float64 values once to float32")
    func readsFloat64() {
        let array = TypedArray([0.5, 1.25, 2.75], kind: .float64)
        #expect(array.float32Array() == [0.5, 1.25, 2.75])
    }

    @Test("Reads strided interleaved components")
    func readsInterleaved() {
        let array = TypedArray([1, 2, 3, 4, 5, 6], kind: .float32)
        let values = array.float32Array(stride: 3, offset: 1, itemSize: 2, count: 2)
        #expect(values == [2, 3, 5, 6])
    }

    @Test("Returns raw bytes for byte arrays")
    func readsBytes() {
        let array = TypedArray.uint8([0, 1, 2, 250, 255])
        #expect(array.rawBytes() == [0, 1, 2, 250, 255])
    }

    @Test("Copies raw index storage into a destination pointer")
    func copiesRawBytes() {
        let indices = TypedArray.uint16([0, 1, 65_535])
        var destination = [UInt16](repeating: 0, count: 3)
        destination.withUnsafeMutableBytes { raw in
            guard let base = raw.baseAddress else { return }
            indices.copyRawBytes(to: base, byteCount: 6)
        }
        #expect(destination == [0, 1, 65_535])

        let wide = TypedArray.uint32([0, 70_000])
        var wideDestination = [UInt32](repeating: 0, count: 2)
        wideDestination.withUnsafeMutableBytes { raw in
            guard let base = raw.baseAddress else { return }
            wide.copyRawBytes(to: base)
        }
        #expect(wideDestination == [0, 70_000])
    }

    @Test("Writes copies with a destination stride")
    func copiesWithDestinationStride() {
        let positions = TypedArray([1, 2, 3, 4, 5, 6], kind: .float32)
        var destination = [Float](repeating: 0, count: 12)
        destination.withUnsafeMutableBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            positions.copyFloat32(
                to: base,
                offset: 0,
                itemSize: 3,
                count: 2,
                destinationStride: 6,
            )
        }
        #expect(destination == [1, 2, 3, 0, 0, 0, 4, 5, 6, 0, 0, 0])
    }
}
