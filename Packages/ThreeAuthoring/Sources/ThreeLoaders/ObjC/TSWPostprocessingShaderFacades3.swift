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

    @objc(TSWTriangleBlurShader)
    public final class TSWTriangleBlurShader: NSObject {
        var value: TriangleBlurShader
        public override init() {
            value = TriangleBlurShader()
            super.init()
        }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
        @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
    }

    @objc(TSWUnpackDepthRGBAShader)
    public final class TSWUnpackDepthRGBAShader: NSObject {
        var value: UnpackDepthRGBAShader
        public override init() {
            value = UnpackDepthRGBAShader()
            super.init()
        }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
        @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
    }

    @objc(TSWVelocityShader)
    public final class TSWVelocityShader: NSObject {
        var value: VelocityShader
        public override init() {
            value = VelocityShader()
            super.init()
        }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
        @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
    }

    @objc(TSWVerticalBlurShader)
    public final class TSWVerticalBlurShader: NSObject {
        var value: VerticalBlurShader
        public override init() {
            value = VerticalBlurShader()
            super.init()
        }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
        @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
    }

    @objc(TSWVerticalTiltShiftShader)
    public final class TSWVerticalTiltShiftShader: NSObject {
        var value: VerticalTiltShiftShader
        public override init() {
            value = VerticalTiltShiftShader()
            super.init()
        }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
        @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
    }

    @objc(TSWVignetteShader)
    public final class TSWVignetteShader: NSObject {
        var value: VignetteShader
        public override init() {
            value = VignetteShader()
            super.init()
        }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
        @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
    }

    @objc(TSWVolumeShader)
    public final class TSWVolumeShader: NSObject {
        public override init() { super.init() }
        @objc public var name: String { VolumeShader.volumeRenderShader1.name }
        @objc public var vertexShader: String { VolumeShader.vertexShader }
        @objc public var fragmentShader: String { VolumeShader.fragmentShader }
        @objc public var uniformNames: [String] { VolumeShader.uniforms.keys.sorted() }
    }

    @objc(TSWWaterRefractionShader)
    public final class TSWWaterRefractionShader: NSObject {
        var value: WaterRefractionShader
        public override init() {
            value = WaterRefractionShader()
            super.init()
        }
        @objc public var name: String { value.name }
        @objc public var vertexShader: String { value.vertexShader }
        @objc public var fragmentShader: String { value.fragmentShader }
        @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
    }

    @objc(TSWLoaderUtils)
    public final class TSWLoaderUtils: NSObject {
        @objc(extractUrlBase:) public static func extractUrlBase(_ url: String) -> String {
            LoaderUtils.extractUrlBase(url)
        }
        @objc(resolveURL:path:) public static func resolveURL(_ url: String, _ path: String) -> String {
            LoaderUtils.resolveURL(url, path)
        }
        @objc(decodeText:mimeType:) public static func decodeText(_ data: Data, mimeType: String) -> String {
            LoaderUtils.decodeText(data, mimeType)
        }
    }

    @objc(TSWAnimationUtils)
    public final class TSWAnimationUtils: NSObject {
        @objc(getKeyframeOrder:) public static func getKeyframeOrder(_ times: [Float]) -> [NSNumber] {
            AnimationUtils.getKeyframeOrder(times).map { NSNumber(value: $0) }
        }
    }

    @objc(TSWAnimationClipCreator)
    public final class TSWAnimationClipCreator: NSObject {
        @objc(createRotationAnimation:axis:) public static func createRotationAnimation(
            _ period: Float,
            axis: String,
        ) -> TSWAnimationClip {
            TSWAnimationClip(clip: AnimationClipCreator.CreateRotationAnimation(period, axis))
        }
        @objc(createScaleAxisAnimation:axis:) public static func createScaleAxisAnimation(
            _ period: Float,
            axis: String,
        ) -> TSWAnimationClip {
            TSWAnimationClip(clip: AnimationClipCreator.CreateScaleAxisAnimation(period, axis))
        }
        @objc(createShakeAnimation:shakeScale:) public static func createShakeAnimation(
            _ duration: Float,
            shakeScale: TSWVector3,
        ) -> TSWAnimationClip {
            TSWAnimationClip(clip: AnimationClipCreator.CreateShakeAnimation(duration, shakeScale.value))
        }
        @objc(createVisibilityAnimation:) public static func createVisibilityAnimation(
            _ duration: Float
        ) -> TSWAnimationClip {
            TSWAnimationClip(clip: AnimationClipCreator.CreateVisibilityAnimation(duration))
        }
    }

    @objc(TSWUniformsGroup)
    public final class TSWUniformsGroup: NSObject {
        let value = UniformsGroup()
        public override init() { super.init() }
        @objc public var name: String {
            get { value.name }
            set { value.name = newValue }
        }
        @objc public var uniformCount: Int { value.uniforms.count }
        @objc(addUniform:) public func addUniform(_ uniform: TSWUniform) {
            if let u = uniform.uniform {
                value.add(u)
            } else {
                let created = Uniform(0.0)
                uniform.uniform = created
                value.add(created)
            }
        }
        @objc(removeUniform:) public func removeUniform(_ uniform: TSWUniform) {
            if let u = uniform.uniform { value.remove(u) }
        }
        @objc(clear) public func clear() {
            for u in value.uniforms { value.remove(u) }
        }
        @objc public func dispose() { value.dispose() }
    }
#endif
