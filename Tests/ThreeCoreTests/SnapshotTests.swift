import Testing
@_spi(ThreeSwiftInternal) import ThreeMath

@_spi(ThreeSwiftInternal) @testable import ThreeCore

@Suite("Snapshot values")
struct SnapshotTests {
    @Test("Buffer attribute snapshot is independent and Sendable")
    @MainActor
    func bufferAttributeSnapshot() async {
        let attribute = BufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 2)
        let snapshot = attribute.snapshot()
        attribute.array[0] = 42

        #expect(snapshot.array[0] == 1)
        let sum = await Task.detached { snapshot.array[0] + snapshot.array[1] }.value
        #expect(sum == 3)
    }

    @Test("Transform snapshot copies state and crosses tasks")
    @MainActor
    func transformSnapshot() async {
        let parent = Object3D()
        let child = Object3D()
        child.name = "child"
        child.position.set(1, 2, 3)
        parent.add(child)

        let snapshot = child.transformSnapshot()
        child.position.set(9, 9, 9)

        #expect(snapshot.name == "child")
        #expect(snapshot.position == Vector3(1, 2, 3))
        let parentID = await Task.detached { snapshot.parentID }.value
        #expect(parentID == parent.id)
    }
}
