import CoreGraphics
import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

@MainActor
@Suite("TileCreasedNormalsPlugin")
struct TileCreasedNormalsPluginTests {
    @Test("Computes creased normals asynchronously")
    func computesNormals() async {
        let scene = Group()
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        scene.add(mesh)
        let plugin = TileCreasedNormalsPlugin(creaseAngle: Float.pi / 6)
        #expect(plugin.creaseAngle == Float.pi / 6)
        await plugin.processTileModel(scene)
        let geometry = mesh.geometry
        #expect(geometry.index == nil)
        let positions = geometry.getAttribute(.position, as: BufferAttribute.self)
        let normals = geometry.getAttribute(.normal, as: BufferAttribute.self)
        #expect(positions?.count == 36)
        #expect(normals?.count == 36)
        let nx = normals?.getX(0) ?? 0
        let ny = normals?.getY(0) ?? 0
        let nz = normals?.getZ(0) ?? 0
        #expect(abs(sqrt(nx * nx + ny * ny + nz * nz) - 1) < 1e-4)
        plugin.dispose()
    }

    @Test("Smooths normals across shallow angles")
    func smoothsNormals() async {
        let scene = Group()
        let geometry = BufferGeometry()
        geometry.setAttribute(
            .position,
            Float32BufferAttribute(
                [
                    0, 0, 0, 1, 0, 0, 0, 1, 0,
                    0, 0, 0, 0, 1, 0, 0, 0, 1,
                ],
                3,
            ),
        )
        let mesh = Mesh(geometry, MeshBasicMaterial())
        scene.add(mesh)
        let plugin = TileCreasedNormalsPlugin(creaseAngle: 1.0)
        await plugin.processTileModel(scene)
        let normals = mesh.geometry.getAttribute(.normal, as: BufferAttribute.self)
        #expect(normals?.count == 6)
        #expect(abs((normals?.getZ(0) ?? 0)) > 0)
    }
}
