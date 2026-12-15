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

    @objc(TSWMeshletGeometryData)
    public final class TSWMeshletGeometryData: NSObject {
        let value: MeshletGeometryData
        init(value: MeshletGeometryData) {
            self.value = value
            super.init()
        }
        @objc public var chunkCount: Int { value.chunkCount }
        @objc public var stride: Int { value.stride }
        @objc public var vertexCount: Int { value.stride > 0 ? value.vertexArray.count / (value.stride * 4) : 0 }
        @objc public var indexCount: Int { value.indexArray.count }
        @objc public var lodCount: Int { value.lodCount }
        @objc public var layoutKey: String { value.layoutKey }
        @objc public var chunkArray: [Float] { value.chunkArray }
        @objc(positionAt:) public func position(_ vertex: Int) -> TSWVector3 {
            TSWVector3(value: value.position(vertex))
        }
        @objc(normalAt:) public func normal(_ vertex: Int) -> TSWVector3 { TSWVector3(value: value.normal(vertex)) }
        @objc(uvAt:) public func uv(_ vertex: Int) -> TSWVector2 { TSWVector2(value: value.uv(vertex)) }
        @objc(hasAttribute:) public func hasAttribute(_ name: String) -> Bool {
            value.hasAttribute(GeometryAttributeName(name))
        }
    }

    @objc(TSWMeshletGeometryUtils)
    public final class TSWMeshletGeometryUtils: NSObject {
        @objc public static var meshletSize: Int { MeshletGeometryUtils.MESHLET_SIZE }
        @objc public static var maxLods: Int { MeshletGeometryUtils.MAX_LODS }
        @objc(createMeshletsWithGeometry:group:error:) public static func createMeshlets(
            _ geometry: TSWGeometry,
            group: TSWGeometryGroup?,
        ) throws -> TSWMeshletGeometryData {
            let value: GeometryGroup?
            if let group {
                value = GeometryGroup(start: group.start, count: group.count, materialIndex: group.materialIndex)
            } else {
                value = nil
            }
            return TSWMeshletGeometryData(
                value: try MeshletGeometryUtils.createMeshlets(geometry.geometry, group: value)
            )
        }
    }
#endif
