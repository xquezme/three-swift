#if canImport(Metal)
    import CoreGraphics
    import Metal
    import Testing
    @_spi(ThreeSwiftInternal) import ThreeCore
    @_spi(ThreeSwiftInternal) import ThreeGeometries
    import ThreeMaterials
    @_spi(ThreeSwiftInternal) import ThreeMath
    @_spi(ThreeSwiftInternal) import ThreeObjects
    import ThreeRenderMetal
    @testable import ThreeRenderMetal

    @MainActor
    private final class WrappedOffscreenCanvas: MetalCanvas {
        let base: OffscreenMetalCanvas
        var presentCount = 0

        init(base: OffscreenMetalCanvas) {
            self.base = base
        }

        var drawableSize: SIMD2<Float> {
            get { base.drawableSize }
            set { base.drawableSize = newValue }
        }

        var pixelFormat: MTLPixelFormat { base.pixelFormat }
        var sampleCount: Int { base.sampleCount }

        func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor? {
            base.makeRenderPassDescriptor(clearColor: clearColor)
        }

        func present(commandBuffer: any MTLCommandBuffer) {
            presentCount += 1
        }
    }

    @MainActor
    @Suite("GPUCommandEngine")
    struct GPUCommandEngineTests {
        private func makeRenderer(_ canvas: MetalCanvas) throws -> MetalRenderer {
            _ = try #require(MTLCreateSystemDefaultDevice())
            return try MetalRenderer(canvas: canvas)
        }

        private func makeCamera() -> OrthographicCamera {
            let camera = OrthographicCamera(-2, 2, 2, -2, 0.1, 100)
            camera.position.set(0, 0, 5)
            return camera
        }

        private func makeScene(color: Color) -> Scene {
            let scene = Scene()
            scene.background = color
            return scene
        }

        @Test("Records frames off the main actor and presents the last frame")
        func offMainRecordingOrder() async throws {
            let canvas = try OffscreenMetalCanvas(
                device: try #require(MTLCreateSystemDefaultDevice()),
                width: 8,
                height: 8,
            )
            let renderer = try makeRenderer(canvas)
            let camera = makeCamera()
            renderer.render(makeScene(color: Color(1, 0, 0)), camera)
            renderer.render(makeScene(color: Color(0, 1, 0)), camera)
            renderer.render(makeScene(color: Color(0, 0, 1)), camera)
            let readback = try await renderer.readPixels()
            #expect(Array(readback.pixels[0..<4]) == [0, 0, 255, 255])
        }

        @Test("Flushes recorded frames before direct command queue work")
        func flushBarrier() throws {
            let renderer = try MetalRenderer(offscreenWidth: 4, offscreenHeight: 4)
            let target = try MetalRenderTarget(
                device: renderer.device,
                width: 4,
                height: 4,
                pixelFormat: .rgba8Unorm,
                depthFormat: .invalid,
            )
            renderer.setRenderTarget(target)
            renderer.render(makeScene(color: Color(1, 0, 0)), makeCamera())
            renderer.flush()
            let texture = try #require(target.colorTexture)
            let bytesPerRow = 4 * 4
            let buffer = try #require(
                renderer.device.makeBuffer(length: bytesPerRow * 4, options: .storageModeShared)
            )
            let commandBuffer = try #require(renderer.commandQueue.makeCommandBuffer())
            let blit = try #require(commandBuffer.makeBlitCommandEncoder())
            blit.copy(
                from: texture,
                sourceSlice: 0,
                sourceLevel: 0,
                sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
                sourceSize: MTLSize(width: 4, height: 4, depth: 1),
                to: buffer,
                destinationOffset: 0,
                destinationBytesPerRow: bytesPerRow,
                destinationBytesPerImage: bytesPerRow * 4,
            )
            blit.endEncoding()
            commandBuffer.commit()
            commandBuffer.waitUntilCompleted()
            let bytes = buffer.contents().assumingMemoryBound(to: UInt8.self)
            #expect([bytes[0], bytes[1], bytes[2], bytes[3]] == [255, 0, 0, 255])
        }

        @Test("Falls back to immediate encoding for custom canvases")
        func customCanvasFallback() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let base = try OffscreenMetalCanvas(device: device, width: 8, height: 8, pixelFormat: .rgba8Unorm)
            let canvas = WrappedOffscreenCanvas(base: base)
            let renderer = try makeRenderer(canvas)
            renderer.render(makeScene(color: Color(0, 1, 0)), makeCamera())
            let pixels = try base.readbackRGBA8(using: renderer.commandQueue)
            #expect(Array(pixels[0..<4]) == [0, 255, 0, 255])
            #expect(canvas.presentCount == 1)
        }
    }
#endif
