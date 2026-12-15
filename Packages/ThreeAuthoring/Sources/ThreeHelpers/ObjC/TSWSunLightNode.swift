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

    @objc(TSWSunLightNode)
    public final class TSWSunLightNode: NSObject {
        let value: SunLightNode
        @objc(initWithLight:) public init(light: TSWObject3D) {
            let sunLight = light.object as! SunLight
            value = SunLightNode(light: sunLight)
            super.init()
        }
        @objc public var colorR: Float { value.colorNode.r }
        @objc public var colorG: Float { value.colorNode.g }
        @objc public var colorB: Float { value.colorNode.b }
        @objc public func setupShadowNode() -> TSWSunShadowNode { TSWSunShadowNode(value: value.setupShadowNode()) }
        @objc public func setupDirectDirection() -> TSWVector3 { TSWVector3(value: value.setupDirect().lightDirection) }
    }

    @objc(TSWSunShadowNode)
    public final class TSWSunShadowNode: NSObject {
        let value: SunShadowNode
        init(value: SunShadowNode) {
            self.value = value
            super.init()
        }
        @objc public var cascadeCount: Int { value.cascadeCount }
        @objc public var maxFar: Float { value.maxFar }
        @objc public func setup(_ scene: TSWScene) { value.setup(scene.scene) }
        @objc public func vsmPass() { value.vsmPass() }
    }

    @objc(TSWSunShadowFunction)
    public final class TSWSunShadowFunction: NSObject {
        @objc(sunShadowWithLight:) public static func sunShadow(light: TSWObject3D) -> TSWSunShadowNode {
            TSWSunShadowNode(value: (light.object as! SunLight).sunShadow())
        }
    }
#endif
