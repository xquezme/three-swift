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

    @objc(TSWMaskPass)
    public final class TSWMaskPass: TSWPass {
        private var maskPass: MaskPass { pass as! MaskPass }

        @objc(initWithScene:camera:)
        public init(scene: TSWScene, camera: TSWObject3D) {
            let cameraObject = (camera.object as? Camera) ?? PerspectiveCamera()
            super.init(pass: MaskPass(scene: scene.scene, camera: cameraObject))
        }

        @objc public var inverse: Bool {
            get { maskPass.inverse }
            set { maskPass.inverse = newValue }
        }
    }

    @objc(TSWClearMaskPass)
    public final class TSWClearMaskPass: TSWPass {
        @objc public init() {
            super.init(pass: ClearMaskPass())
        }
    }
#endif
