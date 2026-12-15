#if THREE_SWIFT_OBJC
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

    @objc(TSWProgressiveLightMap)
    public final class TSWProgressiveLightMap: NSObject {
        private let value: ProgressiveLightMap
        @objc(initWithRenderer:resolution:) public init?(renderer: TSWOffscreenRenderer, resolution: Int) {
            guard let renderer = renderer.renderer else { return nil }
            value = ProgressiveLightMap(renderer: renderer, res: resolution)
            super.init()
        }
        @objc public var resolution: Int { value.res }
        @objc public var firstUpdate: Bool { value.firstUpdate }
        @objc public var buffer1Active: Bool { value.buffer1Active }
        @objc public var containerCount: Int { value.lightMapContainers.count }
        @objc(addObjectsToLightMap:) public func addObjectsToLightMap(_ objects: [TSWObject3D]) {
            value.addObjectsToLightMap(objects.map { $0.object })
        }
        @objc(updateCamera:) public func update(camera: TSWPerspectiveCamera) {
            value.update(camera: camera.camera)
        }
        @objc(showDebugLightmapVisible:) public func showDebugLightmap(_ visible: Bool) {
            value.showDebugLightmap(visible)
        }
        @objc public func dispose() { value.dispose() }
    }
#endif
