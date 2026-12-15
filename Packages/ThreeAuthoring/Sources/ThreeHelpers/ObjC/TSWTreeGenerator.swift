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

    @objc(TSWTreeGenerator)
    public final class TSWTreeGenerator: NSObject {
        let value: TreeGenerator
        public override init() {
            value = TreeGenerator()
            super.init()
        }
        @objc(initWithMaterial:) public init(material: TSWMaterial) {
            value = TreeGenerator(material: material.material)
            super.init()
        }
        @objc public var seed: Float {
            get { value.parameters.seed }
            set { value.setSeed(newValue) }
        }
        @objc public var levels: Int {
            get { value.parameters.levels }
            set { value.setLevels(newValue) }
        }
        @objc public var trunkLength: Float {
            get { value.parameters.trunkLength }
            set { value.setTrunkLength(newValue) }
        }
        @objc public var trunkRadius: Float {
            get { value.parameters.trunkRadius }
            set { value.setTrunkRadius(newValue) }
        }
        @objc public var radialSegments: Int {
            get { value.parameters.radialSegments }
            set { value.setRadialSegments(newValue) }
        }
        @objc public var minLength: Float {
            get { value.parameters.minLength }
            set { value.setMinLength(newValue) }
        }
        @objc public func build() -> TSWMesh { TSWMesh(mesh: value.build()) }
    }
#endif
