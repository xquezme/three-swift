#if canImport(Metal)
    import Metal
    import Testing
    @_spi(ThreeSwiftInternal) import ThreeCore
    @_spi(ThreeSwiftInternal) import ThreeGeometries
    import ThreeMaterials
    @_spi(ThreeSwiftInternal) import ThreeMath
    @_spi(ThreeSwiftInternal) import ThreeObjects
    import ThreeRenderMetal
    import ThreeTextures
    import CoreGraphics
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("RenderTargetRendering")
    struct RenderTargetRenderTests {
        @Test("Clear color and scene background fill a 64x64 target")
        func clearAndBackground() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 64, height: 64)
            renderer.setRenderTarget(target)
            #expect(renderer.renderTarget === target)

            renderer.setClearColor(Color(0, 0, 1), alpha: 1)
            renderer.clear()
            let cleared = try renderer.readRenderTargetPixels()
            #expect(cleared.width == 64)
            #expect(cleared.height == 64)
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(cleared, 0, 0) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(cleared, 32, 32) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(cleared, 63, 63) == [0, 0, 255, 255])

            let scene = Scene()
            scene.background = Color(1, 0, 0)
            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let background = try renderer.readRenderTargetPixels(target)
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(background, 0, 0) == [255, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(background, 63, 63) == [255, 0, 0, 255])

            renderer.setClearColor(Color(0, 1, 0), alpha: 0)
            renderer.clear()
            let alpha = try renderer.readRenderTargetPixels(target)
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(alpha, 0, 0) == [0, 255, 0, 0])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(alpha, 32, 32) == [0, 255, 0, 0])
        }

        @Test("Basic mesh renders into a 64x64 target")
        func basicMesh() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 64, height: 64)
            let scene = RenderTargetRenderTestsPrivateSupport.coloredScene(Color(1, 0, 0))
            renderer.setRenderTarget(target)
            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())

            let readback = try renderer.readRenderTargetPixels()
            #expect(readback.width == 64)
            #expect(readback.height == 64)
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 32, 32) == [255, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 2, 2) == [0, 255, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 62, 62) == [0, 255, 0, 255])
        }

        @Test("Depth testing keeps the nearer box in front in a target")
        func depthTesting() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let near = Mesh(
                BoxGeometry(1, 1, 1),
                MeshBasicMaterial(parameters: .init(color: 0x0000ff)),
            )
            near.position.set(0, 0, 0.5)
            near.renderOrder = 0
            let far = Mesh(
                BoxGeometry(1, 1, 1),
                MeshBasicMaterial(parameters: .init(color: 0xff0000)),
            )
            far.position.set(0, 0, -1)
            far.renderOrder = 1
            scene.add(near, far)

            renderer.setRenderTarget(target)
            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let readback = try renderer.readRenderTargetPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 32, 32) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 2, 2) == [0, 255, 0, 255])
        }

        @Test("Target without a depth buffer draws in render order")
        func noDepthTarget() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 32, height: 32, depthFormat: .invalid)
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let near = Mesh(
                BoxGeometry(1, 1, 1),
                MeshBasicMaterial(parameters: .init(color: 0x0000ff)),
            )
            near.position.set(0, 0, 0.5)
            near.renderOrder = 0
            let far = Mesh(
                BoxGeometry(1, 1, 1),
                MeshBasicMaterial(parameters: .init(color: 0xff0000)),
            )
            far.position.set(0, 0, -1)
            far.renderOrder = 1
            scene.add(near, far)

            renderer.setRenderTarget(target)
            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let readback = try renderer.readRenderTargetPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 16, 16) == [255, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 1, 1) == [0, 255, 0, 255])
        }

        @Test("Depth16 targets keep the nearer box in front")
        func depth16Target() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 32, height: 32, depthFormat: .depth16Unorm)
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let near = Mesh(
                BoxGeometry(1, 1, 1),
                MeshBasicMaterial(parameters: .init(color: 0x0000ff)),
            )
            near.position.set(0, 0, 0.5)
            near.renderOrder = 0
            let far = Mesh(
                BoxGeometry(1, 1, 1),
                MeshBasicMaterial(parameters: .init(color: 0xff0000)),
            )
            far.position.set(0, 0, -1)
            far.renderOrder = 1
            scene.add(near, far)

            renderer.setRenderTarget(target)
            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let readback = try renderer.readRenderTargetPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 16, 16) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 1, 1) == [0, 255, 0, 255])
        }

        @Test("Lambert material renders with lighting in a target")
        func lambertLighting() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(
                Mesh(
                    PlaneGeometry(4, 4),
                    MeshLambertMaterial(parameters: .init(color: 0xffffff)),
                )
            )
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(0, 0, 5)
            scene.add(light)

            renderer.setRenderTarget(target)
            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let readback = try renderer.readRenderTargetPixels()
            let lit = RenderTargetRenderTestsPrivateSupport.pixel(readback, 32, 32)
            let expected = RenderTargetRenderTestsPrivateSupport.srgb(1 / .pi)
            #expect(abs(Int(lit[0]) - expected) <= 2)
            #expect(abs(Int(lit[1]) - expected) <= 2)
            #expect(abs(Int(lit[2]) - expected) <= 2)
            #expect(lit[3] == 255)
        }

        @Test("Standard material renders in a target")
        func standardMaterial() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(
                Mesh(
                    PlaneGeometry(4, 4),
                    MeshStandardMaterial(parameters: .init(color: 0x00ff00)),
                )
            )
            let light = DirectionalLight(0xffffff, 2)
            light.position.set(0, 0, 5)
            scene.add(light)

            renderer.setRenderTarget(target)
            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let lit = RenderTargetRenderTestsPrivateSupport.pixel(try renderer.readRenderTargetPixels(), 32, 32)
            #expect(lit[1] > 40)
            #expect(lit[1] > lit[0] + 20)
            #expect(lit[1] > lit[2] + 20)
            #expect(lit[3] == 255)

            let emissiveScene = Scene()
            emissiveScene.background = Color(0, 0, 0)
            emissiveScene.add(
                Mesh(
                    PlaneGeometry(4, 4),
                    MeshStandardMaterial(
                        parameters: .init(color: 0x000000, emissive: 0xff0000, emissiveIntensity: 1)
                    ),
                )
            )
            renderer.render(emissiveScene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            #expect(
                RenderTargetRenderTestsPrivateSupport.pixel(try renderer.readRenderTargetPixels(), 32, 32) == [
                    255, 0, 0, 255,
                ]
            )
        }

        @Test("Transparent materials blend in a target like on the canvas")
        func transparentBlend() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshBasicMaterial(parameters: .init(color: 0xff0000))
            material.transparent = true
            material.opacity = 0.5
            scene.add(Mesh(PlaneGeometry(4, 4), material))

            renderer.setRenderTarget(target)
            renderer.render(
                scene,
                RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1),
            )
            let blended = RenderTargetRenderTestsPrivateSupport.pixel(try renderer.readRenderTargetPixels(), 32, 32)
            let expected = UInt8((Float(0.5).linearToSRGB() * 255).rounded())
            #expect(blended[0] == expected)
            #expect(blended[1] == 0)
            #expect(blended[2] == expected)
            #expect(blended[3] == 255)
        }

        @Test("sRGB and non-sRGB targets produce matching display output")
        func pixelFormatEncoding() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let srgbTarget = try MetalRenderTarget(width: 32, height: 32, pixelFormat: .bgra8Unorm_srgb)
            let linearTarget = try MetalRenderTarget(width: 32, height: 32, pixelFormat: .rgba8Unorm)
            let expected = Int((Float(0.5).linearToSRGB() * 255).rounded())

            renderer.setClearColor(Color(0.5, 0.5, 0.5), alpha: 1)
            renderer.setRenderTarget(srgbTarget)
            renderer.clear()
            renderer.setRenderTarget(linearTarget)
            renderer.clear()
            let srgbClear = RenderTargetRenderTestsPrivateSupport.pixel(
                try renderer.readRenderTargetPixels(srgbTarget),
                0,
                0,
            )
            let linearClear = RenderTargetRenderTestsPrivateSupport.pixel(
                try renderer.readRenderTargetPixels(linearTarget),
                0,
                0,
            )
            #expect(abs(Int(srgbClear[0]) - expected) <= 1)
            #expect(abs(Int(linearClear[0]) - expected) <= 1)

            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial()
            material.color = Color(0.5, 0.5, 0.5)
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let camera = RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1)

            renderer.setRenderTarget(srgbTarget)
            renderer.render(scene, camera)
            renderer.setRenderTarget(linearTarget)
            renderer.render(scene, camera)
            let srgbMesh = RenderTargetRenderTestsPrivateSupport.pixel(
                try renderer.readRenderTargetPixels(srgbTarget),
                16,
                16,
            )
            let linearMesh = RenderTargetRenderTestsPrivateSupport.pixel(
                try renderer.readRenderTargetPixels(linearTarget),
                16,
                16,
            )
            #expect(abs(Int(srgbMesh[0]) - expected) <= 1)
            #expect(abs(Int(linearMesh[0]) - expected) <= 1)

            let halfTarget = try MetalRenderTarget(width: 16, height: 16, pixelFormat: .rgba16Float)
            renderer.setRenderTarget(halfTarget)
            renderer.render(scene, camera)
            let half = RenderTargetRenderTestsPrivateSupport.pixel(
                try renderer.readRenderTargetPixels(halfTarget),
                8,
                8,
            )
            #expect(abs(Int(half[0]) - expected) <= 1)
            #expect(half[3] == 255)
        }

        @Test("Switching targets keeps independent outputs and sizes")
        func switchTargets() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer(width: 64, height: 64)
            let targetA = try MetalRenderTarget(width: 64, height: 64)
            let targetB = try MetalRenderTarget(width: 32, height: 48)

            renderer.setRenderTarget(targetA)
            renderer.render(
                RenderTargetRenderTestsPrivateSupport.coloredScene(Color(1, 0, 0)),
                RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(),
            )
            renderer.setRenderTarget(targetB)
            renderer.render(
                RenderTargetRenderTestsPrivateSupport.coloredScene(Color(0, 0, 1)),
                RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(),
            )

            let a = try renderer.readRenderTargetPixels(targetA)
            #expect(a.width == 64)
            #expect(a.height == 64)
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(a, 32, 32) == [255, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(a, 2, 2) == [0, 255, 0, 255])

            let b = try renderer.readRenderTargetPixels(targetB)
            #expect(b.width == 32)
            #expect(b.height == 48)
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(b, 16, 24) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(b, 2, 2) == [0, 255, 0, 255])

            let active = try renderer.readRenderTargetPixels()
            #expect(active.width == 32)
            #expect(active.height == 48)

            renderer.setRenderTarget(nil)
            #expect(renderer.renderTarget == nil)
        }

        @Test("Rendering to a target leaves the canvas output intact after switching back")
        func targetThenCanvas() async throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer(width: 128, height: 128)
            let target = try MetalRenderTarget(width: 32, height: 32)

            renderer.setRenderTarget(target)
            renderer.render(
                RenderTargetRenderTestsPrivateSupport.coloredScene(Color(1, 0, 0)),
                RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(),
            )
            let targetPixels = try renderer.readRenderTargetPixels()
            #expect(targetPixels.width == 32)
            #expect(targetPixels.height == 32)
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(targetPixels, 16, 16) == [255, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(targetPixels, 2, 2) == [0, 255, 0, 255])

            renderer.setRenderTarget(nil)
            renderer.render(
                RenderTargetRenderTestsPrivateSupport.coloredScene(Color(0, 0, 1), background: Color(1, 1, 0)),
                RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(),
            )
            let canvasPixels = try await renderer.readPixels()
            #expect(canvasPixels.width == 128)
            #expect(canvasPixels.height == 128)
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(canvasPixels, 64, 64) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(canvasPixels, 50, 64) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(canvasPixels, 64, 50) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(canvasPixels, 20, 64) == [255, 255, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(canvasPixels, 4, 4) == [255, 255, 0, 255])

            let targetAgain = try renderer.readRenderTargetPixels(target)
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(targetAgain, 16, 16) == [255, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(targetAgain, 2, 2) == [0, 255, 0, 255])
        }

        @Test("Target size is independent of canvas size")
        func sizeMismatch() async throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer(width: 128, height: 128)
            let target = try MetalRenderTarget(width: 32, height: 32)
            let scene = RenderTargetRenderTestsPrivateSupport.coloredScene(Color(1, 0, 0))
            let camera = RenderTargetRenderTestsPrivateSupport.makeOrthoCamera()

            renderer.setRenderTarget(target)
            renderer.setSize(width: 256, height: 256)
            renderer.render(scene, camera)
            let small = try renderer.readRenderTargetPixels()
            #expect(small.width == 32)
            #expect(small.height == 32)
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(small, 16, 16) == [255, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(small, 2, 2) == [0, 255, 0, 255])

            renderer.setRenderTarget(nil)
            renderer.render(scene, camera)
            let large = try await renderer.readPixels()
            #expect(large.width == 256)
            #expect(large.height == 256)
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(large, 128, 128) == [255, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(large, 100, 128) == [255, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(large, 156, 128) == [255, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(large, 92, 128) == [0, 255, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(large, 8, 8) == [0, 255, 0, 255])
        }

        @Test("Render target survives multiple render calls")
        func multipleRenders() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 32, height: 32)
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xff0000))
            let mesh = Mesh(BoxGeometry(1, 1, 1), material)
            scene.add(mesh)
            renderer.setRenderTarget(target)

            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            #expect(
                RenderTargetRenderTestsPrivateSupport.pixel(try renderer.readRenderTargetPixels(), 16, 16) == [
                    255, 0, 0, 255,
                ]
            )

            material.color = Color(0, 0, 1)
            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let blue = try renderer.readRenderTargetPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(blue, 16, 16) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(blue, 1, 1) == [0, 0, 0, 255])

            mesh.visible = false
            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let cleared = try renderer.readRenderTargetPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(cleared, 16, 16) == [0, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(cleared, 1, 1) == [0, 0, 0, 255])
        }

        @Test("Pipeline cache keys include target color and depth formats")
        func pipelineKeys() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer(width: 32, height: 32)
            let scene = RenderTargetRenderTestsPrivateSupport.coloredScene(Color(1, 0, 0))
            let camera = RenderTargetRenderTestsPrivateSupport.makeOrthoCamera()

            renderer.render(scene, camera)
            #expect(renderer.pipelineCache.pipelineCount == 1)

            let colorTarget = try MetalRenderTarget(width: 16, height: 16, pixelFormat: .rgba8Unorm)
            renderer.setRenderTarget(colorTarget)
            renderer.render(scene, camera)
            #expect(renderer.pipelineCache.pipelineCount == 2)

            renderer.render(scene, camera)
            #expect(renderer.pipelineCache.pipelineCount == 2)

            let depthlessTarget = try MetalRenderTarget(
                width: 16,
                height: 16,
                pixelFormat: .rgba8Unorm,
                depthFormat: .invalid,
            )
            renderer.setRenderTarget(depthlessTarget)
            renderer.render(scene, camera)
            #expect(renderer.pipelineCache.pipelineCount == 3)

            renderer.setRenderTarget(nil)
            renderer.render(scene, camera)
            #expect(renderer.pipelineCache.pipelineCount == 3)
        }

        @Test("Render target texture samples in a later render")
        func sampleTargetTexture() async throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer(width: 64, height: 64)
            let target = try MetalRenderTarget(width: 32, height: 32)

            renderer.setRenderTarget(target)
            let sourceScene = Scene()
            sourceScene.background = Color(0, 1, 0)
            renderer.render(sourceScene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let source = try renderer.readRenderTargetPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(source, 16, 16) == [0, 255, 0, 255])

            renderer.setRenderTarget(nil)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            material.map = target.texture
            let quadScene = Scene()
            quadScene.background = Color(0, 0, 1)
            quadScene.add(Mesh(PlaneGeometry(2, 2), material))
            renderer.render(quadScene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let output = try await renderer.readPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(output, 32, 32) == [0, 255, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(output, 2, 2) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(output, 61, 61) == [0, 0, 255, 255])
        }

        @Test("Mipmapped target renders, generates mipmaps, and samples")
        func mipmappedTargetSampling() async throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer(width: 64, height: 64)
            let target = try MetalRenderTarget(width: 16, height: 16, generateMipmaps: true)
            renderer.setRenderTarget(target)
            let sourceScene = Scene()
            sourceScene.background = Color(1, 0, 0)
            renderer.render(sourceScene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            #expect(
                RenderTargetRenderTestsPrivateSupport.pixel(try renderer.readRenderTargetPixels(), 8, 8) == [
                    255, 0, 0, 255,
                ]
            )

            renderer.setRenderTarget(nil)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            material.map = target.texture
            let quadScene = Scene()
            quadScene.background = Color(0, 0, 0)
            quadScene.add(Mesh(PlaneGeometry(2, 2), material))
            renderer.render(quadScene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let output = try await renderer.readPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(output, 32, 32) == [255, 0, 0, 255])
        }

        @Test("Disposed targets are skipped while the canvas still renders")
        func disposedTarget() async throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer(width: 64, height: 64)
            let target = try MetalRenderTarget(width: 32, height: 32)
            renderer.setRenderTarget(target)
            renderer.render(
                RenderTargetRenderTestsPrivateSupport.coloredScene(Color(1, 0, 0)),
                RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(),
            )
            target.dispose()

            renderer.setRenderTarget(target)
            renderer.setClearColor(Color(0, 0, 1), alpha: 1)
            renderer.clear()
            renderer.render(
                RenderTargetRenderTestsPrivateSupport.coloredScene(Color(0, 1, 0)),
                RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(),
            )
            do {
                _ = try renderer.readRenderTargetPixels()
                Issue.record("Expected readbackFailed error")
            } catch let error as MetalRenderError {
                guard case .readbackFailed = error else {
                    Issue.record("Unexpected error: \(error)")
                    return
                }
            } catch {
                Issue.record("Unexpected error: \(error)")
            }

            renderer.setRenderTarget(nil)
            renderer.render(
                RenderTargetRenderTestsPrivateSupport.coloredScene(Color(1, 0, 0)),
                RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(),
            )
            let canvas = try await renderer.readPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(canvas, 32, 32) == [255, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(canvas, 2, 2) == [0, 255, 0, 255])
        }

        @Test("Clear resolves multisampled targets")
        func multisampleClear() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer(width: 32, height: 32)
            let target = try MetalRenderTarget(width: 32, height: 32, sampleCount: 4)
            renderer.setRenderTarget(target)
            renderer.setClearColor(Color(0, 1, 0), alpha: 0.5)
            renderer.clear()
            let readback = try renderer.readRenderTargetPixels()
            let expectedAlpha = UInt8((0.5 * 255).rounded())
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 16, 16) == [0, 255, 0, expectedAlpha])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 0, 0) == [0, 255, 0, expectedAlpha])
        }

        @Test("MSAA resolves diagonal edges with intermediate pixels")
        func multisampleEdges() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer(width: 32, height: 32)
            let single = try MetalRenderTarget(width: 64, height: 64)
            let multisample = try MetalRenderTarget(width: 64, height: 64, sampleCount: 4)
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let box = Mesh(
                BoxGeometry(1.5, 1.5, 0.2),
                MeshBasicMaterial(parameters: .init(color: 0xff0000)),
            )
            box.rotation.z = 0.35
            scene.add(box)
            let camera = RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(
                left: -1.5,
                right: 1.5,
                top: 1.5,
                bottom: -1.5,
            )

            renderer.setRenderTarget(single)
            renderer.render(scene, camera)
            let singleReadback = try renderer.readRenderTargetPixels(single)
            renderer.setRenderTarget(multisample)
            renderer.render(scene, camera)
            let multisampleReadback = try renderer.readRenderTargetPixels()

            func isIntermediate(_ pixel: [UInt8]) -> Bool {
                pixel[0] > 8 && pixel[0] < 247 && pixel[1] > 8 && pixel[1] < 247
            }
            func intermediateCount(_ readback: MetalReadback) -> Int {
                var count = 0
                for index in 0..<(readback.width * readback.height) {
                    let offset = index * 4
                    let sample = Array(readback.pixels[offset..<(offset + 4)])
                    if isIntermediate(sample) {
                        count += 1
                    }
                }
                return count
            }

            #expect(intermediateCount(singleReadback) == 0)
            #expect(intermediateCount(multisampleReadback) > 0)
            #expect(multisampleReadback.width == 64)
            #expect(multisampleReadback.height == 64)
            let center = RenderTargetRenderTestsPrivateSupport.pixel(multisampleReadback, 32, 32)
            #expect(center == [255, 0, 0, 255])
        }

        @Test("MSAA depth testing keeps the nearer mesh in front")
        func multisampleDepthTesting() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 64, height: 64, sampleCount: 4)
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let near = Mesh(
                BoxGeometry(1, 1, 1),
                MeshBasicMaterial(parameters: .init(color: 0x0000ff)),
            )
            near.position.set(0, 0, 0.5)
            near.renderOrder = 0
            let far = Mesh(
                BoxGeometry(1, 1, 1),
                MeshBasicMaterial(parameters: .init(color: 0xff0000)),
            )
            far.position.set(0, 0, -1)
            far.renderOrder = 1
            scene.add(near, far)

            renderer.setRenderTarget(target)
            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let readback = try renderer.readRenderTargetPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 32, 32) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(readback, 3, 3) == [0, 255, 0, 255])
        }

        @Test("MSAA target readback reads the resolved color texture")
        func multisampleResolveReadback() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 32, height: 32, sampleCount: 4)
            renderer.setRenderTarget(target)
            let scene = Scene()
            scene.background = Color(1, 0, 0)
            renderer.render(scene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let readback = try renderer.readRenderTargetPixels()
            #expect(readback.width == 32)
            #expect(readback.height == 32)
            for index in 0..<(32 * 32) {
                let offset = index * 4
                #expect(Array(readback.pixels[offset..<(offset + 4)]) == [255, 0, 0, 255])
            }
        }

        @Test("Resolved MSAA target texture samples in a later render")
        func multisampleTextureSampling() async throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer(width: 64, height: 64)
            let target = try MetalRenderTarget(width: 32, height: 32, sampleCount: 4)
            renderer.setRenderTarget(target)
            let sourceScene = Scene()
            sourceScene.background = Color(0, 1, 0)
            renderer.render(sourceScene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())

            renderer.setRenderTarget(nil)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            material.map = target.texture
            let quadScene = Scene()
            quadScene.background = Color(0, 0, 1)
            quadScene.add(Mesh(PlaneGeometry(2, 2), material))
            renderer.render(quadScene, RenderTargetRenderTestsPrivateSupport.makeOrthoCamera())
            let output = try await renderer.readPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(output, 32, 32) == [0, 255, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(output, 2, 2) == [0, 0, 255, 255])
        }

        @Test("Pipeline cache keys include the target sample count")
        func sampleCountPipelineKeys() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer(width: 32, height: 32)
            let scene = RenderTargetRenderTestsPrivateSupport.coloredScene(Color(1, 0, 0))
            let camera = RenderTargetRenderTestsPrivateSupport.makeOrthoCamera()

            renderer.render(scene, camera)
            #expect(renderer.pipelineCache.pipelineCount == 1)

            let target = try MetalRenderTarget(width: 16, height: 16, sampleCount: 4)
            renderer.setRenderTarget(target)
            renderer.render(scene, camera)
            #expect(renderer.pipelineCache.pipelineCount == 2)

            renderer.render(scene, camera)
            #expect(renderer.pipelineCache.pipelineCount == 2)

            let single = try MetalRenderTarget(width: 16, height: 16)
            renderer.setRenderTarget(single)
            renderer.render(scene, camera)
            #expect(renderer.pipelineCache.pipelineCount == 2)
        }
        @Test("Material and global stencil writes limit later draws")
        func stencilMask() throws {
            let renderer = try RenderTargetRenderTestsPrivateSupport.makeRenderer()
            let target = try MetalRenderTarget(width: 32, height: 32, depthFormat: .depth32Float_stencil8)
            renderer.setRenderTarget(target)
            renderer.setClearColor(Color(0, 0, 0), alpha: 1)
            renderer.clear()
            renderer.autoClear = false

            let maskScene = Scene()
            let maskMaterial = MeshBasicMaterial()
            maskMaterial.color = Color(1, 0, 0)
            maskMaterial.depthTest = false
            maskMaterial.stencilWrite = true
            maskMaterial.stencilFunc = AlwaysStencilFunc
            maskMaterial.stencilRef = 1
            maskMaterial.stencilFail = ReplaceStencilOp
            maskMaterial.stencilZFail = ReplaceStencilOp
            maskMaterial.stencilZPass = ReplaceStencilOp
            maskMaterial.stencilFuncMask = 0xff
            maskMaterial.stencilWriteMask = 0xff
            let maskMesh = Mesh(PlaneGeometry(1, 1), maskMaterial)
            maskMesh.position.set(-0.5, 0, 0)
            maskMesh.scale.set(0.5, 0.5, 0.5)
            maskScene.add(maskMesh)
            renderer.render(
                maskScene,
                RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1),
            )

            let drawScene = Scene()
            let drawMaterial = MeshBasicMaterial()
            drawMaterial.color = Color(0, 0, 1)
            drawMaterial.depthTest = false
            drawMaterial.stencilWrite = true
            drawMaterial.stencilFunc = EqualStencilFunc
            drawMaterial.stencilRef = 1
            drawMaterial.stencilFail = KeepStencilOp
            drawMaterial.stencilZFail = KeepStencilOp
            drawMaterial.stencilZPass = KeepStencilOp
            drawScene.add(Mesh(PlaneGeometry(2, 2), drawMaterial))
            renderer.render(
                drawScene,
                RenderTargetRenderTestsPrivateSupport.makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1),
            )

            let image = try renderer.readRenderTargetPixels()
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(image, 8, 16) == [0, 0, 255, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(image, 24, 16) == [0, 0, 0, 255])
            #expect(RenderTargetRenderTestsPrivateSupport.pixel(image, 31, 31) == [0, 0, 0, 255])
        }
    }
    private enum RenderTargetRenderTestsPrivateSupport {
        @MainActor
        static func makeRenderer(width: Int = 128, height: Int = 128) throws -> MetalRenderer {
            _ = try #require(MTLCreateSystemDefaultDevice())
            return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
        }

        @MainActor
        static func makeOrthoCamera(
            left: Float = -2,
            right: Float = 2,
            top: Float = 2,
            bottom: Float = -2,
            near: Float = 0.1,
            far: Float = 100,
            position: Vector3 = Vector3(0, 0, 5),
        ) -> OrthographicCamera {
            let camera = OrthographicCamera(left, right, top, bottom, near, far)
            camera.position.copy(position)
            return camera
        }

        static func pixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
            let offset = (y * readback.width + x) * 4
            return Array(readback.pixels[offset..<(offset + 4)])
        }

        static func srgb(_ linear: Float) -> Int {
            Int(((max(0, min(1, linear))).linearToSRGB() * 255).rounded())
        }

        @MainActor
        static func coloredScene(_ color: Color, background: Color = Color(0, 1, 0)) -> Scene {
            let scene = Scene()
            scene.background = background
            let material = MeshBasicMaterial()
            material.color = color
            scene.add(Mesh(BoxGeometry(1, 1, 1), material))
            return scene
        }
    }

#endif
