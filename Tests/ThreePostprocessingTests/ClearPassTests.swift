#if canImport(Metal)
    import Metal
    import Testing
    @_spi(ThreeSwiftInternal) import ThreeCore
    @_spi(ThreeSwiftInternal) import ThreeMath
    @_spi(ThreeSwiftInternal) import ThreeObjects
    import ThreePostprocessing
    import ThreeRenderMetal

    @MainActor
    @Suite("ClearPass")
    struct ClearPassTests {
        @Test("ClearPass defaults mirror Three.js")
        func defaults() {
            let pass = ClearPass()
            #expect(pass.clearColor.getHex() == 0x000000)
            #expect(pass.clearAlpha == 0)
            #expect(pass.clearDepth)
            #expect(!pass.needsSwap)
            #expect(!pass.clear)
            #expect(pass.enabled)
            #expect(!pass.renderToScreen)
        }

        @Test("ClearPass clears the read buffer with its color and alpha")
        func clearsReadBuffer() throws {
            let renderer = try TestSupportSupport.makeTestRenderer(width: 32, height: 32)
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(
                    scene: TestSupportSupport.makeTestBoxScene(),
                    camera: TestSupportSupport.makeTestOrthoCamera(),
                )
            )
            let clearPass = ClearPass(color: Color(0, 0, 1), alpha: 0.25)
            composer.addPass(clearPass)

            composer.render(deltaTime: 0)

            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            let center = TestSupportSupport.testPixel(readback, 16, 16)
            let corner = TestSupportSupport.testPixel(readback, 2, 2)
            #expect(center[0] == 0)
            #expect(center[1] == 0)
            #expect(center[2] == 255)
            #expect(abs(Int(center[3]) - 64) <= 1)
            #expect(corner == center)
            #expect(!clearPass.renderToScreen)
            #expect(renderer.getClearColor().getHex() == 0x000000)
            #expect(renderer.getClearAlpha() == 1)
        }

        @Test("ClearPass renders a full clear to the canvas")
        func clearsToScreen() async throws {
            let renderer = try TestSupportSupport.makeTestRenderer(width: 32, height: 32)
            let composer = try EffectComposer(renderer: renderer)
            let clearPass = ClearPass(color: Color(1, 1, 0), alpha: 1)
            composer.addPass(clearPass)

            composer.render(deltaTime: 0)

            let readback = try await renderer.readPixels()
            #expect(TestSupportSupport.testPixel(readback, 16, 16) == [255, 255, 0, 255])
            #expect(TestSupportSupport.testPixel(readback, 1, 30) == [255, 255, 0, 255])
            #expect(clearPass.renderToScreen)
        }

        @Test("ClearPass can clear color without clearing depth")
        func colorOnlyClear() throws {
            let renderer = try TestSupportSupport.makeTestRenderer(width: 32, height: 32)
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(
                RenderPass(
                    scene: TestSupportSupport.makeTestBoxScene(),
                    camera: TestSupportSupport.makeTestOrthoCamera(),
                )
            )
            composer.addPass(ClearPass(color: Color(1, 0, 0), alpha: 1, clearDepth: false))

            composer.render(deltaTime: 0)

            let readback = try renderer.readRenderTargetPixels(composer.readBuffer)
            #expect(TestSupportSupport.testPixel(readback, 16, 16) == [255, 0, 0, 255])
            #expect(TestSupportSupport.testPixel(readback, 2, 2) == [255, 0, 0, 255])
        }
    }
#endif
