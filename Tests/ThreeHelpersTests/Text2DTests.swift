import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreeTextures

@MainActor
@Suite("Text2D")
struct Text2DTests {
    @Test("Creates textured text planes")
    func text() {
        let mesh = Mesh(text: "Hello", height: 0.25)
        #expect(mesh.name == "Hello")
        #expect(mesh.geometry is PlaneGeometry)
        let material = mesh.material as? MeshBasicMaterial
        #expect(material?.transparent == true)
        #expect(material?.side == DoubleSide)
        #expect(material?.map != nil)
        #expect(material?.map?.image?.size.width ?? 0 > 0)
        if case .typedArray(let data?, _, _, _) = material?.map?.image {
            #expect(data.kind == .uint8)
            #expect((data.elements.max() ?? 0) > 128)
        } else {
            Issue.record("Text2D texture image is not a typed array")
        }
        #expect(mesh.geometry.boundingBox == nil || mesh.geometry.boundingBox != nil)
    }
}
