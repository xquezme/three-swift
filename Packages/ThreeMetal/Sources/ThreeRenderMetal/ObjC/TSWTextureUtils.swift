#if THREE_SWIFT_OBJC
    import Foundation
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeCurves
    import ThreeMaterials
    import ThreeTextures
    import ThreeCodecs
    import ThreeCore
    import ThreeMath

    @objc(TSWTexturePixelFormatMapping)
    public protocol TSWTexturePixelFormatMapping: NSObjectProtocol {}

    @objc(TSWMetalPixelFormatMapper)
    public final class TSWMetalPixelFormatMapper: NSObject, TSWTexturePixelFormatMapping {
        private let value = MetalPixelFormatMapper()

        public override init() {
            super.init()
        }

        @objc(convertWithType:colorSpace:)
        public func convert(_ type: TSWTextureDataType, _ colorSpace: TSWColorSpace) -> NSNumber? {
            guard let format = value.pixelFormat(for: type.value, colorSpace: colorSpace.value) else { return nil }
            return NSNumber(value: format.rawValue)
        }

        @objc(convertWithType:)
        public func convert(_ type: TSWTextureDataType) -> NSNumber? {
            guard let format = value.pixelFormat(for: type.value) else { return nil }
            return NSNumber(value: format.rawValue)
        }
    }

    @objc(TSWTextureDecompressing)
    public protocol TSWTextureDecompressing: NSObjectProtocol {}

    @objc(TSWMetalTextureDecompressor)
    public final class TSWMetalTextureDecompressor: NSObject, TSWTextureDecompressing {
        private let value = MetalTextureDecompressor()

        public override init() {
            super.init()
        }

        @objc(decompress:maxTextureSize:error:)
        public static func decompress(_ texture: TSWTexture, maxTextureSize: Int) throws -> TSWTexture {
            let result = try MetalTextureDecompressor().decompress(
                texture.texture,
                maxTextureSize: maxTextureSize,
            )
            return TSWTexture(texture: result)
        }

        @objc(decompress:maxTextureSize:error:)
        public func decompress(_ texture: TSWTexture, maxTextureSize: Int) throws -> TSWTexture {
            let result = try value.decompress(texture.texture, maxTextureSize: maxTextureSize)
            return TSWTexture(texture: result)
        }
    }
#endif
