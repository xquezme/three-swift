#if canImport(Metal)
    import Metal
    import Testing
    @_spi(ThreeSwiftInternal) import ThreeCore
    @_spi(ThreeSwiftInternal) import ThreeGeometries
    import ThreeMaterials
    @_spi(ThreeSwiftInternal) import ThreeMath
    @_spi(ThreeSwiftInternal) import ThreeObjects
    import ThreePostprocessing
    import ThreeRenderMetal
    import ThreeTextures
    import CoreGraphics

    @MainActor
    @Suite("BokehPass")
    struct BokehPassTests {
        @Test("BokehPass defaults and uniforms mirror Three.js")
        func defaults() {
            let (scene, camera) = BokehPassTestsPrivateSupport.makeBokehSetup()
            let pass = BokehPass(scene: scene, camera: camera)
            #expect(pass.materialBokeh.name == "BokehShader")
            #expect(pass.uniforms["tColor"] != nil)
            #expect(pass.uniforms["tDepth"] != nil)
            #expect(pass.uniforms["tColor"]?.value is Texture)
            #expect(pass.uniforms["tDepth"]?.value is Texture)
            #expect(pass.uniforms["focus"]?.value as? Float == 1)
            #expect(pass.uniforms["aperture"]?.value as? Float == 0.025)
            #expect(pass.uniforms["maxblur"]?.value as? Float == 1)
            #expect(pass.uniforms["aspect"]?.value as? Float == 1)
            #expect(pass.uniforms["nearClip"]?.value as? Float == 0.1)
            #expect(pass.uniforms["farClip"]?.value as? Float == 100)
            #expect(pass.needsSwap)
            let shader = ShaderPass.Shader.bokeh
            #expect(shader.name == "BokehShader")
            #expect(shader.defines["DEPTH_PACKING"] == "1")
            #expect(shader.defines["PERSPECTIVE_CAMERA"] == "1")
        }

        @Test("BokehPass focus controls the depth of field blur")
        func focusBlur() throws {
            let (scene, camera) = BokehPassTestsPrivateSupport.makeBokehSetup()
            let renderer = try TestSupportSupport.makeTestRenderer(width: 64, height: 64)
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(RenderPass(scene: scene, camera: camera))
            let pass = BokehPass(scene: scene, camera: camera, focus: 5, aperture: 0, maxblur: 0.1)
            composer.addPass(pass)
            composer.render(deltaTime: 0)
            let sharp = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(TestSupportSupport.testPixel(sharp, 32, 32)[0] == 255)
            let sharpNeighbor = TestSupportSupport.testPixel(sharp, 32, 27)
            #expect(sharpNeighbor[0] == 0)
            #expect(scene.background != nil)

            pass.uniforms["aperture"]?.value = Float(10)
            composer.render(deltaTime: 0)
            let blurred = try renderer.readRenderTargetPixels(composer.readBuffer)
            let blurredNeighbor = TestSupportSupport.testPixel(blurred, 32, 27)
            #expect(blurredNeighbor[0] > 0)
            #expect(TestSupportSupport.testPixel(blurred, 32, 32)[0] > 0)
            #expect(TestSupportSupport.testPixel(blurred, 32, 32)[3] == 255)

            pass.uniforms["maxblur"]?.value = Float(0.01)
            composer.render(deltaTime: 0)
            let lessBlurred = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(TestSupportSupport.testPixel(lessBlurred, 32, 27)[0] == 0)
        }

        @Test("BokehPass renders to screen, resizes, chains, and disposes")
        func screenResizeChainDispose() async throws {
            let (scene, camera) = BokehPassTestsPrivateSupport.makeBokehSetup()
            let renderer = try TestSupportSupport.makeTestRenderer(width: 64, height: 64)
            let composer = try EffectComposer(renderer: renderer)
            let pass = BokehPass(scene: scene, camera: camera, focus: 5, aperture: 10, maxblur: 0.1)
            composer.addPass(RenderPass(scene: scene, camera: camera))
            composer.addPass(pass)
            composer.addPass(FilmPass(intensity: 0.1))
            composer.render(deltaTime: 0)
            let screen = try await renderer.readPixels()
            #expect(screen.width == 64)
            #expect(TestSupportSupport.testPixel(screen, 32, 32)[0] > 0)

            composer.setSize(width: 32, height: 32)
            composer.renderToScreen = false
            composer.render(deltaTime: 0)
            let resized = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(resized.width == 32)
            #expect(resized.height == 32)
            #expect(pass.uniforms["aspect"]?.value as? Float == 1)

            var bokehDisposed = false
            pass.materialBokeh.addEventListener("dispose") { _ in bokehDisposed = true }
            pass.dispose()
            #expect(bokehDisposed)
        }
    }
    private enum BokehPassTestsPrivateSupport {
        @MainActor
        static func makeBokehSetup() -> (Scene, PerspectiveCamera) {
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let plane = Mesh(PlaneGeometry(0.4, 0.4), material)
            scene.add(plane)
            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 0, 5)
            return (scene, camera)
        }
    }

#endif
