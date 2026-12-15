import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeRenderMetal

/// Renders a scene into a character-cell ASCII frame.
///
/// ```js
/// const effect = new AsciiEffect( renderer, ' .:-=+*#%@' );
/// effect.render( scene, camera );
/// ```
///
/// ```swift
/// let effect = AsciiEffect(renderer: renderer)
/// effect.render(scene: scene, camera: camera)
/// let frame = effect.lastFrame
/// ```
public final class AsciiEffect {
    /// ASCII rendering options.
    public struct Options: Sendable {
        /// The fraction of the frame size used for the character grid.
        public var resolution: Float = 0.15
        /// The scale divider applied to the character grid density.
        public var scale: Float = 1
        /// Whether to invert the luminance mapping.
        public var invert: Bool = false
        public init() {}
    }

    public let renderer: MetalRenderer
    public let charSet: String
    public let options: Options
    public private(set) var lastFrame: String = ""
    public private(set) var width: Int = 0
    public private(set) var height: Int = 0
    private var target: MetalRenderTarget?

    public init(renderer: MetalRenderer, charSet: String = " .:-=+*#%@", options: Options = Options()) {
        self.renderer = renderer
        self.charSet = charSet.isEmpty ? " " : charSet
        self.options = options
    }

    /// Resizes the renderer and target frame.
    public func setSize(_ width: Int, _ height: Int) {
        self.width = Swift.max(1, width)
        self.height = Swift.max(1, height)
        renderer.setSize(width: self.width, height: self.height)
        target = try? MetalRenderTarget(width: self.width, height: self.height)
    }

    /// Renders the scene and converts the frame into ASCII characters.
    public func render(scene: Scene, camera: Camera) {
        if target == nil {
            setSize(width > 0 ? width : 64, height > 0 ? height : 64)
        }
        guard let target else { return }
        let previousTarget = renderer.renderTarget
        renderer.setRenderTarget(target)
        renderer.render(scene, camera)
        renderer.setRenderTarget(previousTarget)
        guard let readback = try? renderer.readRenderTargetPixels(target) else { return }
        let pixels = readback.pixels
        let columns = Swift.max(
            1,
            Int((Float(readback.width) * options.resolution / Swift.max(options.scale, 0.001)).rounded()),
        )
        let rows = Swift.max(
            1,
            Int((Float(readback.height) * options.resolution * 0.5 / Swift.max(options.scale, 0.001)).rounded()),
        )
        let characters = Array(charSet)
        var output = ""
        output.reserveCapacity(columns * rows + rows)
        let cellWidth = Float(readback.width) / Float(columns)
        let cellHeight = Float(readback.height) / Float(rows)
        for row in 0..<rows {
            for column in 0..<columns {
                let x = Swift.min(readback.width - 1, Swift.max(0, Int((Float(column) + 0.5) * cellWidth)))
                let y = Swift.min(readback.height - 1, Swift.max(0, Int((Float(row) + 0.5) * cellHeight)))
                let index = (y * readback.width + x) * 4
                if index + 2 < pixels.count {
                    let luminance =
                        (0.2126 * Float(pixels[index]) + 0.7152 * Float(pixels[index + 1]) + 0.0722
                            * Float(pixels[index + 2])) / 255
                    let normalized = options.invert ? 1 - luminance : luminance
                    let charIndex = Swift.min(
                        characters.count - 1,
                        Swift.max(0, Int(normalized * Float(characters.count - 1))),
                    )
                    output.append(characters[charIndex])
                }
            }
            output.append("\n")
        }
        lastFrame = output
    }

    /// Releases the internal render target.
    public func dispose() {
        target?.texture.dispose()
        target = nil
        lastFrame = ""
    }
}
