#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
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

    @objc(TSWSSAOPass)
    public final class TSWSSAOPass: NSObject {
        let value: SSAOPass
        @objc(initWithScene:camera:width:height:kernelSize:) public init(
            scene: TSWScene,
            camera: TSWPerspectiveCamera,
            width: Int,
            height: Int,
            kernelSize: Int,
        ) {
            value = SSAOPass(
                scene: scene.scene,
                camera: camera.camera,
                width: width,
                height: height,
                kernelSize: kernelSize,
            )
            super.init()
        }
        @objc public var kernelRadius: Float {
            get { value.kernelRadius }
            set { value.kernelRadius = newValue }
        }
        @objc public var minDistance: Float {
            get { value.minDistance }
            set { value.minDistance = newValue }
        }
        @objc public var maxDistance: Float {
            get { value.maxDistance }
            set { value.maxDistance = newValue }
        }
        @objc public var output: Int {
            get { value.output }
            set { value.output = newValue }
        }
        @objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int) {
            value.setSize(width: width, height: height)
        }
        @objc public func dispose() { value.dispose() }
    }

    @objc(TSWSAOPass)
    public final class TSWSAOPass: NSObject {
        let value: SAOPass
        @objc(initWithScene:camera:width:height:) public init(
            scene: TSWScene,
            camera: TSWPerspectiveCamera,
            width: Int,
            height: Int,
        ) {
            value = SAOPass(
                scene: scene.scene,
                camera: camera.camera,
                resolution: Vector2(Float(width), Float(height)),
            )
            super.init()
        }
        @objc public var output: Int {
            get { value.output.rawValue }
            set { value.output = SAOPass.Output(rawValue: newValue) ?? .beauty }
        }
        @objc public var saoIntensity: Float {
            get { value.params.saoIntensity }
            set { value.params.saoIntensity = newValue }
        }
        @objc public var kernelRadius: Float {
            get { value.params.saoKernelRadius }
            set { value.params.saoKernelRadius = newValue }
        }
        @objc public var blur: Bool {
            get { value.params.saoBlur }
            set { value.params.saoBlur = newValue }
        }
        @objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int) {
            value.setSize(width: width, height: height)
        }
        @objc public func dispose() { value.dispose() }
    }

    @objc(TSWGTAOPass)
    public final class TSWGTAOPass: NSObject {
        let value: GTAOPass
        @objc(initWithScene:camera:width:height:) public init(
            scene: TSWScene,
            camera: TSWPerspectiveCamera,
            width: Int,
            height: Int,
        ) {
            value = GTAOPass(scene: scene.scene, camera: camera.camera, width: width, height: height)
            super.init()
        }
        @objc public var output: Int {
            get { value.output }
            set { value.output = newValue }
        }
        @objc public var blendIntensity: Float {
            get { value.blendIntensity }
            set { value.blendIntensity = newValue }
        }
        @objc public var pdRings: Float {
            get { value.pdRings }
            set { value.pdRings = newValue }
        }
        @objc public var pdSamples: Int {
            get { value.pdSamples }
            set { value.pdSamples = newValue }
        }
        @objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int) {
            value.setSize(width: width, height: height)
        }
        @objc public func dispose() { value.dispose() }
    }
#endif
