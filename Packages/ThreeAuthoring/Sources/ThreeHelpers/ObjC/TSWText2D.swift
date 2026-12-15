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

    @objc(TSWText2D)
    @MainActor
    public final class TSWText2D: NSObject {
        @objc(createTextWithMessage:height:) public static func createText(_ message: String, height: Float) -> TSWMesh
        {
            TSWMesh(mesh: Mesh(text: message, height: height))
        }
    }
#endif
