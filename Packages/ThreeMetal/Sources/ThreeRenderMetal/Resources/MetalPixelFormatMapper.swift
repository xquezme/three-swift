import Metal
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeMath

/// Converts a Three.js texture data type and color space into a Metal pixel format.
public protocol TexturePixelFormatMapping: Sendable {
    /// Returns the Metal pixel format for a texture type and color space.
    func pixelFormat(for type: TextureDataType, colorSpace: ColorSpace) -> MTLPixelFormat?
}

extension TexturePixelFormatMapping {
    /// Returns the Metal pixel format for a texture type in a non-color space.
    public func pixelFormat(for type: TextureDataType) -> MTLPixelFormat? {
        pixelFormat(for: type, colorSpace: NoColorSpace)
    }
}

/// Native Metal pixel format mapping for texture uploads and render targets.
public struct MetalPixelFormatMapper: TexturePixelFormatMapping, Sendable {
    /// Creates a pixel format mapper.
    public init() {}

    /// Returns the Metal pixel format for a texture type and color space.
    public func pixelFormat(
        for type: TextureDataType,
        colorSpace: ColorSpace = NoColorSpace,
    ) -> MTLPixelFormat? {
        let isSRGB = ColorManagement.getTransfer(colorSpace) == SRGBTransfer
        switch type {
        case .unsignedByte:
            return isSRGB ? .rgba8Unorm_srgb : .rgba8Unorm
        case .byte, .short, .int:
            return nil
        case .unsignedShort:
            return .rgba16Unorm
        case .unsignedInt:
            return .rgba32Uint
        case .float:
            return .rgba32Float
        case .halfFloat:
            return .rgba16Float
        case .unsignedShort4444, .unsignedShort5551:
            return .rgba16Unorm
        case .unsignedInt248:
            return .depth32Float_stencil8
        case .unsignedInt5999:
            return .rgb9e5Float
        case .unsignedInt101111:
            return .rg11b10Float
        }
    }
}
