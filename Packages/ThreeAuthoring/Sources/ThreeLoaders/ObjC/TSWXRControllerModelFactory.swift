#if THREE_SWIFT_OBJC
    import Foundation
    import ThreeLoaders
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeCurves
    import ThreeMaterials
    import ThreeTextures
    import ThreeCodecs
    import ThreeCore
    import ThreeMath

    @objc(TSWXRControllerMotionController)
    public final class TSWXRControllerMotionController: NSObject {
        let controller: XRControllerMotionController?
        public override init() {
            controller = nil
            super.init()
        }
        init(controller: XRControllerMotionController) {
            self.controller = controller
            super.init()
        }
        @objc public var profile: String { controller?.profile ?? "" }
        @objc public var assetPath: String { controller?.assetPath ?? "" }
        @objc public var handedness: TSWWebXRHandedness {
            TSWWebXRHandedness(value: controller?.xrInputSource.handedness ?? .none)
        }
    }

    @objc(TSWXRControllerModel)
    public final class TSWXRControllerModel: TSWObject3D {
        private var model: XRControllerModel { object as! XRControllerModel }
        public override init() { super.init(object: XRControllerModel()) }
        init(model: XRControllerModel) { super.init(object: model) }
        @objc public var motionController: TSWXRControllerMotionController? {
            model.motionController.map { TSWXRControllerMotionController(controller: $0) }
        }
        @objc public func setEnvironmentMap(_ map: AnyObject?) { model.setEnvironmentMap(map as? Texture) }
    }

    @objc(TSWXRControllerModelFactory)
    public final class TSWXRControllerModelFactory: NSObject {
        let factory: XRControllerModelFactory
        public override init() {
            factory = XRControllerModelFactory()
            super.init()
        }
        @objc public var path: String { factory.path }
        @objc public func setPath(_ path: String) -> TSWXRControllerModelFactory {
            factory.setPath(path)
            return self
        }
        @objc(createControllerModelController:) public func createControllerModel(
            controller: TSWObject3D
        ) -> TSWXRControllerModel {
            let space = (controller.object as? WebXRControllerSpace) ?? WebXRControllerSpace()
            let model = factory.createControllerModel(controller: space)
            return TSWXRControllerModel(model: model)
        }
    }
#endif
