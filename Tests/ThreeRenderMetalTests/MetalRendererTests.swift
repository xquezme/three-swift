#if canImport(Metal)
    import CoreGraphics
    import Metal
    import Testing
    @_spi(ThreeSwiftInternal) import ThreeGeometries
    import ThreeMaterials
    @_spi(ThreeSwiftInternal) import ThreeMath
    @_spi(ThreeSwiftInternal) import ThreeObjects
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("MetalRenderer")
    struct MetalRendererTests {
        @Test("Parameters mirror WebGLRenderer defaults")
        func parameterDefaults() {
            let parameters = MetalRenderer.Parameters()
            #expect(parameters.antialias == false)
            #expect(parameters.alpha == false)
            #expect(parameters.depth == true)
            #expect(parameters.stencil == false)
            #expect(parameters.premultipliedAlpha == true)
            #expect(parameters.preserveDrawingBuffer == false)
            #expect(parameters.powerPreference == .default)
            #expect(parameters.failIfMajorPerformanceCaveat == false)
            #expect(parameters.reversedDepthBuffer == false)
            #expect(MetalRenderer.PowerPreference.default.rawValue == "default")
            #expect(MetalRenderer.PowerPreference.highPerformance.rawValue == "high-performance")
            #expect(MetalRenderer.PowerPreference.lowPower.rawValue == "low-power")
        }

        @Test("Offscreen convenience initializer creates a canvas")
        func offscreenInitializer() throws {
            let renderer = try MetalRenderer(offscreenWidth: 8, offscreenHeight: 4)
            #expect(renderer.canvas is OffscreenMetalCanvas)
            #expect(renderer.canvas.drawableSize == SIMD2<Float>(width: 8, height: 4))
            #expect(renderer.canvas.pixelFormat == .bgra8Unorm_srgb)
            #expect(renderer.clearColor == Color(0x000000))
            #expect(renderer.getClearAlpha() == 1)
            #expect(renderer.parameters == MetalRenderer.Parameters())
        }

        @Test("Alpha parameter selects the initial clear alpha")
        func alphaClearAlpha() throws {
            let opaque = try MetalRenderer(offscreenWidth: 2, offscreenHeight: 2)
            #expect(opaque.getClearAlpha() == 1)
            let transparent = try MetalRenderer(
                offscreenWidth: 2,
                offscreenHeight: 2,
                parameters: MetalRenderer.Parameters(alpha: true),
            )
            #expect(transparent.getClearAlpha() == 0)
            transparent.setClearAlpha(0.5)
            #expect(transparent.getClearAlpha() == 0.5)
        }

        @Test("setSize resizes the offscreen render target")
        func setSize() async throws {
            let renderer = try MetalRenderer(offscreenWidth: 2, offscreenHeight: 2)
            renderer.setSize(width: 6, height: 3)
            #expect(renderer.canvas.drawableSize == SIMD2<Float>(width: 6, height: 3))
            let readback = try await renderer.readPixels()
            #expect(readback.width == 6)
            #expect(readback.height == 3)
            #expect(readback.bytesPerRow == 24)
            #expect(readback.pixels.count == 6 * 3 * 4)
        }

        @Test("Clear colors read back as exact RGBA8 values")
        func clearColors() async throws {
            let cases: [(Color, [UInt8])] = [
                (Color(1, 0, 0), [255, 0, 0, 255]),
                (Color(0, 1, 0), [0, 255, 0, 255]),
                (Color(0, 0, 1), [0, 0, 255, 255]),
            ]
            for (color, expected) in cases {
                let renderer = try MetalRenderer(offscreenWidth: 3, offscreenHeight: 2)
                renderer.setClearColor(color, alpha: 1)
                #expect(renderer.getClearColor() == color)
                renderer.clear()
                let readback = try await renderer.readPixels()
                #expect(readback.width == 3)
                #expect(readback.height == 2)
                #expect(readback.pixels.count == 3 * 2 * 4)
                for pixel in 0..<(3 * 2) {
                    let offset = pixel * 4
                    #expect(Array(readback.pixels[offset..<(offset + 4)]) == expected)
                }
            }
        }

        @Test("Clear alpha is preserved in readback")
        func clearAlphaReadback() async throws {
            let renderer = try MetalRenderer(offscreenWidth: 2, offscreenHeight: 2)
            renderer.setClearColor(Color(1, 0, 0), alpha: 0)
            renderer.clear()
            let readback = try await renderer.readPixels()
            #expect(Array(readback.pixels.prefix(4)) == [255, 0, 0, 0])
        }

        @Test("Full-screen triangle renders the uniform color")
        func testTriangle() async throws {
            let renderer = try MetalRenderer(offscreenWidth: 16, offscreenHeight: 16)
            renderer.setClearColor(Color(0, 0, 1), alpha: 1)
            try renderer.renderTestTriangle(color: Color(1, 0, 0))
            let readback = try await renderer.readPixels()
            #expect(readback.width == 16)
            #expect(readback.height == 16)

            let center = (8 * 16 + 8) * 4
            #expect(Array(readback.pixels[center..<(center + 4)]) == [255, 0, 0, 255])
            let corner = 0
            #expect(Array(readback.pixels[corner..<(corner + 4)]) == [255, 0, 0, 255])
            let oppositeCorner = (15 * 16 + 15) * 4
            #expect(Array(readback.pixels[oppositeCorner..<(oppositeCorner + 4)]) == [255, 0, 0, 255])
        }

        @Test("Test triangle reuses its cached pipeline")
        func testTrianglePipelineCache() throws {
            let renderer = try MetalRenderer(offscreenWidth: 4, offscreenHeight: 4)
            try renderer.renderTestTriangle(color: Color(1, 0, 0))
            #expect(renderer.pipelineCache.pipelineCount == 1)
            #expect(renderer.pipelineCache.libraryCount == 1)
            try renderer.renderTestTriangle(color: Color(0, 1, 0))
            #expect(renderer.pipelineCache.pipelineCount == 1)
            #expect(renderer.pipelineCache.libraryCount == 1)
        }

        @Test("dispose clears cached pipelines and buffers")
        func dispose() throws {
            let renderer = try MetalRenderer(offscreenWidth: 4, offscreenHeight: 4)
            try renderer.renderTestTriangle(color: Color(1, 0, 0))
            _ = try renderer.bufferUploader.upload([Float](repeating: 0, count: 4), identifier: "test")
            #expect(renderer.pipelineCache.pipelineCount == 1)
            #expect(renderer.bufferUploader.cachedCount == 1)
            renderer.dispose()
            #expect(renderer.pipelineCache.pipelineCount == 0)
            #expect(renderer.pipelineCache.libraryCount == 0)
            #expect(renderer.bufferUploader.cachedCount == 0)
        }

        @Test("Readback rejects a non-offscreen canvas")
        func readbackRejectsLayerCanvas() async throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let canvas = CAMetalLayerCanvas(pixelFormat: .bgra8Unorm, device: device)
            let renderer = try MetalRenderer(canvas: canvas)
            do {
                _ = try await renderer.readPixels()
                Issue.record("Expected readbackFailed error")
            } catch let error as MetalRenderError {
                guard case .readbackFailed = error else {
                    Issue.record("Unexpected error: \(error)")
                    return
                }
            } catch {
                Issue.record("Unexpected error: \(error)")
            }
        }

        @Test("Renderer accepts custom pixel formats")
        func customPixelFormat() async throws {
            let renderer = try MetalRenderer(
                offscreenWidth: 2,
                offscreenHeight: 2,
                pixelFormat: .rgba8Unorm,
            )
            renderer.setClearColor(Color(0, 1, 0), alpha: 1)
            renderer.clear()
            let readback = try await renderer.readPixels()
            #expect(Array(readback.pixels.prefix(4)) == [0, 255, 0, 255])
        }

        @Test("Reports frame, upload, compilation, and wait counters")
        func reportsDiagnostics() async throws {
            let renderer = try MetalRenderer(offscreenWidth: 8, offscreenHeight: 8)
            defer { renderer.dispose() }
            let framesBefore = renderer.renderedFrameCount
            let geometryBefore = renderer.geometryUploadCount
            let pipelinesBefore = renderer.pipelineCompilationCount
            let allocationsBefore = renderer.bufferAllocationCount
            let scene = Scene()
            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 0, 4)
            let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
            scene.add(mesh)
            renderer.render(scene, camera)
            #expect(renderer.renderedFrameCount > framesBefore)
            #expect(renderer.geometryUploadCount > geometryBefore)
            #expect(renderer.pipelineCompilationCount > pipelinesBefore)
            #expect(renderer.bufferAllocationCount >= allocationsBefore)
            _ = try await renderer.readPixels()
            let waitsBeforeAsyncReadback = renderer.synchronousGPUWaitCount
            let target = try MetalRenderTarget(width: 8, height: 8)
            defer { target.dispose() }
            renderer.setRenderTarget(target)
            renderer.render(scene, camera)
            _ = try renderer.readRenderTargetPixels(target)
            #expect(renderer.synchronousGPUWaitCount > waitsBeforeAsyncReadback)
        }

        @Test("Prewarms built-in pipelines off the main actor")
        func prewarmsBuiltInPipelines() async throws {
            let renderer = try MetalRenderer(offscreenWidth: 8, offscreenHeight: 8)
            defer { renderer.dispose() }
            #expect(renderer.pipelineCache.pipelineCount == 0)
            await renderer.prewarmBuiltInPipelines()
            let count = renderer.pipelineCache.pipelineCount
            #expect(count >= 10)
            await renderer.prewarmBuiltInPipelines()
            #expect(renderer.pipelineCache.pipelineCount == count)
            let scene = Scene()
            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 0, 4)
            scene.add(Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial()))
            renderer.render(scene, camera)
            #expect(renderer.pipelineCache.pipelineCount == count)
        }
    }
#endif
