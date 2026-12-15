#if canImport(Metal)
    import Metal
    import Testing
    @_spi(ThreeSwiftInternal) import ThreeCore
    @_spi(ThreeSwiftInternal) import ThreeGeometries
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("Geometry uploader")
    struct GeometryUploaderTests {
        @Test("Interleaves interleaved attributes and fills missing attributes")
        func interleavedAttributes() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let uploader = GeometryUploader(
                bufferUploader: BufferUploader(device: device),
                uploadBudget: MetalUploadBudget(),
            )
            let interleaved = InterleavedBuffer(
                TypedArray(
                    [
                        0, 0, 0, 0.25, 0.5,
                        1, 0, 0, 0.75, 1,
                    ],
                    kind: .float32,
                ),
                5,
            )
            let geometry = BufferGeometry()
            geometry.setAttribute(
                .position,
                InterleavedBufferAttribute(interleaved, 3, 0),
            )
            geometry.setAttribute(
                .uv,
                InterleavedBufferAttribute(interleaved, 2, 3),
            )
            let data = try #require(try uploader.upload(geometry))
            #expect(data.vertexCount == 2)
            let floats = data.vertexBuffer.contents.bindMemory(to: Float.self, capacity: 32)
            #expect(
                Array(UnsafeBufferPointer(start: floats, count: 16)) == [
                    0, 0, 0, 0.25, 0.5, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0,
                ]
            )
            #expect(floats[16] == 1)
            #expect(floats[16 + 3] == 0.75)
            #expect(floats[16 + 4] == 1)
            #expect(floats[16 + 7] == 1)
            #expect(floats[16 + 8] == 1)
            #expect(floats[16 + 11] == 1)
        }

        @Test("Uploads uint16 and uint32 index storage without conversion")
        func directIndexUpload() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let uploader = GeometryUploader(
                bufferUploader: BufferUploader(device: device),
                uploadBudget: MetalUploadBudget(),
            )
            let geometry = BufferGeometry()
            geometry.setAttribute(
                .position,
                Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
            )
            geometry.setIndex(Uint32BufferAttribute([0, 1, 70_000], 1))
            let data = try #require(try uploader.upload(geometry))
            #expect(data.indexFormat == .uint32)
            let indexBuffer = try #require(data.indexBuffer)
            let indices = indexBuffer.contents.bindMemory(to: UInt32.self, capacity: 3)
            #expect(Array(UnsafeBufferPointer(start: indices, count: 3)) == [0, 1, 70_000])
        }
    }
#endif
