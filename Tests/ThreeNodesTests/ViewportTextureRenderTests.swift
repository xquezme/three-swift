#if canImport(Metal)
    import Metal
    import Testing
    @_spi(ThreeSwiftInternal) import ThreeCore
    @_spi(ThreeSwiftInternal) import ThreeGeometries
    import ThreeMaterials
    @_spi(ThreeSwiftInternal) import ThreeMath
    @_spi(ThreeSwiftInternal) import ThreeNodes
    @_spi(ThreeSwiftInternal) import ThreeObjects
    import ThreeRenderMetal
    import ThreeTextures

    @MainActor
    @Suite("Viewport texture rendering")
    struct ViewportTextureRenderTests {
        @Test("Viewport texture node copies a render target framebuffer")
        func renderTargetViewportCopy() async throws {
            let renderer = try MetalRenderer(offscreenWidth: 32, offscreenHeight: 32)
            let target = try MetalRenderTarget(width: 32, height: 32)
            renderer.setRenderTarget(target)

            let previous = Scene()
            previous.background = Color(1, 0, 0)
            renderer.render(previous, ViewportTextureRenderTestsPrivateSupport.viewportCamera())

            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = NodeMaterial()
            material.colorNode = ViewportTextureNode().rgb
            scene.add(Mesh(PlaneGeometry(2, 2), material))
            renderer.render(scene, ViewportTextureRenderTestsPrivateSupport.viewportCamera())

            let readback = try renderer.readRenderTargetPixels(target)
            let center = ViewportTextureRenderTestsPrivateSupport.viewportPixel(readback, 16, 16)
            #expect(center[0] > 200)
            #expect(center[1] < 50)
            #expect(center[2] < 50)
            let size = renderer.getDrawingBufferSize()
            #expect(size.width == 32 && size.height == 32)
            renderer.setRenderTarget(nil)
        }

        @Test("Viewport texture node copies the canvas framebuffer")
        func canvasViewportCopy() async throws {
            let renderer = try MetalRenderer(offscreenWidth: 32, offscreenHeight: 32)
            let previous = Scene()
            previous.background = Color(0, 1, 0)
            renderer.render(previous, ViewportTextureRenderTestsPrivateSupport.viewportCamera())

            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = NodeMaterial()
            material.colorNode = ViewportTextureNode().rgb
            scene.add(Mesh(PlaneGeometry(2, 2), material))
            renderer.render(scene, ViewportTextureRenderTestsPrivateSupport.viewportCamera())

            let readback = try await renderer.readPixels()
            let center = ViewportTextureRenderTestsPrivateSupport.viewportPixel(readback, 16, 16)
            #expect(center[0] < 50)
            #expect(center[1] > 200)
            #expect(center[2] < 50)
            let size = renderer.getDrawingBufferSize()
            #expect(size.width == 32 && size.height == 32)
        }
    }
    private enum ViewportTextureRenderTestsPrivateSupport {
        @MainActor
        static func viewportCamera() -> OrthographicCamera {
            let camera = OrthographicCamera(-1, 1, 1, -1, 0.1, 100)
            camera.position.copy(Vector3(0, 0, 5))
            return camera
        }

        static func viewportPixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
            let offset = (y * readback.width + x) * 4
            return Array(readback.pixels[offset..<(offset + 4)])
        }
    }

#endif
