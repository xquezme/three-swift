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

    @objc(TSWSSRShader)
    public final class TSWSSRShader: NSObject {
        let value = SSRShader()
        public override init() { super.init() }
        @objc public var name: String { value.name }
        @objc public var defines: [String: String] { value.defines }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
    }

    @objc(TSWSSRDepthShader)
    public final class TSWSSRDepthShader: NSObject {
        let value = SSRDepthShader()
        public override init() { super.init() }
        @objc public var name: String { value.name }
        @objc public var defines: [String: String] { value.defines }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
    }

    @objc(TSWSSRBlurShader)
    public final class TSWSSRBlurShader: NSObject {
        let value = SSRBlurShader()
        public override init() { super.init() }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
    }

    @objc(TSWGTAOShader)
    public final class TSWGTAOShader: NSObject {
        let value = GTAOShader()
        public override init() { super.init() }
        @objc public var name: String { value.name }
        @objc public var defines: [String: String] { value.defines }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
    }

    @objc(TSWGTAODepthShader)
    public final class TSWGTAODepthShader: NSObject {
        let value = GTAODepthShader()
        public override init() { super.init() }
        @objc public var name: String { value.name }
        @objc public var defines: [String: String] { value.defines }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
    }

    @objc(TSWGTAOBlendShader)
    public final class TSWGTAOBlendShader: NSObject {
        let value = GTAOBlendShader()
        public override init() { super.init() }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
    }
#endif
