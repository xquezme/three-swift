import CoreGraphics
import Foundation
import ImageIO
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
import ThreeTextures

extension ImageSource {
    func gltfCGImage() throws -> CGImage {
        switch self {
        case .cgImage(let image):
            return image

        case .canvas(let canvas):
            guard let image = canvas.cgImage else {
                throw ExportError("GLTFExporter: No valid image data found. Unable to process texture.")
            }
            return image

        case .data(let data, let width, let height, _):
            guard width > 0, height > 0 else {
                throw ExportError("GLTFExporter: No valid image data found. Unable to process texture.")
            }
            var bytes = [UInt8](repeating: 0, count: width * height * 4)
            for index in 0..<Swift.min(bytes.count, data.count) {
                bytes[index] = data[data.startIndex + index]
            }
            return try (bytes).makeRGBAImage(width: width, height: height)

        case .typedArray(let array, let width, let height, _):
            guard let array, width > 0, height > 0 else {
                throw ExportError("GLTFExporter: No valid image data found. Unable to process texture.")
            }
            var bytes = [UInt8](repeating: 0, count: width * height * 4)
            let isFloat = array.kind == .float32
            for index in 0..<Swift.min(bytes.count, array.length) {
                let value = array[index]
                if isFloat {
                    bytes[index] = UInt8(clamping: Int((value * 255).rounded()))
                } else {
                    bytes[index] = UInt8(clamping: Int(value.rounded()))
                }
            }
            return try (bytes).makeRGBAImage(width: width, height: height)

        case .images(let images):
            guard let first = images.first else {
                throw ExportError("GLTFExporter: No valid image data found. Unable to process texture.")
            }
            return try (first).gltfCGImage()

        case .pixelBuffer, .dimensions, .video, .compressedCube:
            throw ExportError("GLTFExporter: Invalid image type. Use a CoreGraphics image, canvas, or raw pixel data.")
        }
    }
}

extension Array where Element == UInt8 {
    fileprivate func makeRGBAImage(width: Int, height: Int) throws -> CGImage {
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
            let provider = CGDataProvider(data: Data(self) as CFData),
            let image = CGImage(
                width: width,
                height: height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue),
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .defaultIntent,
            )
        else {
            throw ExportError("GLTFExporter: Unable to create an image from pixel data.")
        }
        return image
    }
}

extension ImageSource {
    func gltfEncodedImageData(flipY: Bool, maxTextureSize: Float, mimeType: String) throws -> Data {
        let sourceImage = try (self).gltfCGImage()
        let width = (sourceImage.width).cappedDimension(maxTextureSize: maxTextureSize)
        let height = (sourceImage.height).cappedDimension(maxTextureSize: maxTextureSize)
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard
            let context = CGContext(
                data: nil,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
            )
        else {
            throw ExportError("GLTFExporter: Unable to create an image context.")
        }

        context.interpolationQuality = .high
        if flipY {
            context.translateBy(x: 0, y: CGFloat(height))
            context.scaleBy(x: 1, y: -1)
        }
        context.draw(sourceImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let image = context.makeImage() else {
            throw ExportError("GLTFExporter: Unable to render texture image.")
        }

        let output = NSMutableData()
        let typeIdentifier: CFString
        let quality: Double?
        switch mimeType {
        case "image/jpeg":
            typeIdentifier = "public.jpeg" as CFString
            quality = 0.92
        case "image/webp":
            typeIdentifier = "org.webmproject.webp" as CFString
            quality = 0.8
        default:
            typeIdentifier = "public.png" as CFString
            quality = nil
        }
        guard
            let destination = CGImageDestinationCreateWithData(
                output as CFMutableData,
                typeIdentifier,
                1,
                nil,
            )
        else {
            if mimeType == "image/webp" {
                throw ExportError("GLTFExporter: Image format image/webp is not supported on this platform.")
            }
            throw ExportError("GLTFExporter: Unable to encode image as \(mimeType).")
        }
        if let quality {
            CGImageDestinationAddImage(
                destination,
                image,
                [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary,
            )
        } else {
            CGImageDestinationAddImage(destination, image, nil)
        }
        guard CGImageDestinationFinalize(destination) else {
            throw ExportError("GLTFExporter: Unable to encode image as \(mimeType).")
        }
        return output as Data
    }
}

extension CGImage {
    fileprivate func rgbaBytes(width: Int, height: Int) throws -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        let ok: Bool = bytes.withUnsafeMutableBytes { buffer in
            guard
                let context = CGContext(
                    data: buffer.baseAddress,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: width * 4,
                    space: colorSpace,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
                )
            else {
                return false
            }
            context.interpolationQuality = .high
            context.draw(self, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard ok else {
            throw ExportError("GLTFExporter: Unable to read texture pixels.")
        }
        return bytes
    }
}

extension Optional where Wrapped == Texture {
    func gltfMetalRoughTexture(roughnessMap: Texture?) throws -> Texture? {
        guard self != nil || roughnessMap != nil else { return nil }
        if let self, let roughnessMap, self === roughnessMap {
            return self
        }
        let reference = self ?? roughnessMap

        func textureImage(_ texture: Texture?) throws -> CGImage? {
            guard let texture else { return nil }
            guard let source = texture.image else {
                throw ExportError("GLTFExporter: No valid image data found. Unable to process texture.")
            }
            return try (source).gltfCGImage()
        }

        let metalnessImage = try textureImage(self)
        let roughnessImage = try textureImage(roughnessMap)

        let width = Swift.max(metalnessImage?.width ?? 0, roughnessImage?.width ?? 0)
        let height = Swift.max(metalnessImage?.height ?? 0, roughnessImage?.height ?? 0)
        guard width > 0, height > 0 else {
            throw ExportError("GLTFExporter: No valid image data found. Unable to process texture.")
        }

        var composite = [UInt8](repeating: 0, count: width * height * 4)
        for index in stride(from: 0, to: composite.count, by: 4) {
            composite[index] = 0
            composite[index + 1] = 255
            composite[index + 2] = 255
            composite[index + 3] = 255
        }

        func convert(_ value: UInt8, colorSpace: ColorSpace) -> UInt8 {
            if colorSpace == SRGBColorSpace {
                let c = Float(value) / 256
                let linear = c < 0.04045 ? c * 0.0773993808 : Foundation.pow(c * 0.9478672986 + 0.0521327014, 2.4)
                return UInt8(clamping: Int((linear * 256).rounded()))
            }
            return value
        }

        if let metalnessImage, let self {
            let pixels = try (metalnessImage).rgbaBytes(width: width, height: height)
            for index in stride(from: 0, to: composite.count, by: 4) {
                composite[index + 2] = convert(pixels[index + 2], colorSpace: self.colorSpace)
            }
        }

        if let roughnessImage, let roughnessMap {
            let pixels = try (roughnessImage).rgbaBytes(width: width, height: height)
            for index in stride(from: 0, to: composite.count, by: 4) {
                composite[index + 1] = convert(pixels[index + 1], colorSpace: roughnessMap.colorSpace)
            }
        }

        let image = try (composite).makeRGBAImage(width: width, height: height)
        let texture = Texture(.cgImage(image))
        if let reference {
            texture.name = reference.name
            texture.flipY = reference.flipY
            texture.wrapS = reference.wrapS
            texture.wrapT = reference.wrapT
            texture.magFilter = reference.magFilter
            texture.minFilter = reference.minFilter
            texture.repeat = reference.repeat
            texture.offset = reference.offset
            texture.center = reference.center
            texture.rotation = reference.rotation
            texture.channel = reference.channel
            texture.colorSpace = NoColorSpace
        }
        return texture
    }
}
