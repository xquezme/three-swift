import Foundation
import ThreeMacros

/// A render target backed by array texture storage.
///
/// ```js
/// const target = new THREE.ArrayRenderTarget( 32, 32, 4 );
/// ```
///
/// ```swift
/// let target = ArrayRenderTarget(32, 32, 4)
/// ```
@ThreeFlag("isArrayRenderTarget")
public final class ArrayRenderTarget: RenderTarget {
    public init(
        _ width: Int = 1,
        _ height: Int = 1,
        _ depth: Int = 1,
        _ options: Options = Options(),
    ) {
        super.init(width, height, options, depthTexture: nil)
        self.depth = depth
        for index in textures.indices {
            let attachment = RenderTargetTexture(
                width: width,
                height: height,
                depth: depth,
                isData3DTexture: false,
            )
            attachment.isArrayTexture = true
            attachment.renderTarget = self
            textures[index] = attachment
        }
        applyOptions(options)
    }

    public override func clone() -> ArrayRenderTarget {
        let copy = ArrayRenderTarget(width, height, depth)
        return copy.copy(self)
    }
}
