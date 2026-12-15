#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWMathUtils)
    public final class TSWMathUtils: NSObject {
        @objc public static func generateUUID() -> String { MathUtils.generateUUID() }
        @objc public static func clamp(_ value: Float, min: Float, max: Float) -> Float {
            MathUtils.clamp(value, min, max)
        }
        @objc public static func euclideanModulo(_ n: Float, m: Float) -> Float {
            MathUtils.euclideanModulo(n, m)
        }
        @objc public static func lerp(_ x: Float, y: Float, t: Float) -> Float {
            MathUtils.lerp(x, y, t)
        }
        @objc public static func degToRad(_ degrees: Float) -> Float {
            MathUtils.degToRad(degrees)
        }
        @objc public static func radToDeg(_ radians: Float) -> Float {
            MathUtils.radToDeg(radians)
        }
        @objc public static func smoothstep(_ x: Float, min: Float, max: Float) -> Float {
            MathUtils.smoothstep(x, min, max)
        }
        @objc public static func randFloat(low: Float, high: Float) -> Float {
            MathUtils.randFloat(low, high)
        }
    }

    @objc(TSWRawShaderMaterial)
    public final class TSWRawShaderMaterial: TSWMaterial {
        private var rawMaterial: RawShaderMaterial { material as! RawShaderMaterial }
        @objc public override init() {
            super.init(material: RawShaderMaterial())
        }
        @objc public init(vertexShader: String, fragmentShader: String) {
            super.init(material: RawShaderMaterial())
            rawMaterial.vertexShader = vertexShader
            rawMaterial.fragmentShader = fragmentShader
        }
        @objc public var vertexShader: String {
            get { rawMaterial.vertexShader }
            set { rawMaterial.vertexShader = newValue }
        }
        @objc public var fragmentShader: String {
            get { rawMaterial.fragmentShader }
            set { rawMaterial.fragmentShader = newValue }
        }
    }

    @objc(TSWUniform)
    public final class TSWUniform: NSObject {
        var uniform: Uniform?
        public override init() { super.init() }
        init(uniform: Uniform) {
            self.uniform = uniform
            super.init()
        }
        @objc public var floatValue: Float {
            get { (uniform?.value as? Float) ?? 0 }
            set { uniform?.value = newValue }
        }
        @objc public var vector3Value: TSWVector3? {
            get { (uniform?.value as? Vector3).map(TSWVector3.init(value:)) }
            set {
                if let newValue { uniform?.value = newValue.value }
            }
        }
        @objc public var textureValue: TSWTexture? {
            get { (uniform?.value as? Texture).map(TSWTexture.init(texture:)) }
            set {
                if let newValue { uniform?.value = newValue.texture }
            }
        }
        @objc public func getValue() -> Any? {
            uniform?.value
        }
        @objc public func setValue(_ value: Any) {
            uniform?.set(value)
        }
    }
#endif
