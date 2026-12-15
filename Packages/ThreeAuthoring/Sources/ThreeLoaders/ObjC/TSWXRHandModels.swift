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

    @objc(TSWXRHandModel)
    public final class TSWXRHandModel: NSObject {
        let value: XRHandModel
        init(value: XRHandModel) {
            self.value = value
            super.init()
        }
        @objc public var childCount: Int { value.children.count }
        @objc public var hasMesh: Bool { value.mesh != nil }
    }

    @objc(TSWXRHandPrimitiveModel)
    public final class TSWXRHandPrimitiveModel: NSObject {
        let value: XRHandPrimitiveModel
        init(value: XRHandPrimitiveModel) {
            self.value = value
            super.init()
        }
        @objc public var jointCount: Int { value.joints.count }
        @objc public var instanceCount: Int { value.handMesh.count }
        @objc public func updateMesh() { value.updateMesh() }
    }

    @objc(TSWXRHandMeshModel)
    public final class TSWXRHandMeshModel: NSObject {
        let value: XRHandMeshModel
        init(value: XRHandMeshModel) {
            self.value = value
            super.init()
        }
        @objc public var boneCount: Int { value.bones.count }
        @objc public func updateMesh() { value.updateMesh() }
    }

    @objc(TSWXRHandModelFactory)
    public final class TSWXRHandModelFactory: NSObject {
        let value: XRHandModelFactory
        init(value: XRHandModelFactory) {
            self.value = value
            super.init()
        }
        @objc(initWithPath:) public convenience init(path: String) {
            let factory = XRHandModelFactory()
            _ = factory.setPath(path)
            self.init(value: factory)
        }
        @objc public var path: String? { value.path }
        @objc(setPath:) public func setPath(_ path: String) { _ = value.setPath(path) }
    }
#endif
