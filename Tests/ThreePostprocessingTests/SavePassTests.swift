import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects
import ThreePostprocessing
import ThreeRenderMetal

@MainActor
@Suite("SavePass")
struct SavePassTests {
    @Test("Saves the read buffer and resizes its target")
    func saveAndResize() throws {
        let renderer = try TestSupportSupport.makeTestRenderer(width: 16, height: 16)
        let target = try MetalRenderTarget(width: 16, height: 16)
        let composer = try EffectComposer(renderer: renderer)
        composer.renderToScreen = false
        let scene = TestSupportSupport.makeTestBoxScene()
        let camera = TestSupportSupport.makeTestOrthoCamera()
        composer.addPass(RenderPass(scene: scene, camera: camera))
        let save = SavePass(renderTarget: target)
        #expect(save.isSavePass)
        #expect(!save.needsSwap)
        composer.addPass(save)
        composer.render(deltaTime: 0)
        let readback = try renderer.readRenderTargetPixels(target)
        #expect(TestSupportSupport.testPixel(readback, 8, 8) == [255, 0, 0, 255])
        #expect(TestSupportSupport.testPixel(readback, 1, 1) == [0, 255, 0, 255])
        save.setSize(width: 8, height: 4)
        #expect(save.renderTarget?.width == 8)
        #expect(save.renderTarget?.height == 4)
        #expect(save.renderTarget?.texture.name == "SavePass.rt")
        save.dispose()
    }
}
