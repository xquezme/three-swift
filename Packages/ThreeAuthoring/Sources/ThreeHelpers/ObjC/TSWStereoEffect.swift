#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeHelpers
    import ThreeAnimation
    import ThreeAudio
    import ThreeControls
    import ThreeCurves
    import ThreeNodes
    import ThreeRenderMetal
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWStereoEffect)
    public final class TSWStereoEffect: NSObject {
        private let effect: StereoEffect
        @objc(initWithRenderer:) public init?(renderer: TSWOffscreenRenderer) {
            guard let renderer = renderer.renderer else { return nil }
            effect = StereoEffect(renderer: renderer)
            super.init()
        }
        @objc(setEyeSeparation:) public func setEyeSeparation(_ value: Float) { effect.setEyeSeparation(value) }
        @objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int) { effect.setSize(width, height) }
        @objc(renderScene:camera:) public func render(scene: TSWScene, camera: TSWPerspectiveCamera) {
            effect.render(scene: scene.scene, camera: camera.camera)
        }
    }
#endif
