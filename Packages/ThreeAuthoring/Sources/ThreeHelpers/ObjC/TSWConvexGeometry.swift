#if THREE_SWIFT_OBJC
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

    @objc(TSWConvexGeometry)
    public final class TSWConvexGeometry: NSObject {
        let geometry: ConvexGeometry
        public override init() {
            geometry = ConvexGeometry()
            super.init()
        }
        @objc(initWithPoints:) public init(points: [TSWVector3]) {
            geometry = ConvexGeometry(points.map(\.value))
            super.init()
        }
        @objc(setFromPoints:) public func setFromPoints(_ points: [TSWVector3]) {
            geometry.setFromPoints(points.map(\.value))
        }
        @objc public var geometryWrapper: TSWGeometry { TSWGeometry(geometry: geometry) }
        @objc public var vertexCount: Int { geometry.attributes[.position]?.count ?? 0 }
    }
#endif
