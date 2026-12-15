#if canImport(Metal)
    import Metal
    import simd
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
    @Suite("ToneMapping")
    struct ToneMappingTests {
        @Test("Tone mapping constants match Three.js values")
        func constants() {
            #expect(NoToneMapping == .noToneMapping)
            #expect(LinearToneMapping == .linear)
            #expect(ReinhardToneMapping == .reinhard)
            #expect(CineonToneMapping == .cineon)
            #expect(ACESFilmicToneMapping == .acesFilmic)
            #expect(CustomToneMapping == .custom)
            #expect(AgXToneMapping == .agx)
            #expect(NeutralToneMapping == .neutral)
            #expect(ToneMapping.allCases.map(\.rawValue) == Array(0...7))
        }

        @Test("Each tone mapping mode matches the expected output color")
        func modesMatchFormula() async throws {
            let color = SIMD3<Float>(0.18, 0.32, 0.55)
            let modes: [ToneMapping] = [
                .noToneMapping,
                .linear,
                .reinhard,
                .cineon,
                .acesFilmic,
                .custom,
                .agx,
                .neutral,
            ]
            for mode in modes {
                for exposure in [Float(1), Float(2)] {
                    let renderer = try ToneMappingTestsPrivateSupport.makeToneMappingRenderer()
                    renderer.toneMapping = mode
                    renderer.toneMappingExposure = exposure
                    let pixel = try await ToneMappingTestsPrivateSupport.renderFlatColor(
                        renderer: renderer,
                        color: Color(color.x, color.y, color.z),
                    )
                    let expected = ToneMappingTestsPrivateSupport.expectedToneMap(
                        mode,
                        color: color,
                        exposure: exposure,
                    )
                    let channels: [Float] = [expected.x, expected.y, expected.z]
                    for channel in 0..<3 {
                        let expectedByte = Int(((channels[channel]).linearToSRGB() * 255).rounded())
                        #expect(
                            abs(Int(pixel[channel]) - expectedByte) <= 2,
                            "mode \(mode) exposure \(exposure) channel \(channel): got \(pixel[channel]) expected \(expectedByte)",
                        )
                    }
                    #expect(pixel[3] == 255)
                }
            }
        }

        @Test("Tone mapping defaults leave linear output unchanged")
        func defaultNoToneMapping() async throws {
            let renderer = try ToneMappingTestsPrivateSupport.makeToneMappingRenderer()
            #expect(renderer.toneMapping == NoToneMapping)
            #expect(renderer.toneMappingExposure == 1)
            let pixel = try await ToneMappingTestsPrivateSupport.renderFlatColor(
                renderer: renderer,
                color: Color(0.25, 0.5, 0.75),
            )
            let expected: [Float] = [0.25, 0.5, 0.75]
            for channel in 0..<3 {
                let expectedByte = Int(((expected[channel]).linearToSRGB() * 255).rounded())
                #expect(abs(Int(pixel[channel]) - expectedByte) <= 2)
            }
        }

        @Test("toneMapped false bypasses the renderer operator")
        func toneMappedBypass() async throws {
            let renderer = try ToneMappingTestsPrivateSupport.makeToneMappingRenderer()
            renderer.toneMapping = ACESFilmicToneMapping
            renderer.toneMappingExposure = 2
            let pixel = try await ToneMappingTestsPrivateSupport.renderFlatColor(
                renderer: renderer,
                color: Color(0.4, 0.5, 0.6),
                toneMapped: false,
            )
            let expected: [Float] = [0.4, 0.5, 0.6]
            for channel in 0..<3 {
                let expectedByte = Int(((expected[channel]).linearToSRGB() * 255).rounded())
                #expect(abs(Int(pixel[channel]) - expectedByte) <= 2)
            }
        }

        @Test("Changing exposure reuses compiled pipelines")
        func exposureUpdatesWithoutPipelineRebuild() async throws {
            let renderer = try ToneMappingTestsPrivateSupport.makeToneMappingRenderer()
            renderer.toneMapping = ACESFilmicToneMapping
            renderer.toneMappingExposure = 1
            let color = Color(0.3, 0.4, 0.5)
            let first = try await ToneMappingTestsPrivateSupport.renderFlatColor(renderer: renderer, color: color)
            let pipelineCount = renderer.pipelineCache.pipelineCount

            renderer.toneMappingExposure = 3
            let second = try await ToneMappingTestsPrivateSupport.renderFlatColor(renderer: renderer, color: color)
            #expect(renderer.pipelineCache.pipelineCount == pipelineCount)
            #expect(second[0] > first[0])
            let expected = ToneMappingTestsPrivateSupport.toneMapACES(SIMD3<Float>(0.3, 0.4, 0.5), 3)
            let expectedByte = Int(((expected.x).linearToSRGB() * 255).rounded())
            #expect(abs(Int(second[0]) - expectedByte) <= 2)
        }

        @Test("Switching tone mapping mode selects a new shader variant")
        func switchingModeRebuildsPipeline() async throws {
            let renderer = try ToneMappingTestsPrivateSupport.makeToneMappingRenderer()
            renderer.toneMapping = LinearToneMapping
            let color = Color(0.3, 0.4, 0.5)
            _ = try await ToneMappingTestsPrivateSupport.renderFlatColor(renderer: renderer, color: color)
            let linearCount = renderer.pipelineCache.pipelineCount
            renderer.toneMapping = AgXToneMapping
            _ = try await ToneMappingTestsPrivateSupport.renderFlatColor(renderer: renderer, color: color)
            #expect(renderer.pipelineCache.pipelineCount > linearCount)
        }

        @Test("Tone mapping applies to lit Standard material")
        func standardMaterialToneMapping() async throws {
            let renderer = try ToneMappingTestsPrivateSupport.makeToneMappingRenderer()
            renderer.toneMapping = ACESFilmicToneMapping
            renderer.toneMappingExposure = 1
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshStandardMaterial(
                parameters: .init(
                    color: 0x000000,
                    emissive: Color(0.8, 0.5, 0.25),
                    emissiveIntensity: 1,
                )
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, ToneMappingTestsPrivateSupport.makeFullScreenCamera())
            let pixel = ToneMappingTestsPrivateSupport.toneMapPixel(try await renderer.readPixels())
            let expected = ToneMappingTestsPrivateSupport.toneMapACES(SIMD3<Float>(0.8, 0.5, 0.25), 1)
            let channels: [Float] = [expected.x, expected.y, expected.z]
            for channel in 0..<3 {
                let expectedByte = Int(((channels[channel]).linearToSRGB() * 255).rounded())
                #expect(abs(Int(pixel[channel]) - expectedByte) <= 2)
            }
        }

        @Test("Tone mapping applies to lines, points, and sprites")
        func linePointsSpriteToneMapping() async throws {
            let color = Color(0.8, 0.8, 0.8)
            let expected = ToneMappingTestsPrivateSupport.toneMapACES(SIMD3<Float>(0.8, 0.8, 0.8), 1)
            let expectedByte = Int(((expected.x).linearToSRGB() * 255).rounded())

            let renderer = try ToneMappingTestsPrivateSupport.makeToneMappingRenderer(width: 128, height: 128)
            renderer.toneMapping = ACESFilmicToneMapping

            func render(_ object: Object3D, check pixel: (MetalReadback) throws -> [UInt8]) async throws {
                let scene = Scene()
                scene.background = Color(0, 0, 0)
                scene.add(object)
                let camera = OrthographicCamera(-2, 2, 2, -2, 0.1, 100)
                camera.position.set(0, 0, 5)
                renderer.render(scene, camera)
                let readback = try await renderer.readPixels()
                #expect(abs(Int(try pixel(readback)[0]) - expectedByte) <= 2)
            }

            let lineGeometry = BufferGeometry()
            lineGeometry.setAttribute(.position, Float32BufferAttribute([-1, 0, 0, 1, 0, 0], 3))
            try await render(Line(lineGeometry, LineBasicMaterial(parameters: .init(color: color)))) { readback in
                for y in 54...74 {
                    for x in 56...72 {
                        let offset = (y * readback.width + x) * 4
                        let pixel = Array(readback.pixels[offset..<(offset + 3)])
                        if pixel[0] > 10 { return pixel + [255] }
                    }
                }
                return [0, 0, 0, 255]
            }

            let pointGeometry = BufferGeometry()
            pointGeometry.setAttribute(.position, Float32BufferAttribute([0, 0, 0], 3))
            let points = Points(pointGeometry, PointsMaterial(parameters: .init(color: color, size: 12)))
            try await render(points) { readback in
                let offset = ((readback.height / 2) * readback.width + readback.width / 2) * 4
                return Array(readback.pixels[offset..<(offset + 4)])
            }

            let sprite = Sprite(SpriteMaterial(parameters: .init(color: color)))
            try await render(sprite) { readback in
                let offset = ((readback.height / 2) * readback.width + readback.width / 2) * 4
                return Array(readback.pixels[offset..<(offset + 4)])
            }
        }

        @Test("Tone mapping applies before sRGB transfer on a linear canvas")
        func toneMappingBeforeSRGBTransfer() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 16,
                offscreenHeight: 16,
                pixelFormat: .bgra8Unorm,
            )
            renderer.toneMapping = LinearToneMapping
            renderer.toneMappingExposure = 2
            let pixel = try await ToneMappingTestsPrivateSupport.renderFlatColor(
                renderer: renderer,
                color: Color(0.25, 0.5, 0.75),
            )
            let expected = ToneMappingTestsPrivateSupport.toneMapLinear(SIMD3<Float>(0.25, 0.5, 0.75), 2)
            let channels: [Float] = [expected.x, expected.y, expected.z]
            for channel in 0..<3 {
                let expectedByte = Int(((channels[channel]).linearToSRGB() * 255).rounded())
                #expect(abs(Int(pixel[channel]) - expectedByte) <= 2)
            }
        }
    }
    private enum ToneMappingTestsPrivateSupport {
        static func toneMapMatrix(
            _ c0: SIMD3<Float>,
            _ c1: SIMD3<Float>,
            _ c2: SIMD3<Float>,
        ) -> simd_float3x3 {
            simd_float3x3(columns: (c0, c1, c2))
        }

        static func toneMapClamp(_ value: SIMD3<Float>) -> SIMD3<Float> {
            simd_clamp(value, SIMD3<Float>(repeating: 0), SIMD3<Float>(repeating: 1))
        }

        static func toneMapLinear(_ color: SIMD3<Float>, _ exposure: Float) -> SIMD3<Float> {
            ToneMappingTestsPrivateSupport.toneMapClamp(color * exposure)
        }

        static func toneMapReinhard(_ color: SIMD3<Float>, _ exposure: Float) -> SIMD3<Float> {
            let exposed = color * exposure
            return ToneMappingTestsPrivateSupport.toneMapClamp(exposed / (SIMD3<Float>(repeating: 1) + exposed))
        }

        static func toneMapCineon(_ color: SIMD3<Float>, _ exposure: Float) -> SIMD3<Float> {
            let exposed = simd_max(SIMD3<Float>(repeating: 0), color * exposure - SIMD3<Float>(repeating: 0.004))
            let numerator = exposed * (6.2 * exposed + SIMD3<Float>(repeating: 0.5))
            let denominator = exposed * (6.2 * exposed + SIMD3<Float>(repeating: 1.7)) + SIMD3<Float>(repeating: 0.06)
            let ratio = numerator / denominator
            return SIMD3<Float>(pow(ratio.x, 2.2), pow(ratio.y, 2.2), pow(ratio.z, 2.2))
        }

        static func toneMapACES(_ color: SIMD3<Float>, _ exposure: Float) -> SIMD3<Float> {
            let input = ToneMappingTestsPrivateSupport.toneMapMatrix(
                SIMD3<Float>(0.59719, 0.07600, 0.02840),
                SIMD3<Float>(0.35458, 0.90834, 0.13383),
                SIMD3<Float>(0.04823, 0.01566, 0.83777),
            )
            let output = ToneMappingTestsPrivateSupport.toneMapMatrix(
                SIMD3<Float>(1.60475, -0.10208, -0.00327),
                SIMD3<Float>(-0.53108, 1.10813, -0.07276),
                SIMD3<Float>(-0.07367, -0.00605, 1.07602),
            )
            var value = simd_mul(input, color * (exposure / 0.6))
            let a = value * (value + SIMD3<Float>(repeating: 0.0245786)) - SIMD3<Float>(repeating: 0.000090537)
            let b = value * (0.983729 * value + SIMD3<Float>(repeating: 0.4329510)) + SIMD3<Float>(repeating: 0.238081)
            value = a / b
            value = simd_mul(output, value)
            return ToneMappingTestsPrivateSupport.toneMapClamp(value)
        }

        static func agxContrast(_ x: SIMD3<Float>) -> SIMD3<Float> {
            let x2 = x * x
            let x4 = x2 * x2
            return 15.5 * x4 * x2
                - 40.14 * x4 * x
                + 31.96 * x4
                - 6.868 * x2 * x
                + 0.4298 * x2
                + 0.1191 * x
                - 0.00232
        }

        static func toneMapAgX(_ color: SIMD3<Float>, _ exposure: Float) -> SIMD3<Float> {
            let rec2020ToSRGB = ToneMappingTestsPrivateSupport.toneMapMatrix(
                SIMD3<Float>(1.6605, -0.1246, -0.0182),
                SIMD3<Float>(-0.5876, 1.1329, -0.1006),
                SIMD3<Float>(-0.0728, -0.0083, 1.1187),
            )
            let srgbToRec2020 = ToneMappingTestsPrivateSupport.toneMapMatrix(
                SIMD3<Float>(0.6274, 0.0691, 0.0164),
                SIMD3<Float>(0.3293, 0.9195, 0.0880),
                SIMD3<Float>(0.0433, 0.0113, 0.8956),
            )
            let inset = ToneMappingTestsPrivateSupport.toneMapMatrix(
                SIMD3<Float>(0.856627153315983, 0.137318972929847, 0.11189821299995),
                SIMD3<Float>(0.0951212405381588, 0.761241990602591, 0.0767994186031903),
                SIMD3<Float>(0.0482516061458583, 0.101439036467562, 0.811302368396859),
            )
            let outset = ToneMappingTestsPrivateSupport.toneMapMatrix(
                SIMD3<Float>(1.1271005818144368, -0.1413297634984383, -0.14132976349843826),
                SIMD3<Float>(-0.11060664309660323, 1.157823702216272, -0.11060664309660294),
                SIMD3<Float>(-0.016493938717834573, -0.016493938717834257, 1.2519364065950405),
            )
            let minEv: Float = -12.47393
            let maxEv: Float = 4.026069

            var value = color * exposure
            value = simd_mul(srgbToRec2020, value)
            value = simd_mul(inset, value)
            value = simd_max(value, SIMD3<Float>(repeating: 1e-10))
            value = SIMD3<Float>(log2(value.x), log2(value.y), log2(value.z))
            value = (value - SIMD3<Float>(repeating: minEv)) / (maxEv - minEv)
            value = simd_clamp(value, SIMD3<Float>(repeating: 0), SIMD3<Float>(repeating: 1))
            value = ToneMappingTestsPrivateSupport.agxContrast(value)
            value = simd_mul(outset, value)
            value = simd_max(SIMD3<Float>(repeating: 0), value)
            value = SIMD3<Float>(pow(value.x, 2.2), pow(value.y, 2.2), pow(value.z, 2.2))
            value = simd_mul(rec2020ToSRGB, value)
            return simd_clamp(value, SIMD3<Float>(repeating: 0), SIMD3<Float>(repeating: 1))
        }

        static func toneMapNeutral(_ color: SIMD3<Float>, _ exposure: Float) -> SIMD3<Float> {
            let startCompression: Float = 0.8 - 0.04
            let desaturation: Float = 0.15
            var value = color * exposure
            let x = min(value.x, min(value.y, value.z))
            let offset = x < 0.08 ? x - 6.25 * x * x : 0.04
            value -= SIMD3<Float>(repeating: offset)
            let peak = max(value.x, max(value.y, value.z))
            if peak < startCompression {
                return value
            }
            let d = 1 - startCompression
            let newPeak = 1 - d * d / (peak + d - startCompression)
            value *= newPeak / peak
            let g = 1 - 1 / (desaturation * (peak - newPeak) + 1)
            return simd_mix(value, SIMD3<Float>(repeating: newPeak), SIMD3<Float>(repeating: g))
        }

        static func expectedToneMap(
            _ mode: ToneMapping,
            color: SIMD3<Float>,
            exposure: Float,
        ) -> SIMD3<Float> {
            switch mode {
            case .noToneMapping: return ToneMappingTestsPrivateSupport.toneMapClamp(color)
            case .linear: return ToneMappingTestsPrivateSupport.toneMapLinear(color, exposure)
            case .reinhard: return ToneMappingTestsPrivateSupport.toneMapReinhard(color, exposure)
            case .cineon: return ToneMappingTestsPrivateSupport.toneMapCineon(color, exposure)
            case .acesFilmic: return ToneMappingTestsPrivateSupport.toneMapACES(color, exposure)
            case .custom: return ToneMappingTestsPrivateSupport.toneMapClamp(color)
            case .agx: return ToneMappingTestsPrivateSupport.toneMapAgX(color, exposure)
            case .neutral: return ToneMappingTestsPrivateSupport.toneMapNeutral(color, exposure)
            }
        }

        @MainActor
        static func makeToneMappingRenderer(width: Int = 16, height: Int = 16) throws -> MetalRenderer {
            _ = try #require(MTLCreateSystemDefaultDevice())
            return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
        }

        @MainActor
        static func makeFullScreenCamera() -> OrthographicCamera {
            let camera = OrthographicCamera(-1, 1, 1, -1, 0.1, 100)
            camera.position.set(0, 0, 5)
            return camera
        }

        static func toneMapPixel(_ readback: MetalReadback) -> [UInt8] {
            let offset = ((readback.height / 2) * readback.width + readback.width / 2) * 4
            return Array(readback.pixels[offset..<(offset + 4)])
        }

        @MainActor
        static func renderFlatColor(
            renderer: MetalRenderer,
            color: Color,
            toneMapped: Bool = true,
            material: (MeshBasicMaterial) -> Void = { _ in },
        ) async throws -> [UInt8] {
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let basic = MeshBasicMaterial()
            basic.color = color
            basic.toneMapped = toneMapped
            material(basic)
            scene.add(Mesh(PlaneGeometry(4, 4), basic))
            renderer.render(scene, ToneMappingTestsPrivateSupport.makeFullScreenCamera())
            return ToneMappingTestsPrivateSupport.toneMapPixel(try await renderer.readPixels())
        }
    }

#endif
