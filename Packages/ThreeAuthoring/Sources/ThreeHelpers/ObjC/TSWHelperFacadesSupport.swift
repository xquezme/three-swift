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

    extension DirectionalLight {
        func tswWrapDirectionalLight() -> TSWDirectionalLight {
            let wrapper = TSWDirectionalLight()
            wrapper.object = self
            return wrapper
        }
    }

    extension Line {
        func tswWrapLine() -> TSWLine {
            let wrapper = TSWLine(
                geometry: TSWGeometry(geometry: self.geometry),
                material: TSWMaterial(material: self.material),
            )
            wrapper.object = self
            return wrapper
        }
    }

    extension Points {
        func tswWrapPoints() -> TSWPoints {
            let wrapper = TSWPoints(
                geometry: TSWGeometry(geometry: self.geometry),
                material: TSWMaterial(material: self.material),
            )
            wrapper.object = self
            return wrapper
        }
    }

    extension InstancedMesh {
        func tswWrapInstancedMesh() -> TSWInstancedMesh {
            let wrapper = TSWInstancedMesh(
                geometry: TSWGeometry(geometry: self.geometry),
                material: TSWMaterial(material: self.material),
                count: self.count,
            )
            wrapper.object = self
            return wrapper
        }
    }

    @objc(TSWLUTParameters)
    public final class TSWLUTParameters: TSWColorGradingParams {
        override init(storage: ColorGradingParams) { super.init(storage: storage) }
        public override init() { super.init() }
    }

    @objc(TSWColorGradingParameters)
    public final class TSWColorGradingParameters: TSWColorGradingParams {
        override init(storage: ColorGradingParams) { super.init(storage: storage) }
        public override init() { super.init() }
    }

    @objc(TSWInspectorTabController)
    public final class TSWInspectorTabController: NSObject {
        public override init() { super.init() }
    }

    @objc(TSWProfilerInspectorHost)
    public final class TSWProfilerInspectorHost: NSObject {
        public override init() { super.init() }
    }

    @objc(TSWTSLGraphMaterialFunction)
    public final class TSWTSLGraphMaterialFunction: NSObject {
        var storage: ((NodeMaterial) -> Void)?
        init(storage: @escaping ((NodeMaterial) -> Void)) {
            self.storage = storage
            super.init()
        }
        public override init() {
            storage = nil
            super.init()
        }
        @objc(applyMaterial:) public func apply(_ material: AnyObject) {
            if let material = material as? NodeMaterial, let storage {
                storage(material)
            }
        }
    }
#endif
