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

    @objc(TSWConvexHull)
    public final class TSWConvexHull: NSObject {
        let value = ConvexHull()
        public override init() { super.init() }
        @objc public var tolerance: Float {
            get { value.tolerance }
            set { value.tolerance = newValue }
        }
        @objc public var faceCount: Int { value.faces.count }
        @objc public var vertexCount: Int { value.vertices.count }
        @objc public var faces: [TSWFace] { value.faces.map(TSWFace.init(value:)) }
        @objc public var vertices: [TSWVertexNode] { value.vertices.map(TSWVertexNode.init(value:)) }
        @objc(setFromPoints:) @discardableResult public func setFromPoints(_ points: [TSWVector3]) -> TSWConvexHull {
            value.setFromPoints(points.map(\.value))
            return self
        }
        @objc(setFromObject:) @discardableResult public func setFromObject(_ object: TSWObject3D) -> TSWConvexHull {
            value.setFromObject(object.object)
            return self
        }
        @objc(containsPoint:) public func containsPoint(_ point: TSWVector3) -> Bool {
            value.containsPoint(point.value)
        }
        @objc(intersectRay:target:) public func intersectRay(_ ray: TSWRay, target: TSWVector3) -> TSWVector3? {
            var out = Vector3()
            guard value.intersectRay(ray.value, &out) != nil else { return nil }
            target.value = out
            return target
        }
        @objc(intersectsRay:) public func intersectsRay(_ ray: TSWRay) -> Bool {
            value.intersectsRay(ray.value)
        }
        @objc public func makeEmpty() { value.makeEmpty() }
    }
#endif
