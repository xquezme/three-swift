#if THREE_SWIFT_OBJC
    import Foundation
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWSubsurfaceScatteringShader)
    public final class TSWSubsurfaceScatteringShader: NSObject {
        var value: SubsurfaceScatteringShader
        public override init() {
            value = SubsurfaceScatteringShader()
            super.init()
        }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
        @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
    }
#endif
