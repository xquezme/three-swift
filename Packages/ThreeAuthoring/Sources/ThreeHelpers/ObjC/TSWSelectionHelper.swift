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

    @objc(TSWSelectionHelper)
    public final class TSWSelectionHelper: NSObject {
        private let value: SelectionHelper
        @objc(initWithRenderer:cssClassName:) public init?(renderer: TSWOffscreenRenderer, cssClassName: String) {
            guard let renderer = renderer.renderer else { return nil }
            value = SelectionHelper(renderer: renderer, cssClassName: cssClassName)
            super.init()
        }
        @objc public var isDown: Bool { value.isDown }
        @objc public var enabled: Bool {
            get { value.enabled }
            set { value.enabled = newValue }
        }
        @objc(onSelectStartX:y:) public func onSelectStart(_ x: Float, _ y: Float) { value.onSelectStart(x, y) }
        @objc(onSelectMoveX:y:) public func onSelectMove(_ x: Float, _ y: Float) { value.onSelectMove(x, y) }
        @objc public func onSelectEnd() { value.onSelectEnd() }
        @objc public var startPoint: TSWVector2 { TSWVector2(value: value.startPoint) }
        @objc public func selectionRect() -> [Float] {
            let rect = value.selectionRect()
            return [rect.x, rect.y, rect.z, rect.w]
        }
        @objc public func dispose() { value.dispose() }
    }
#endif
