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

    @objc(TSWCSMHelper)
    public final class TSWCSMHelper: TSWObject3D {
        private var helper: CSMHelper { object as! CSMHelper }
        public override init() { super.init(object: CSMHelper()) }
        @objc(initWithCSM:) public init(csm: TSWCSM) {
            super.init(object: CSMHelper(csm: csm.csm))
        }
        @objc public var displayFrustum: Bool {
            get { helper.displayFrustum }
            set { helper.displayFrustum = newValue }
        }
        @objc public var displayPlanes: Bool {
            get { helper.displayPlanes }
            set { helper.displayPlanes = newValue }
        }
        @objc public var displayShadowBounds: Bool {
            get { helper.displayShadowBounds }
            set { helper.displayShadowBounds = newValue }
        }
        @objc public var cascadeLineCount: Int { helper.cascadeLines.count }
        @objc public var cascadePlaneCount: Int { helper.cascadePlanes.count }
        @objc public var shadowLineCount: Int { helper.shadowLines.count }
        @objc public func updateVisibility() { helper.updateVisibility() }
        @objc public func update() { helper.update() }
        @objc public func dispose() { helper.dispose() }
    }
#endif
