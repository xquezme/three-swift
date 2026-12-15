import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

/// A lens flare mesh variant with the Three.js `LensflareMesh` type name.
///
/// ```js
/// const flare = new LensflareMesh();
/// flare.addElement( new LensflareElement( texture, 512, 0 ) );
/// ```
///
/// ```swift
/// let flare = LensflareMesh()
/// flare.addElement(LensflareElement(texture: texture, size: 512, distance: 0))
/// ```
public final class LensflareMesh: Lensflare {
    /// Whether this object is a lens flare mesh.
    public let isLensflareMesh: Bool = true

    public required init() {
        super.init()
        type = "LensflareMesh"
    }
}
