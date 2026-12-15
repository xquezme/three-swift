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

    @objc(TSWAsciiEffect)
    public final class TSWAsciiEffect: NSObject {
        private let value: AsciiEffect
        @objc(initWithRenderer:charSet:) public init?(renderer: TSWOffscreenRenderer, charSet: String) {
            guard let renderer = renderer.renderer else { return nil }
            value = AsciiEffect(renderer: renderer, charSet: charSet)
            super.init()
        }
        @objc public var lastFrame: String { value.lastFrame }
        @objc public var resolution: Float { value.options.resolution }
        @objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int) { value.setSize(width, height) }
        @objc(renderScene:camera:) public func render(scene: TSWScene, camera: TSWPerspectiveCamera) {
            value.render(scene: scene.scene, camera: camera.camera)
        }
        @objc public func dispose() { value.dispose() }
    }
#endif
