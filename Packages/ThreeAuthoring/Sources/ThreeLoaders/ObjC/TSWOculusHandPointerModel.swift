#if THREE_SWIFT_OBJC
    import CoreGraphics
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

    @objc(TSWOculusHandPointerModel)
    public final class TSWOculusHandPointerModel: NSObject {
        let value: OculusHandPointerModel
        init(value: OculusHandPointerModel) {
            self.value = value
            super.init()
        }
        @objc public var isPinched: Bool { value.isPinched() }
        @objc public var isAttached: Bool {
            get { value.isAttached() }
            set { value.setAttached(newValue) }
        }
        @objc(setCursorDistance:) public func setCursor(_ distance: Float) { value.setCursor(distance) }
        @objc public func dispose() { value.dispose() }
    }
#endif
