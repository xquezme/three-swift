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

    @objc(TSWLightProbeGridNode)
    public final class TSWLightProbeGridNode: NSObject {
        public let value: LightProbeGridNode

        public init(light: LightProbeGrid) {
            self.value = LightProbeGridNode(light)
            super.init()
        }

        @objc public var priority: Int {
            get { value.priority }
            set { value.priority = newValue }
        }

        @objc public var isLightProbeGridNode: Bool { value.isLightProbeGridNode }
    }
#endif
