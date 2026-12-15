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

    @objc(TSWSculptor)
    @MainActor
    public final class TSWSculptor: NSObject {
        private let sculptor: Sculptor

        @objc(initWithMesh:camera:) public init(mesh: TSWMesh, camera: TSWObject3D) {
            let cameraObject = (camera.object as? Camera) ?? PerspectiveCamera()
            self.sculptor = Sculptor(mesh: mesh.mesh, camera: cameraObject)
            super.init()
        }

        @objc public var enabled: Bool {
            get { sculptor.enabled }
            set { sculptor.enabled = newValue }
        }
        @objc public var tool: String {
            get { sculptor.getTool() }
            set { sculptor.setTool(newValue) }
        }
        @objc public var size: Float {
            get { sculptor.getSize() }
            set { sculptor.setSize(newValue) }
        }
        @objc public var strength: Float {
            get { sculptor.getStrength() }
            set { sculptor.setStrength(newValue) }
        }
        @objc public var negative: Bool {
            get { sculptor.getNegative() }
            set { sculptor.setNegative(newValue) }
        }
        @objc public var detail: Float {
            get { sculptor.getDetail() }
            set { sculptor.setDetail(newValue) }
        }
        @objc public var isSculpting: Bool { sculptor.isSculpting() }
        @objc public var hasHit: Bool { sculptor.hasHit() }
        @objc public var worldRadius: Float { sculptor.getWorldRadius() }
        @objc(setViewportX:y:width:height:) public func setViewport(
            x: Double,
            y: Double,
            width: Double,
            height: Double,
        ) {
            sculptor.setViewportRect(Rect2(x: Float(x), y: Float(y), width: Float(width), height: Float(height)))
        }
        @objc public func beginStroke() { sculptor.beginStroke() }
        @objc public func endStroke() { sculptor.endStroke() }
        @objc public func disconnect() { sculptor.disconnect() }
        @objc public func dispose() { sculptor.dispose() }
    }
#endif
