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

    @objc(TSWViewHelper)
    public final class TSWViewHelper: TSWObject3D {
        public override init() { super.init(object: ViewHelper(camera: PerspectiveCamera())) }
        @objc(initWithCamera:) public init(camera: TSWPerspectiveCamera) {
            super.init(object: ViewHelper(camera: camera.camera))
        }
        private var helper: ViewHelper { object as! ViewHelper }
        @objc public var isViewHelper: Bool { helper.isViewHelper }
        @objc public var animating: Bool { helper.animating }
        @objc public var labelFont: String {
            get { helper.labelFont }
            set { helper.labelFont = newValue }
        }
        @objc public var labelRadius: Float {
            get { helper.labelRadius }
            set { helper.labelRadius = newValue }
        }
        @objc(setLabelsX:y:z:) public func setLabels(_ x: String, _ y: String, _ z: String) {
            helper.setLabels(x, y, z)
        }
        @objc(setLabelStyleFont:color:radius:) public func setLabelStyle(font: String, color: TSWColor, radius: Float) {
            helper.setLabelStyle(font: font, color: color.value, radius: radius)
        }
        @objc(handleClickX:y:) public func handleClick(_ x: Float, _ y: Float) -> Bool { helper.handleClick(x, y) }
        @objc(updateDelta:) public func update(delta: Float) { helper.update(delta: delta) }
        @objc(renderWithRenderer:) public func render(renderer: TSWOffscreenRenderer) {
            guard let metal = renderer.renderer else { return }
            helper.render(renderer: metal)
        }
        @objc public func dispose() { helper.dispose() }
    }
#endif
