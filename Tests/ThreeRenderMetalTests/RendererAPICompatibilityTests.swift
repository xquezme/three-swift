#if canImport(Metal)
    import Metal
    import Testing
    @testable import ThreeRenderMetal
    @_spi(ThreeSwiftInternal) import ThreeCore
    @_spi(ThreeSwiftInternal) import ThreeMath
    import ThreeTextures

    @MainActor
    @Suite("Renderer API compatibility")
    struct RendererAPICompatibilityTests {
        @Test("Shader chunk and library registries")
        func shaderRegistries() {
            #expect(!ShaderChunk.chunks.isEmpty)
            #expect(ShaderChunk["common"] != nil)
            #expect(ShaderLib.basic.vertexShader.contains("basic_vert"))
            #expect(
                ShaderLib.standard.fragmentShader.contains("standard_frag")
                    || ShaderLib.standard.fragmentShader.contains("physical_frag")
            )
            #expect(ShaderLib.entries["phong"] != nil)
            #expect(ShaderLib.entries["sprite"] != nil)
        }

        @Test("MetalPixelFormatMapper converts texture types")
        func pixelFormatMapper() {
            let mapper = MetalPixelFormatMapper()
            #expect(mapper.pixelFormat(for: UnsignedByteType, colorSpace: SRGBColorSpace) == .rgba8Unorm_srgb)
            #expect(mapper.pixelFormat(for: UnsignedByteType, colorSpace: LinearSRGBColorSpace) == .rgba8Unorm)
            #expect(mapper.pixelFormat(for: HalfFloatType) == .rgba16Float)
            #expect(mapper.pixelFormat(for: FloatType) == .rgba32Float)
            #expect(mapper.pixelFormat(for: ByteType) == nil)
        }
    }
#endif
