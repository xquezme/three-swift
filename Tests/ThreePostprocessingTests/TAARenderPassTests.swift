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

    @MainActor
    @Suite("TAARenderPass")
    struct TAARenderPassTests {
        @Test("Exposes Three.js defaults")
        func defaults() {
            let scene = Scene()
            let camera = PerspectiveCamera()
            let pass = TAARenderPass(scene: scene, camera: camera)
            #expect(pass.sampleLevel == 0)
            #expect(!pass.accumulate)
            #expect(pass.accumulateIndex == -1)
            #expect(pass.scene === scene)
            #expect(pass.camera === camera)
            pass.setSize(width: 32, height: 32)
            pass.dispose()
        }

        @Test("Accumulates jittered samples across frames")
        func accumulatesAcrossFrames() async throws {
            let renderer = try TestSupportSupport.makeTestRenderer(width: 64, height: 64)
            let scene = TestSupportSupport.makeTestSolidScene(Color(1, 0, 0))
            let camera = TestSupportSupport.makeTestOrthoCamera()
            let composer = try EffectComposer(renderer: renderer)
            let pass = TAARenderPass(scene: scene, camera: camera)
            pass.accumulate = true
            composer.addPass(pass)
            composer.addPass(ShaderPass(shader: .copy))

            composer.render(deltaTime: 0)
            #expect(pass.accumulateIndex == 1)
            let first = TestSupportSupport.testPixel(try await renderer.readPixels(), 32, 32)
            #expect(first[0] >= 200)
            #expect(first[1] <= 5)
            #expect(first[2] <= 5)

            composer.render(deltaTime: 0)
            #expect(pass.accumulateIndex == 2)
            let second = TestSupportSupport.testPixel(try await renderer.readPixels(), 32, 32)
            #expect(second[0] >= 200)

            pass.accumulate = false
            composer.render(deltaTime: 0)
            #expect(pass.accumulateIndex == -1)
            let reset = TestSupportSupport.testPixel(try await renderer.readPixels(), 32, 32)
            #expect(reset[0] >= 200)
            composer.dispose()
        }
    }
#endif
