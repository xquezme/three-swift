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

    @objc(TSWCSMShader)
    public final class TSWCSMShader: NSObject {
        @objc public static var lightsFragment: String { CSMShader.lightsFragment }
        @objc public static var shader: [String: String] { CSMShader.shader }
        @objc(lightMaterialWithDefines:) public static func lightMaterial(_ defines: [String: String]) -> TSWMaterial {
            TSWMaterial(material: CSMShader.lightMaterial(defines))
        }
    }
#endif
