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

    @objc(TSWLightMapper)
    public final class TSWLightMapper: NSObject {
        private let value: LightMapper
        @objc(initWithRenderer:size:) public init?(renderer: TSWOffscreenRenderer, size: Int) {
            guard let renderer = renderer.renderer else { return nil }
            value = LightMapper(renderer: renderer, size: size)
            super.init()
        }
        @objc public var size: Int { value.size }
        @objc public var samples: Int { value.samples }
        @objc public var texture: TSWTexture { TSWTexture(texture: value.texture) }
        @objc(addObjects:) public func addObjects(_ objects: [TSWMesh]) {
            value.addObjects(objects.map(\.mesh))
        }
        @objc(updateWithSamples:) public func update(_ samples: Int) { value.update(samples: samples) }
        @objc public func reset() { value.reset() }
        @objc public func dispose() { value.dispose() }
    }
#endif
