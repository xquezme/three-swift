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

    @objc(TSWMD2CharacterComplex)
    public final class TSWMD2CharacterComplex: NSObject {
        let value = MD2CharacterComplex()
        public override init() { super.init() }
        @objc public var scale: Float {
            get { value.scale }
            set { value.scale = newValue }
        }
        @objc public var animationFPS: Float {
            get { value.animationFPS }
            set { value.animationFPS = newValue }
        }
        @objc public var maxSpeed: Float {
            get { value.maxSpeed }
            set { value.maxSpeed = newValue }
        }
        @objc public var walkSpeed: Float {
            get { value.walkSpeed }
            set { value.walkSpeed = newValue }
        }
        @objc public var crouchSpeed: Float {
            get { value.crouchSpeed }
            set { value.crouchSpeed = newValue }
        }
        @objc public var speed: Float {
            get { value.speed }
            set { value.speed = newValue }
        }
        @objc public var bodyOrientation: Float {
            get { value.bodyOrientation }
            set { value.bodyOrientation = newValue }
        }
        @objc public var activeAnimation: String? { value.activeAnimation }
        @objc public var oldAnimation: String? { value.oldAnimation }
        @objc public var root: TSWObject3D { TSWObject3D(object: value.root) }
        @objc public func enableShadows(_ enable: Bool) { value.enableShadows(enable) }
        @objc public func setVisible(_ enable: Bool) { value.setVisible(enable) }
        @objc(setPlaybackRate:) public func setPlaybackRate(_ rate: Float) { value.setPlaybackRate(rate) }
        @objc(setWireframe:) public func setWireframe(_ wireframeEnabled: Bool) { value.setWireframe(wireframeEnabled) }
        @objc(setSkin:) public func setSkin(_ index: Int) { value.setSkin(index) }
        @objc(setWeapon:) public func setWeapon(_ index: Int) { value.setWeapon(index) }
        @objc(setAnimation:) public func setAnimation(_ animationName: String) { value.setAnimation(animationName) }
        @objc(updateDelta:) public func update(_ delta: Float) { value.update(delta) }
        @objc(updateBehaviors) public func updateBehaviors() { value.updateBehaviors() }
        @objc(updateMovementModelDelta:) public func updateMovementModel(_ delta: Float) {
            value.updateMovementModel(delta)
        }
        @objc(sharePartsWith:) public func shareParts(_ original: TSWMD2CharacterComplex) {
            value.shareParts(original.value)
        }
    }
#endif
