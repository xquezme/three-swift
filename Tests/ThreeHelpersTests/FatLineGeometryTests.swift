import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeHelpers
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

@MainActor
@Suite("Fat line geometries")
struct FatLineGeometryTests {
    @Test("LineSegmentsGeometry builds instances and bounds")
    func lineSegmentsGeometry() {
        let geometry = LineSegmentsGeometry()
        #expect(geometry.type == "LineSegmentsGeometry")
        #expect(geometry.isLineSegmentsGeometry)
        #expect(geometry.index?.count == 18)
        #expect(geometry.attributes[.position]?.count == 8)
        geometry.setPositions([
            0, 0, 0, 2, 0, 0,
            0, 0, 0, 0, 2, 0,
        ])
        #expect(geometry.instanceCount == 2)
        #expect(geometry.attributes[.instanceStart]?.count == 2)
        let start = geometry.getAttribute(.instanceStart, as: InterleavedBufferAttribute.self)
        let end = geometry.getAttribute(.instanceEnd, as: InterleavedBufferAttribute.self)
        #expect(start?.getX(0) == 0)
        #expect(end?.getX(0) == 2)
        #expect(end?.getZ(1) == 0)
        #expect(geometry.boundingSphere?.radius ?? 0 > 0)
        geometry.setColors([
            1, 0, 0, 1, 0, 0,
            0, 1, 0, 0, 1, 0,
        ])
        let colorStart = geometry.getAttribute(.instanceColorStart, as: InterleavedBufferAttribute.self)
        #expect(colorStart?.getX(1) == 0)
        #expect(colorStart?.getY(1) == 1)
        var matrix = Matrix4()
        matrix.makeTranslation(1, 0, 0)
        geometry.applyMatrix4(matrix)
        #expect((geometry.getAttribute(.instanceStart, as: InterleavedBufferAttribute.self))?.getX(0) == 1)
        #expect((geometry.getAttribute(.instanceEnd, as: InterleavedBufferAttribute.self))?.getX(0) == 3)
    }

    @Test("LineGeometry builds segment pairs from points")
    func lineGeometry() {
        let geometry = LineGeometry()
        #expect(geometry.type == "LineGeometry")
        #expect(geometry.isLineGeometry)
        geometry.setFromPoints([
            Vector3(0, 0, 0),
            Vector3(1, 0, 0),
            Vector3(1, 1, 0),
        ])
        #expect(geometry.instanceCount == 2)
        let start = geometry.getAttribute(.instanceStart, as: InterleavedBufferAttribute.self)
        let end = geometry.getAttribute(.instanceEnd, as: InterleavedBufferAttribute.self)
        #expect(start?.getX(0) == 0)
        #expect(end?.getX(0) == 1)
        #expect(start?.getX(1) == 1)
        #expect(end?.getY(1) == 1)
        geometry.setPositions([0, 0, 0, 3, 0, 0])
        #expect(geometry.instanceCount == 1)
        #expect((geometry.getAttribute(.instanceEnd, as: InterleavedBufferAttribute.self))?.getX(0) == 3)
        geometry.setColors([1, 0, 0, 0, 0, 1])
        #expect((geometry.getAttribute(.instanceColorEnd, as: InterleavedBufferAttribute.self))?.getZ(0) == 1)
        let planar = LineGeometry()
        planar.setFromPoints([Vector2(0, 0), Vector2(2, 2)])
        #expect(planar.instanceCount == 1)
        #expect((planar.getAttribute(.instanceEnd, as: InterleavedBufferAttribute.self))?.getY(0) == 2)
    }

    @Test("WireframeGeometry2 and conversion helpers build segments")
    func wireframeGeometry() {
        let geometry = WireframeGeometry2(BoxGeometry(1, 1, 1))
        #expect(geometry.type == "WireframeGeometry2")
        #expect(geometry.isWireframeGeometry2)
        #expect(geometry.instanceCount > 0)
        #expect(geometry.boundingBox != nil)
        #expect(geometry.boundingSphere != nil)
        let edges = LineSegmentsGeometry()
        edges.fromEdgesGeometry(EdgesGeometry(BoxGeometry(1, 1, 1)))
        #expect(edges.instanceCount > 0)
        let mesh = Mesh(BoxGeometry(1, 1, 1))
        let fromMesh = LineSegmentsGeometry()
        fromMesh.fromMesh(mesh)
        #expect(fromMesh.instanceCount > 0)
        #expect(fromMesh.instanceCount != edges.instanceCount)
        let lineSegments = LineSegments(BoxGeometry(1, 1, 1).toNonIndexed())
        let fromLines = LineSegmentsGeometry()
        fromLines.fromLineSegments(lineSegments)
        #expect(fromLines.instanceCount > 0)
    }
}
