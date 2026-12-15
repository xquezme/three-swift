import CoreGraphics
import CoreText
import Foundation
import ImageIO
import Metal
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeRenderMetal
import ThreeTextures
import UniformTypeIdentifiers

@MainActor
enum AppIconRenderer {
    struct Spec {
        let name: String
        let backgroundTop: (CGFloat, CGFloat, CGFloat)
        let backgroundBottom: (CGFloat, CGFloat, CGFloat)
        let objectColor: Int
        let geometry: () -> BufferGeometry
        let rotation: (Float, Float, Float)
        let metalness: Float
        let roughness: Float
        let clearcoat: Float
    }

    static let specs: [Spec] = [
        Spec(
            name: "TechDemo",
            backgroundTop: (0.04, 0.42, 0.47),
            backgroundBottom: (0.01, 0.09, 0.12),
            objectColor: 0x25d8e8,
            geometry: { TorusKnotGeometry(0.76, 0.23, 180, 36) },
            rotation: (0.42, 0.65, 0.12),
            metalness: 0.78,
            roughness: 0.2,
            clearcoat: 0.35,
        ),
        Spec(
            name: "Showcase",
            backgroundTop: (0.13, 0.33, 0.75),
            backgroundBottom: (0.02, 0.06, 0.2),
            objectColor: 0x5c8fff,
            geometry: { SphereGeometry(0.86, 64, 40) },
            rotation: (0.25, -0.45, 0.08),
            metalness: 0.25,
            roughness: 0.16,
            clearcoat: 1,
        ),
        Spec(
            name: "Gallery",
            backgroundTop: (0.42, 0.2, 0.68),
            backgroundBottom: (0.1, 0.04, 0.22),
            objectColor: 0xb36cff,
            geometry: { TorusGeometry(0.72, 0.3, 40, 96) },
            rotation: (0.78, 0.35, 0.2),
            metalness: 0.55,
            roughness: 0.22,
            clearcoat: 0.6,
        ),
        Spec(
            name: "ObjCShowcase",
            backgroundTop: (0.72, 0.32, 0.1),
            backgroundBottom: (0.16, 0.05, 0.01),
            objectColor: 0xffa04a,
            geometry: { RoundedBoxGeometry(1.25, 1.25, 1.25, segments: 4, radius: 0.22) },
            rotation: (0.32, 0.58, 0.05),
            metalness: 0.5,
            roughness: 0.24,
            clearcoat: 0.5,
        ),
    ]

