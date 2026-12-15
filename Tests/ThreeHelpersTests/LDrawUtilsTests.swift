import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeObjects

@MainActor
@Suite("LDrawUtils")
struct LDrawUtilsTests {
    @Test("Merges meshes that share a material")
    func mergesMeshes() {
        let material = MeshBasicMaterial()
        let geometry = BufferGeometry()
        geometry.setAttribute(.position, Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3))
        let first = Mesh(geometry, material)
        let second = Mesh(geometry, material)
        second.position.x = 2
        let group = Group()
        group.add(first, second)
        let merged = LDrawUtils.mergeObject(group)
        #expect(merged.children.count == 1)
        let mesh = merged.children.first as? Mesh
        #expect((mesh?.geometry.getAttribute(.position, as: BufferAttribute.self))?.count == 6)
    }
}
