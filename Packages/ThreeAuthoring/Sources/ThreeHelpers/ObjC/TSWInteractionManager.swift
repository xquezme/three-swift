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

    @objc(TSWInteractionManager)
    public final class TSWInteractionManager: NSObject {
        let value = InteractionManager()
        public override init() { super.init() }
        @objc public var objectCount: Int { value.objects.count }
        @objc(add:) public func add(_ object: TSWObject3D) { value.add(object.object) }
        @objc(remove:) public func remove(_ object: TSWObject3D) { value.remove(object.object) }
        @objc(connectWithRenderer:camera:) public func connect(
            renderer: TSWOffscreenRenderer,
            camera: TSWPerspectiveCamera,
        ) {
            guard let renderer = renderer.renderer else { return }
            value.connect(renderer: renderer, camera: camera.camera)
        }
        @objc(setViewportWidth:height:) public func setViewport(width: Float, height: Float) {
            value.viewportSize = Vector2(width, height)
        }
        @objc public func update() { value.update() }
        @objc public func disconnect() { value.disconnect() }
    }
#endif