    static func generateAll(to directory: URL) async throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        for spec in specs {
            let readback = try await render(spec)
            guard let icon = makeRoundedIcon(readback) else { throw AppIconError.pngWriteFailed }
            let standard = try scaledImage(icon, width: 1024, height: 1024)
            try writeCGImagePNG(standard, to: directory.appendingPathComponent("\(spec.name).png"))
            try writeCGImagePNG(
                try scaledImage(icon, width: 512, height: 512),
                to: directory.appendingPathComponent("\(spec.name)@1x.png"),
            )
            try writeCGImagePNG(
                standard,
                to: directory.appendingPathComponent("\(spec.name)@2x.png"),
            )
            try writeCGImagePNG(
                icon,
                to: directory.appendingPathComponent("\(spec.name)@3x.png"),
            )
            try writeICNS(from: icon, to: directory.appendingPathComponent("\(spec.name).icns"))
        }
    }

    private static func makeRoundedIcon(_ readback: MetalReadback) -> CGImage? {
        guard let source = makeCGImage(readback) else { return nil }
        let size = readback.width
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard
            let context = CGContext(
                data: nil,
                width: size,
                height: size,
                bitsPerComponent: 8,
                bytesPerRow: size * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
            )
        else { return nil }
        let inset = CGFloat(size) * 0.035
        let rect = CGRect(x: 0, y: 0, width: size, height: size).insetBy(dx: inset, dy: inset)
        let radius = rect.width * 0.225
        context.addPath(CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
        context.clip()
        context.interpolationQuality = .high
        context.draw(source, in: CGRect(x: 0, y: 0, width: size, height: size))
        return context.makeImage()
    }

    private static func writeICNS(from image: CGImage, to url: URL) throws {
        let iconset = FileManager.default.temporaryDirectory
            .appendingPathComponent("AppIcon-\(UUID().uuidString).iconset", isDirectory: true)
        try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: iconset) }
        let entries: [(String, Int)] = [
            ("icon_16x16.png", 16),
            ("icon_16x16@2x.png", 32),
            ("icon_32x32.png", 32),
            ("icon_32x32@2x.png", 64),
            ("icon_128x128.png", 128),
            ("icon_128x128@2x.png", 256),
            ("icon_256x256.png", 256),
            ("icon_256x256@2x.png", 512),
            ("icon_512x512.png", 512),
            ("icon_512x512@2x.png", 1024),
        ]
        for (name, pixels) in entries {
            let scaled = try scaledImage(image, width: pixels, height: pixels)
            try writeCGImagePNG(scaled, to: iconset.appendingPathComponent(name))
        }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
        process.arguments = ["-c", "icns", iconset.path, "-o", url.path]
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { throw AppIconError.pngWriteFailed }
    }

    private static func scaledImage(_ image: CGImage, width: Int, height: Int) throws -> CGImage {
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
        else { throw AppIconError.pngWriteFailed }
        context.interpolationQuality = .high
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let scaled = context.makeImage() else { throw AppIconError.pngWriteFailed }
        return scaled
    }

    static func render(_ spec: Spec, size: Int = 1536) async throws -> MetalReadback {
        let scene = Scene()
        scene.background = makeBackgroundTexture(
            size: size,
            top: spec.backgroundTop,
            bottom: spec.backgroundBottom,
        )

        let camera = PerspectiveCamera(30, 1, 0.1, 40)
        camera.position.set(0, 0, 8.2)
        camera.lookAt(0, 0, 0)

        let material = MeshPhysicalMaterial(parameters: .init(color: spec.objectColor))
        material.metalness = spec.metalness
        material.roughness = spec.roughness
        material.clearcoat = spec.clearcoat
        material.clearcoatRoughness = 0.08

        let object = Mesh(spec.geometry(), material)
        object.position.set(0, 0.72, 0)
        object.rotation.set(spec.rotation.0, spec.rotation.1, spec.rotation.2)
        scene.add(object)

        let textMaterial = MeshBasicMaterial(
            parameters: .init(
                transparent: true,
                depthWrite: false,
                map: makeTextTexture(text: "Three.swift", size: size),
            )
        )
        let text = Mesh(PlaneGeometry(4.0, 1.0), textMaterial)
        text.position.set(0, -1.12, 1)
        scene.add(text)

        let key = DirectionalLight(0xfff3e6, 3.6)
        key.position.set(5, 7, 7)
        scene.add(key)

        let fill = PointLight(0x9bc8ff, 38, 0, 2)
        fill.position.set(-4.5, 2.8, 5)
        scene.add(fill)

        let rim = PointLight(0xffa55c, 30, 0, 2)
        rim.position.set(4.5, -2.8, 3)
        scene.add(rim)

        scene.add(HemisphereLight(0xc9dcff, 0x161922, 0.75))
        scene.add(AmbientLight(0xffffff, 0.12))

        var parameters = MetalRenderer.Parameters(antialias: true)
        parameters.premultipliedAlpha = false
        let renderer = try MetalRenderer(offscreenWidth: size, offscreenHeight: size, parameters: parameters)
        defer { renderer.dispose() }
        renderer.toneMapping = .acesFilmic
        renderer.toneMappingExposure = 1.18
        renderer.render(scene, camera)
        return try await renderer.readPixels()
    }

    private static func makeBackgroundTexture(
        size: Int,
        top: (CGFloat, CGFloat, CGFloat),
        bottom: (CGFloat, CGFloat, CGFloat),
    ) -> CanvasTexture {
        let canvas = CGContextCanvas(width: size, height: size)
        canvas.withContext { context in
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let colors =
                [
                    CGColor(srgbRed: top.0, green: top.1, blue: top.2, alpha: 1),
                    CGColor(srgbRed: bottom.0, green: bottom.1, blue: bottom.2, alpha: 1),
                ] as CFArray
            if let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0, 1]) {
                context.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: 0, y: size),
                    end: CGPoint(x: 0, y: 0),
                    options: [],
                )
            }
            let glowColors =
                [
                    CGColor(red: 1, green: 1, blue: 1, alpha: 0.2),
                    CGColor(red: 1, green: 1, blue: 1, alpha: 0),
                ] as CFArray
            if let glow = CGGradient(colorsSpace: colorSpace, colors: glowColors, locations: [0, 1]) {
                context.drawRadialGradient(
                    glow,
                    startCenter: CGPoint(x: Double(size) * 0.5, y: Double(size) * 0.68),
                    startRadius: 0,
                    endCenter: CGPoint(x: Double(size) * 0.5, y: Double(size) * 0.68),
                    endRadius: Double(size) * 0.55,
                    options: [],
                )
            }
        }
        let texture = CanvasTexture(canvas)
        texture.colorSpace = SRGBColorSpace
        texture.generateMipmaps = false
        texture.minFilter = LinearFilter
        texture.magFilter = LinearFilter
        return texture
    }

    private static func makeTextTexture(text: String, size: Int) -> CanvasTexture {
        let width = size * 2
        let height = size / 2
        let canvas = CGContextCanvas(width: width, height: height)
        canvas.withContext { context in
            context.clear(CGRect(x: 0, y: 0, width: width, height: height))
            let font = CTFontCreateWithName("HelveticaNeue-Bold" as CFString, CGFloat(height) * 0.58, nil)
            let attributes: [NSAttributedString.Key: Any] = [
                NSAttributedString.Key(rawValue: kCTFontAttributeName as String): font,
                NSAttributedString.Key(rawValue: kCTForegroundColorAttributeName as String):
                    CGColor(red: 1, green: 1, blue: 1, alpha: 1),
            ]
            let attributed = NSAttributedString(string: text, attributes: attributes)
            let line = CTLineCreateWithAttributedString(attributed)
            let bounds = CTLineGetBoundsWithOptions(line, .useOpticalBounds)
            context.textPosition = CGPoint(
                x: (CGFloat(width) - bounds.width) / 2 - bounds.minX,
                y: (CGFloat(height) - bounds.height) / 2 - bounds.minY,
            )
            CTLineDraw(line, context)
        }
        let texture = CanvasTexture(canvas)
        texture.colorSpace = SRGBColorSpace
        texture.generateMipmaps = false
        texture.minFilter = LinearFilter
        texture.magFilter = LinearFilter
        return texture
    }

    static func writeCGImagePNG(_ image: CGImage, to url: URL) throws {
        guard
            let destination = CGImageDestinationCreateWithURL(
                url as CFURL,
                UTType.png.identifier as CFString,
                1,
                nil,
            )
        else { throw AppIconError.pngWriteFailed }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else { throw AppIconError.pngWriteFailed }
    }
}

@MainActor
enum AppIconError: Error, CustomStringConvertible {
    case pngWriteFailed

    var description: String {
        switch self {
        case .pngWriteFailed: "Failed to write icon image"
        }
    }
}

@MainActor
private func makeCGImage(_ readback: MetalReadback) -> CGImage? {
    let data = Data(readback.pixels) as CFData
    guard
        let provider = CGDataProvider(data: data),
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)
    else { return nil }
    return CGImage(
        width: readback.width,
        height: readback.height,
        bitsPerComponent: 8,
        bitsPerPixel: 32,
        bytesPerRow: readback.width * 4,
        space: colorSpace,
        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
        provider: provider,
        decode: nil,
        shouldInterpolate: false,
        intent: .defaultIntent,
    )
}
