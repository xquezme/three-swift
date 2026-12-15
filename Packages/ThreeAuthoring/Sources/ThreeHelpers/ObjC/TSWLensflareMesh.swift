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

    @objc(TSWLensflareMesh)
    public final class TSWLensflareMesh: TSWObject3D {
        private var flare: LensflareMesh { object as! LensflareMesh }
        public override init() { super.init(object: LensflareMesh()) }
        @objc public var isLensflareMesh: Bool { flare.isLensflareMesh }
        @objc public var elementCount: Int { flare.elements.count }
        @objc(addElement:) public func addElement(_ element: TSWLensflareElement) { flare.addElement(element.value) }
        @objc public func dispose() { flare.dispose() }
    }
#endif
