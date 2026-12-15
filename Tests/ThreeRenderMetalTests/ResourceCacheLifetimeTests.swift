#if canImport(Metal)
    import Metal
    import Testing
    @testable import ThreeRenderMetal
    @_spi(ThreeSwiftInternal) import ThreeCore
    @_spi(ThreeSwiftInternal) import ThreeGeometries
    import ThreeMaterials
    @_spi(ThreeSwiftInternal) import ThreeMath
    @_spi(ThreeSwiftInternal) import ThreeObjects

    @MainActor
    @Suite("GPU resource cache lifetime")
    struct ResourceCacheLifetimeTests {
        @Test("Drops geometry buffers after the owner deallocates")
        func prunesReleasedGeometry() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let uploader = GeometryUploader(
                bufferUploader: BufferUploader(device: device),
                uploadBudget: MetalUploadBudget(),
            )
            var geometry: BufferGeometry? = BufferGeometry()
            geometry?.setAttribute(
                .position,
                Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
            )
            weak var weakGeometry = geometry
            _ = try uploader.upload(try #require(geometry))
            #expect(uploader.cachedCount == 1)

            geometry = nil
            #expect(weakGeometry == nil)
            uploader.trim()
            #expect(uploader.cachedCount == 0)
        }

        @Test("Drops shadow maps after the light deallocates and caches trim")
        func prunesReleasedShadowMaps() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(offscreenWidth: 16, offscreenHeight: 16)
            defer { renderer.dispose() }
            renderer.shadowMap.enabled = true
            let scene = Scene()
            var light: DirectionalLight? = DirectionalLight(Color(1, 1, 1), 1)
            light?.castShadow = true
            light?.position.set(0, 4, 0)
            scene.add(try #require(light))
            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 4, 8)
            camera.lookAt(Vector3(0, 0, 0))
            renderer.render(scene, camera)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)

            scene.remove(try #require(light))
            weak var weakLight = light
            light = nil
            #expect(weakLight == nil)
            renderer.sceneRenderer.trimCaches()
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 0)
        }

        @Test("Releases renderer, scene, and meshes after disposal")
        func releasesRendererAfterDispose() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            weak var weakRenderer: MetalRenderer?
            weak var weakScene: Scene?
            weak var weakMesh: Mesh?
            weak var weakMaterial: MeshBasicMaterial?
            do {
                let renderer = try MetalRenderer(offscreenWidth: 16, offscreenHeight: 16)
                weakRenderer = renderer
                let scene = Scene()
                weakScene = scene
                let material = MeshBasicMaterial()
                weakMaterial = material
                let mesh = Mesh(BoxGeometry(1, 1, 1), material)
                weakMesh = mesh
                scene.add(mesh)
                let camera = PerspectiveCamera(45, 1, 0.1, 100)
                camera.position.set(0, 0, 4)
                renderer.render(scene, camera)
                renderer.dispose()
            }
            #expect(weakRenderer == nil)
            #expect(weakScene == nil)
            #expect(weakMesh == nil)
            #expect(weakMaterial == nil)
        }

        @Test("Releases renderer and scene references without explicit disposal")
        func releasesWithoutDispose() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            weak var weakRenderer: MetalRenderer?
            weak var weakScene: Scene?
            weak var weakMesh: Mesh?
            do {
                let renderer = try MetalRenderer(offscreenWidth: 16, offscreenHeight: 16)
                weakRenderer = renderer
                let scene = Scene()
                weakScene = scene
                let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
                weakMesh = mesh
                scene.add(mesh)
                let camera = PerspectiveCamera(45, 1, 0.1, 100)
                camera.position.set(0, 0, 4)
                renderer.render(scene, camera)
            }
            #expect(weakRenderer == nil)
            #expect(weakScene == nil)
            #expect(weakMesh == nil)
        }
    }
#endif
