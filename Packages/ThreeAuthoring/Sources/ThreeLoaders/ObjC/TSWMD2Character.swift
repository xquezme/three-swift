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

    @objc(TSWMD2Character)
    @MainActor
    public final class TSWMD2Character: NSObject {
        private let value = MD2Character()
        public override init() { super.init() }
        @objc public var scale: Float {
            get { value.scale }
            set { value.scale = newValue }
        }
        @objc public var animationFPS: Float {
            get { value.animationFPS }
            set { value.animationFPS = newValue }
        }
        @objc public var root: TSWObject3D { TSWObject3D(object: value.root) }
        @objc public var activeAnimationClipName: String? { value.activeAnimationClipName }
        @objc(setPlaybackRate:) public func setPlaybackRate(_ rate: Float) { value.setPlaybackRate(rate) }
        @objc(setWireframe:) public func setWireframe(_ wireframeEnabled: Bool) { value.setWireframe(wireframeEnabled) }
        @objc(setSkin:) public func setSkin(_ index: Int) { value.setSkin(index) }
        @objc(setWeapon:) public func setWeapon(_ index: Int) { value.setWeapon(index) }
        @objc(setAnimation:) public func setAnimation(_ clipName: String) { value.setAnimation(clipName) }
        @objc public func update(_ delta: Float) { value.update(delta) }
        @objc(loadPartsWithBaseURL:body:skins:weaponFiles:weaponSkins:completion:)
        public func loadParts(
            baseUrl: String,
            body: String,
            skins: [String],
            weaponFiles: [String],
            weaponSkins: [String],
            completion: @escaping (NSError?) -> Void,
        ) {
            let weapons = zip(weaponFiles, weaponSkins).map { MD2Character.WeaponConfig(file: $0.0, skin: $0.1) }
            let config = MD2Character.Config(baseUrl: baseUrl, body: body, skins: skins, weapons: weapons)
            Task { @MainActor in
                do {
                    try await value.loadParts(config)
                    completion(nil)
                } catch {
                    completion(error as NSError)
                }
            }
        }
    }
#endif
