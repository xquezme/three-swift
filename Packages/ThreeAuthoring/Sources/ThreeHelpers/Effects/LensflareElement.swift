import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath
import ThreeTextures

/// A single flare element used by lens flare effects.
///
/// ```js
/// lensflare.addElement( new LensflareElement( textureFlare0, 512, 0 ) );
/// ```
///
/// ```swift
/// let element = LensflareElement(texture: textureFlare0, size: 512, distance: 0)
/// ```
public final class LensflareElement {
    /// The flare texture.
    public var texture: Texture
    /// The flare size in pixels.
    public var size: Float
    /// The distance from the light source along the flare axis.
    public var distance: Float
    /// The flare tint color.
    public var color: Color

    /// Creates a lens flare element.
    public init(texture: Texture, size: Float = 0, distance: Float = 0, color: Color = Color(0xffffff)) {
        self.texture = texture
        self.size = size
        self.distance = distance
        self.color = color
    }
}
