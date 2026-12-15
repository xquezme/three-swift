#if THREE_SWIFT_OBJC
    import CoreGraphics
    import Foundation
    import ThreeObjects
    import ThreeGeometries
    import ThreeMaterials
    import ThreeTextures
    import ThreeCore
    import ThreeMath

    @objc(TSWLODLevel)
    public final class TSWLODLevel: NSObject {
        let level: LOD.Level
        public override init() {
            level = LOD.Level(object: Object3D(), distance: 0)
            super.init()
        }
        init(level: LOD.Level) {
            self.level = level
            super.init()
        }
        @objc public var object: TSWObject3D { TSWObject3D(object: level.object) }
        @objc public var distance: Float { level.distance }
        @objc public var hysteresis: Float { level.hysteresis }
    }
#endif
