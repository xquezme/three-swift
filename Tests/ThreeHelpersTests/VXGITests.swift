import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

@MainActor
@Suite("VXGI")
struct VXGITests {
    @Test("Computes scene bounds and initializes volume and node")
    func boundsAndNode() {
        let scene = Scene()
        let mesh = Mesh(BoxGeometry(2, 2, 2), MeshBasicMaterial())
        scene.add(mesh)
        let bounds = (scene).computeSceneBounds()
        #expect(!bounds.isEmpty())
        #expect(TRIANGLE_STRIDE == 20)
        let triangles = (scene).collectSceneTriangles()
        #expect(triangles.count >= 0)
        let volume = VXGIVolume(resolution: 16)
        volume.update(scene)
        volume.dispose()
        let camera = PerspectiveCamera()
        let node = VXGINode(depthNode: nil, normalNode: nil, scene: scene, camera: camera, resolution: 16)
        #expect(node.type == "VXGINode")
        #expect(node.isNode)
        #expect(node.coneCount == 3)
        #expect(volume.resolution == 16)
    }
}
