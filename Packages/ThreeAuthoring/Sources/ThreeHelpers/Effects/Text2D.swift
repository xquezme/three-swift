import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeTextures

#if os(macOS)
    import AppKit
#elseif os(iOS)
    import UIKit
#endif

@MainActor
extension Mesh {
    /// Creates a textured text plane for XR scenes.
    ///
    /// ```js
    /// const label = createText( 'Hello', 0.2 );
    /// ```
    ///
    /// ```swift
    /// let label = Mesh(text: "Hello", height: 0.2)
    /// ```
    public convenience init(text message: String, height: Float = 0.5) {
        let content = Mesh.makeTextContent(message, height: height)
        self.init(content.geometry, content.material)
        self.name = message
    }

    private static func makeTextContent(
        _ message: String,
        height: Float,
    ) -> (geometry: PlaneGeometry, material: MeshBasicMaterial) {
        let fontSize: Float = 100
        var rgba: [UInt8]
        var width: Int
        var pixelHeight: Int
        #if os(macOS)
            let font = NSFont(name: "Arial", size: CGFloat(fontSize)) ?? NSFont.systemFont(ofSize: CGFloat(fontSize))
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: NSColor.white,
            ]
            let size = (message as NSString).size(withAttributes: attributes)
            let textWidth = Swift.max(1, Int(Foundation.ceil(size.width)))
            let textHeight = Int(fontSize)
            let image = NSImage(size: NSSize(width: textWidth, height: textHeight))
            image.lockFocus()
            NSColor.clear.set()
            NSRect(x: 0, y: 0, width: textWidth, height: textHeight).fill()
            (message as NSString).draw(
                at: NSPoint(x: 0, y: Swift.max(0, (CGFloat(textHeight) - size.height) * 0.5)),
                withAttributes: attributes,
            )
            image.unlockFocus()
            var proposed = NSRect(x: 0, y: 0, width: textWidth, height: textHeight)
            if let cgImage = image.cgImage(forProposedRect: &proposed, context: nil, hints: nil) {
                width = cgImage.width
                pixelHeight = cgImage.height
                rgba = [UInt8](repeating: 0, count: width * pixelHeight * 4)
                rgba.withUnsafeMutableBytes { rawBuffer in
                    if let context = CGContext(
                        data: rawBuffer.baseAddress,
                        width: width,
                        height: pixelHeight,
                        bitsPerComponent: 8,
                        bytesPerRow: width * 4,
                        space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
                    ) {
                        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: pixelHeight))
                    }
                }
            } else {
                width = textWidth
                pixelHeight = textHeight
                rgba = [UInt8](repeating: 0, count: width * pixelHeight * 4)
            }
        #elseif os(iOS)
            let font = UIFont(name: "Arial", size: CGFloat(fontSize)) ?? UIFont.systemFont(ofSize: CGFloat(fontSize))
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: UIColor.white,
            ]
            let size = (message as NSString).size(withAttributes: attributes)
            let textWidth = Swift.max(1, Int(Foundation.ceil(size.width)))
            let textHeight = Int(fontSize)
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: textWidth, height: textHeight))
            let image = renderer.image { context in
                UIColor.clear.setFill()
                context.fill(CGRect(x: 0, y: 0, width: textWidth, height: textHeight))
                (message as NSString).draw(
                    at: CGPoint(x: 0, y: Swift.max(0, (CGFloat(textHeight) - size.height) * 0.5)),
                    withAttributes: attributes,
                )
            }
            if let cgImage = image.cgImage {
                width = cgImage.width
                pixelHeight = cgImage.height
                rgba = [UInt8](repeating: 0, count: width * pixelHeight * 4)
                rgba.withUnsafeMutableBytes { rawBuffer in
                    if let context = CGContext(
                        data: rawBuffer.baseAddress,
                        width: width,
                        height: pixelHeight,
                        bitsPerComponent: 8,
                        bytesPerRow: width * 4,
                        space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
                    ) {
                        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: pixelHeight))
                    }
                }
            } else {
                width = textWidth
                pixelHeight = textHeight
                rgba = [UInt8](repeating: 0, count: width * pixelHeight * 4)
            }
        #else
            width = Swift.max(1, message.count * 50)
            pixelHeight = Int(fontSize)
            rgba = [UInt8](repeating: 0, count: width * pixelHeight * 4)
        #endif
        let pixelWidth = Swift.max(1, width)
        let resolvedHeight = Swift.max(1, pixelHeight)
        let texture = DataTexture(
            TypedArray.uint8(rgba),
            pixelWidth,
            resolvedHeight,
            RGBAFormat,
            UnsignedByteType,
            UVMapping,
            ClampToEdgeWrapping,
            ClampToEdgeWrapping,
            LinearFilter,
            LinearMipmapLinearFilter,
            1,
            SRGBColorSpace,
        )
        texture.flipY = true
        texture.needsUpdate = true
        let material = MeshBasicMaterial()
        material.color = Color(0xffffff)
        material.side = DoubleSide
        material.map = texture
        material.transparent = true
        let aspect = Float(pixelWidth) / Float(resolvedHeight)
        return (PlaneGeometry(height * aspect, height), material)
    }
}
