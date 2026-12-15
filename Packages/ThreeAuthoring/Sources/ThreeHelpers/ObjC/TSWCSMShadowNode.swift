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

    @objc(TSWCSMShadowNodeOptions)
    public final class TSWCSMShadowNodeOptions: NSObject {
        var value = CSMShadowNode.Options()
        public override init() { super.init() }
        @objc public var cascades: Int {
            get { value.cascades }
            set { value.cascades = newValue }
        }
        @objc public var maxFar: Float {
            get { value.maxFar }
            set { value.maxFar = newValue }
        }
        @objc public var mode: TSWCSMMode {
            get { TSWCSMMode(value: value.mode) }
            set { value.mode = newValue.value }
        }
        @objc public var lightMargin: Float {
            get { value.lightMargin }
            set { value.lightMargin = newValue }
        }
    }

    @objc(TSWCSMShadowNode)
    public final class TSWCSMShadowNode: NSObject {
        private let node: CSMShadowNode
        @objc(initWithLight:options:) public init(light: TSWDirectionalLight, options: TSWCSMShadowNodeOptions) {
            node = CSMShadowNode(light: light.object as! DirectionalLight, data: options.value)
            super.init()
        }
        @objc public var cascades: Int { node.cascades }
        @objc public var maxFar: Float { node.maxFar }
        @objc public var mode: TSWCSMMode { TSWCSMMode(value: node.mode) }
        @objc public var fade: Bool {
            get { node.fade }
            set { node.fade = newValue }
        }
        @objc public var breaks: [Float] { node.breaks }
        @objc public var lightCount: Int { node.lights.count }
        @objc public var frustumCount: Int { node.frustums.count }
        @objc(setupCamera:) public func setup(camera: TSWPerspectiveCamera) { node.setup(camera: camera.camera) }
        @objc public func updateFrustums() { node.updateFrustums() }
        @objc public func dispose() { node.dispose() }
    }
#endif
