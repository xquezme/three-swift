#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreePostprocessing
    import ThreePostprocessing
    import ThreeAnimation
    import ThreeHelpers
    import ThreeRenderMetal
    import ThreeNodes
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWOutlinePass)
    public final class TSWOutlinePass: NSObject {
        let value: OutlinePass
        @objc(initWithWidth:height:scene:camera:) public init(
            width: Float,
            height: Float,
            scene: TSWScene,
            camera: TSWPerspectiveCamera,
        ) {
            value = OutlinePass(resolution: Vector2(width, height), scene: scene.scene, camera: camera.camera)
            super.init()
        }
        @objc public var edgeStrength: Float {
            get { value.edgeStrength }
            set { value.edgeStrength = newValue }
        }
        @objc public var edgeThickness: Float {
            get { value.edgeThickness }
            set { value.edgeThickness = newValue }
        }
        @objc public var edgeGlow: Float {
            get { value.edgeGlow }
            set { value.edgeGlow = newValue }
        }
        @objc public var pulsePeriod: Float {
            get { value.pulsePeriod }
            set { value.pulsePeriod = newValue }
        }
        @objc public var downSampleRatio: Float {
            get { value.downSampleRatio }
            set { value.downSampleRatio = newValue }
        }
        @objc public var usePatternTexture: Bool {
            get { value.usePatternTexture }
            set { value.usePatternTexture = newValue }
        }
        @objc(setSelectedObjects:) public func setSelectedObjects(_ objects: [TSWObject3D]) {
            value.selectedObjects = objects.map(\.object)
        }
        @objc(setSizeWidth:height:) public func setSize(width: Int, height: Int) {
            value.setSize(width: width, height: height)
        }
        @objc public func dispose() { value.dispose() }
    }
#endif
