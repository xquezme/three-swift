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

    @objc(TSWLensflare)
    public final class TSWLensflare: TSWObject3D {
        public override init() { super.init(object: Lensflare()) }
        private var flare: Lensflare { object as! Lensflare }
        @objc public var isLensflare: Bool { flare.isLensflare }
        @objc public var elementCount: Int { flare.elements.count }
        @objc(addElement:) public func addElement(_ element: TSWLensflareElement) {
            flare.addElement(element.value)
        }
        @objc public func dispose() { flare.dispose() }
    }
#endif
