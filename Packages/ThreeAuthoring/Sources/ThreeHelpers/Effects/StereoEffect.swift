import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeRenderMetal

/// Renders a scene stereoscopically with a left and right eye camera.
///
/// ```js
/// const effect = new StereoEffect( renderer );
/// effect.setEyeSeparation( 0.064 );
/// effect.render( scene, camera );
/// ```
///
/// ```swift
/// let effect = StereoEffect(renderer: renderer)
/// effect.setEyeSeparation(0.064)
/// effect.render(scene: scene, camera: camera)
/// ```
public struct StereoEffect {
    private let renderer: MetalRenderer
    private let stereo = StereoCamera()

    public init(renderer: MetalRenderer) {
        self.renderer = renderer
        stereo.aspect = 0.5
    }

    /// Sets the inter-ocular eye separation.
    public func setEyeSeparation(_ eyeSeparation: Float) {
        stereo.eyeSep = eyeSeparation
    }

    /// Resizes the renderer canvas.
    public func setSize(_ width: Int, _ height: Int) {
        renderer.setSize(width: width, height: height)
    }

    /// Updates the stereo cameras and renders both eyes.
    public func render(scene: Scene, camera: PerspectiveCamera) {
        scene.updateMatrixWorld()
        if camera.parent == nil {
            camera.updateMatrixWorld()
        }
        stereo.update(camera)
        let previousAutoClear = renderer.autoClear
        renderer.autoClear = previousAutoClear
        renderer.render(scene, stereo.cameraL)
        renderer.render(scene, stereo.cameraR)
    }
}
