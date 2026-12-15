#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWLDrawConditionalLineMaterial)
    public final class TSWLDrawConditionalLineMaterial: NSObject {
        let material = LDrawConditionalLineMaterial()
        public override init() { super.init() }
        @objc(initWithColor:opacity:) public init(color: TSWColor, opacity: Float) {
            material.color = color.value
            material.opacity = opacity
            super.init()
        }
        @objc public var isLDrawConditionalLineMaterial: Bool { material.isLDrawConditionalLineMaterial }
        @objc public var type: String { material.type.rawValue }
        @objc public var color: TSWColor {
            get { TSWColor(value: material.color) }
            set { material.color = newValue.value }
        }
        @objc public var opacity: Float {
            get { material.opacity }
            set { material.opacity = newValue }
        }
        @objc public var vertexShader: String { material.vertexShader }
        @objc public var fragmentShader: String { material.fragmentShader }
    }
#endif
