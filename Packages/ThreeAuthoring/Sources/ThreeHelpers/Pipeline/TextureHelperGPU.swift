import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeTextures

/// Displays a texture as a debug plane or box with a node-compatible API.
///
/// ```js
/// const helper = new TextureHelperGPU( texture, 2, 1 );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = TextureHelperGPU(texture, width: 2, height: 1)
/// scene.add(helper)
/// ```
public final class TextureHelperGPU: TextureHelper {
    public override init(_ texture: Texture, width: Float = 1, height: Float = 1, depth: Float = 1) {
        super.init(texture, width: width, height: height, depth: depth)
    }

    public required init() {
        fatalError("Use init(_:width:height:depth:)")
    }
}
