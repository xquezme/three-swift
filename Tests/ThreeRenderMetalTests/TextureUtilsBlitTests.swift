import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeRenderMetal
import ThreeTextures

@MainActor
@Suite("Texture utils decompression")
struct TextureUtilsBlitTests {
    @Test("Blits a texture into a readable Metal texture")
    func decompress() throws {
        let source = DataTexture(
            TypedArray([Float(1), 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1, 1, 1, 1, 1], kind: .float32),
            2,
            2,
            RGBAFormat,
            FloatType,
        )
        source.needsUpdate = true
        let readable = try MetalTextureDecompressor().decompress(source, maxTextureSize: 2)
        #expect(readable.width == 2)
        #expect(readable.height == 2)
        #expect(readable.image != nil)
    }
}
