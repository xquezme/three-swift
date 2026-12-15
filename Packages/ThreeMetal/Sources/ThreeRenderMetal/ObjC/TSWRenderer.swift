#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import Metal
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

    @objc(TSWRenderer)
    public final class TSWRenderer: NSObject {
        let renderer: MetalRenderer
        init(renderer: MetalRenderer) {
            self.renderer = renderer
            super.init()
        }
        @objc public var toneMapping: Int {
            get { renderer.toneMapping.rawValue }
            set { renderer.toneMapping = ToneMapping(rawValue: newValue) ?? .noToneMapping }
        }
        @objc public var toneMappingExposure: Float {
            get { renderer.toneMappingExposure }
            set { renderer.toneMappingExposure = newValue }
        }
        @objc public var shadowMapEnabled: Bool {
            get { renderer.shadowMap.enabled }
            set { renderer.shadowMap.enabled = newValue }
        }
        @objc public var clearColorHex: UInt32 {
            get { UInt32(renderer.getClearColor().getHex()) }
            set { renderer.setClearColor(Color(Int(newValue)), alpha: renderer.getClearAlpha()) }
        }
        @objc public var clearAlpha: Float {
            get { renderer.getClearAlpha() }
            set { renderer.setClearAlpha(newValue) }
        }
        @objc(sizeWidth:height:) public func setSize(width: Int, height: Int) {
            renderer.setSize(width: width, height: height)
        }
        @objc(setClearColorHex:alpha:) public func setClearColor(_ hex: UInt32, alpha: Float) {
            renderer.setClearColor(Color(Int(hex)), alpha: alpha)
        }
        @objc(renderScene:camera:) public func render(_ scene: TSWScene, camera: TSWObject3D) {
            guard let cameraObject = camera.object as? Camera else { return }
            renderer.render(scene.scene, cameraObject)
        }
        @objc public func clear() { renderer.clear() }
        @objc public func flush() { renderer.flush() }
        @objc public var deviceName: String { renderer.device.name }
        @objc public var renderedFrameCount: Int { renderer.renderedFrameCount }
        @objc public var geometryUploadCount: Int { renderer.geometryUploadCount }
        @objc public var textureUploadCount: Int { renderer.textureUploadCount }
        @objc public var shaderLibraryCompilationCount: Int { renderer.shaderLibraryCompilationCount }
        @objc public var pipelineCompilationCount: Int { renderer.pipelineCompilationCount }
        @objc public var bufferAllocationCount: Int { renderer.bufferAllocationCount }
        @objc public var synchronousGPUWaitCount: Int { renderer.synchronousGPUWaitCount }
        @objc public var isCapturing: Bool { renderer.isCapturing }
        @objc public func stopCapture() { renderer.stopCapture() }
        @objc public func dispose() { renderer.dispose() }
    }

    extension TSWMetalHost {
        @objc public var renderer: TSWRenderer? {
            guard let host = mirrorHost else { return nil }
            return TSWRenderer(renderer: host.renderer)
        }
    }
#endif
