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

    @objc(TSWPersonGenerator)
    public final class TSWPersonGenerator: NSObject {
        let value = PersonGenerator()
        public override init() { super.init() }
        @objc public var height: Float {
            get { value.parameters.height }
            set { value.setHeight(newValue) }
        }
        @objc(build:) public func build(_ placements: [TSWMatrix4]) -> TSWGroup {
            TSWGroup(group: value.build(placements.map(\.value)))
        }
        @objc public func dispose() { value.dispose() }
    }
#endif
