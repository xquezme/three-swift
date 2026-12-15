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
    @Suite("BackgroundRendering")
    struct BackgroundRenderTests {
        @Test("Background shader variants compile with Metal")
        func shaderCompiles() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let variants: [[String: String]] = [
                ["BACKGROUND_PLANE": ""],
                ["BACKGROUND_EQUIRECT": "", "SRGB_TRANSFER": ""],
                ["BACKGROUND_CUBE": ""],
                ["BACKGROUND_CUBE": "", "BACKGROUND_PMREM": "", "TONE_MAPPING": "", "TONE_MAPPING_ACES": ""],
            ]
            for defines in variants {
                let source = try BackgroundShader.make(defines: defines)
                do {
                    let library = try device.makeLibrary(source: source, options: nil)
                    #expect(library.makeFunction(name: BackgroundShader.vertexFunction) != nil)
                    #expect(library.makeFunction(name: BackgroundShader.fragmentFunction) != nil)
                } catch {
                    Issue.record("Background shader failed to compile for \(defines): \(error)")
                }
            }
        }

        @Test("Equirectangular background samples sky directions")
        func equirectBackground() async throws {
            let renderer = try BackgroundRenderTestsPrivateSupport.makeBackgroundRenderer()
            let scene = Scene()
            scene.background = BackgroundRenderTestsPrivateSupport.gradientBackgroundTexture()
            let camera = PerspectiveCamera(60, 1, 0.1, 100)
            camera.position.set(0, 0, 0)
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            let center = BackgroundRenderTestsPrivateSupport.backgroundPixel(readback, 32, 32)
            #expect(abs(Int(center[0]) - Int((Float(0.25).linearToSRGB() * 255).rounded())) <= 8)
            #expect(abs(Int(center[1]) - Int((Float(0.5).linearToSRGB() * 255).rounded())) <= 8)
            #expect(center[2] == 0)

            let top = BackgroundRenderTestsPrivateSupport.backgroundPixel(readback, 32, 4)
            let bottom = BackgroundRenderTestsPrivateSupport.backgroundPixel(readback, 32, 60)
            #expect(top[1] > center[1] + 20)
            #expect(bottom[1] < center[1] - 20)
            let left = BackgroundRenderTestsPrivateSupport.backgroundPixel(readback, 4, 32)
            let right = BackgroundRenderTestsPrivateSupport.backgroundPixel(readback, 60, 32)
            #expect(right[0] > left[0] + 10)
        }

        @Test("Background intensity scales texture output")
        func backgroundIntensity() async throws {
            let renderer = try BackgroundRenderTestsPrivateSupport.makeBackgroundRenderer()
            let scene = Scene()
            scene.background = BackgroundRenderTestsPrivateSupport.gradientBackgroundTexture()
            scene.backgroundIntensity = 0.5
            let camera = PerspectiveCamera(60, 1, 0.1, 100)
            renderer.render(scene, camera)
            let dim = BackgroundRenderTestsPrivateSupport.backgroundPixel(try await renderer.readPixels(), 32, 32)
            scene.backgroundIntensity = 1
            renderer.render(scene, camera)
            let full = BackgroundRenderTestsPrivateSupport.backgroundPixel(try await renderer.readPixels(), 32, 32)
            #expect(Int(full[1]) > Int(dim[1]) + 40)
        }

        @Test("Cube background renders the matching face and honors rotation")
        func cubeBackground() async throws {
            let renderer = try BackgroundRenderTestsPrivateSupport.makeBackgroundRenderer()
            let cube = EnvironmentFixture.solidCubeFaces(colors: [
                SIMD3(1, 0, 0),
                SIMD3(0, 1, 0),
                SIMD3(0, 0, 1),
                SIMD3(1, 1, 0),
                SIMD3(0, 1, 1),
                SIMD3(1, 0, 1),
            ])
            let scene = Scene()
            scene.background = cube
            let camera = PerspectiveCamera(60, 1, 0.1, 100)
            renderer.render(scene, camera)
            let front = BackgroundRenderTestsPrivateSupport.backgroundPixel(try await renderer.readPixels(), 32, 32)
            #expect(front[0] > 240)
            #expect(front[1] < 15)
            #expect(front[2] > 240)

            scene.backgroundRotation.y = Float.pi
            renderer.render(scene, camera)
            let rotated = BackgroundRenderTestsPrivateSupport.backgroundPixel(try await renderer.readPixels(), 32, 32)
            #expect(rotated[0] < 15)
            #expect(rotated[1] > 240)
            #expect(rotated[2] > 240)
        }

        @Test("Two-dimensional background texture fills the viewport")
        func planarBackground() async throws {
            let renderer = try BackgroundRenderTestsPrivateSupport.makeBackgroundRenderer()
            let bytes: [UInt8] = [0, 128, 255, 255, 0, 128, 255, 255, 0, 128, 255, 255, 0, 128, 255, 255]
            let texture = DataTexture(
                data: Data(bytes),
                width: 2,
                height: 2,
                format: RGBAFormat,
                type: UnsignedByteType,
                colorSpace: SRGBColorSpace,
            )
            texture.magFilter = LinearFilter
            texture.minFilter = LinearFilter
            let scene = Scene()
            scene.background = texture
            let camera = PerspectiveCamera(60, 1, 0.1, 100)
            renderer.render(scene, camera)
            let center = BackgroundRenderTestsPrivateSupport.backgroundPixel(try await renderer.readPixels(), 32, 32)
            #expect(abs(Int(center[0]) - 0) <= 2)
            #expect(abs(Int(center[1]) - 128) <= 2)
            #expect(abs(Int(center[2]) - 255) <= 2)
        }

        @Test("Blurred equirectangular background uses a PMREM mip")
        func blurredBackground() async throws {
            let renderer = try BackgroundRenderTestsPrivateSupport.makeBackgroundRenderer()
            let scene = Scene()
            scene.background = EnvironmentFixture.equirectTexture()
            scene.backgroundBlurriness = 1.0
            let camera = PerspectiveCamera(60, 1, 0.1, 100)
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            let blurred = BackgroundRenderTestsPrivateSupport.backgroundPixel(readback, 32, 32)
            #expect(blurred.count >= 3)
            #expect(
                Int(blurred[0]) + Int(blurred[1]) + Int(blurred[2]) > 20
            )
        }
    }
    private enum BackgroundRenderTestsPrivateSupport {
        static func backgroundPixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
            let offset = (y * readback.width + x) * 4
            return Array(readback.pixels[offset..<(offset + 4)])
        }

        @MainActor
        static func gradientBackgroundTexture() -> DataTexture {
            let width = 64
            let height = 32
            var bytes = [UInt8](repeating: 255, count: width * height * 4)
            for y in 0..<height {
                let v = (Float(y) + 0.5) / Float(height)
                for x in 0..<width {
                    let u = (Float(x) + 0.5) / Float(width)
                    let index = (y * width + x) * 4
                    bytes[index] = UInt8((u * 255).rounded())
                    bytes[index + 1] = UInt8((v * 255).rounded())
                    bytes[index + 2] = 0
                }
            }
            let texture = DataTexture(
                data: Data(bytes),
                width: width,
                height: height,
                format: RGBAFormat,
                type: UnsignedByteType,
                colorSpace: LinearSRGBColorSpace,
            )
            texture.mapping = EquirectangularReflectionMapping
            texture.wrapS = RepeatWrapping
            texture.wrapT = ClampToEdgeWrapping
            texture.magFilter = LinearFilter
            texture.minFilter = LinearFilter
            return texture
        }

        @MainActor
        static func makeBackgroundRenderer() throws -> MetalRenderer {
            _ = try #require(MTLCreateSystemDefaultDevice())
            return try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        }
    }

#endif
