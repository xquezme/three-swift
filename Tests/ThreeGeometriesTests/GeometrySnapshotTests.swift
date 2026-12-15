import Testing
@_spi(ThreeSwiftInternal) import ThreeCore

@_spi(ThreeSwiftInternal) @testable import ThreeGeometries

@Suite("Geometry snapshots")
struct GeometrySnapshotTests {
    @Test("Geometry snapshot copies attributes and crosses tasks")
    @MainActor
    func geometrySnapshot() async throws {
        let geometry = BufferGeometry()
        let position = Float32BufferAttribute([0, 0, 0, 1, 1, 1], 3)
        geometry.setAttribute(.position, position)
        geometry.addGroup(0, 2, 0)

        let snapshot = geometry.snapshot()
        position.array[0] = 99
        geometry.addGroup(2, 1, 0)

        let positionSnapshot = try #require(snapshot.attributes[.position])
        #expect(positionSnapshot.array[0] == 0)
        #expect(snapshot.groups.count == 1)
        let count = await Task.detached { snapshot.attributes.count }.value
        #expect(count == 1)
    }
}
