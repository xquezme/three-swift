#if canImport(Metal)
    import Metal
    import Testing
    @_spi(ThreeSwiftInternal) import ThreeCore
    @_spi(ThreeSwiftInternal) import ThreeGeometries
    @_spi(ThreeSwiftInternal) import ThreeObjects
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("Metal quality and upload budget", .enabled(if: MTLCreateSystemDefaultDevice() != nil))
    struct MetalQualityTests {
        @Test("Adaptive quality reduces optional work under thermal and low power pressure")
        func adaptiveQuality() throws {
            let renderer = try MetalRenderer(offscreenWidth: 4, offscreenHeight: 4)
            defer { renderer.dispose() }
            var changes: [MetalQualitySettings] = []
            renderer.onQualityChange = { changes.append($0) }
            #expect(renderer.effectiveQuality == MetalQualitySettings())

            renderer.qualitySettings = MetalQualitySettings(adaptsToDeviceConditions: true)
            #expect(renderer.effectiveQuality.shadowUpdateInterval == 1)
            #expect(renderer.effectiveQuality.environmentRefreshInterval == 1)
            #expect(renderer.effectiveQuality.uploadBudgetBytes == 0)

            renderer.updateQuality(thermalState: .serious, lowPowerMode: true)
            #expect(renderer.effectiveQuality.shadowUpdateInterval == 2)
            #expect(renderer.effectiveQuality.environmentRefreshInterval == 2)
            #expect(renderer.effectiveQuality.uploadBudgetBytes == 2 * 1024 * 1024)

            renderer.updateQuality(thermalState: .critical, lowPowerMode: false)
            #expect(renderer.effectiveQuality.shadowUpdateInterval == 4)
            #expect(renderer.effectiveQuality.environmentRefreshInterval == 4)
            #expect(renderer.effectiveQuality.uploadBudgetBytes == 1024 * 1024)

            renderer.updateQuality(thermalState: .nominal, lowPowerMode: false)
            #expect(renderer.effectiveQuality.shadowUpdateInterval == 1)
            #expect(renderer.effectiveQuality.environmentRefreshInterval == 1)
            #expect(renderer.effectiveQuality.uploadBudgetBytes == 0)
            #expect(!changes.isEmpty)
        }

        @Test("Upload budget defers later uploads until the next frame")
        func uploadBudget() throws {
            let renderer = try MetalRenderer(offscreenWidth: 4, offscreenHeight: 4)
            defer { renderer.dispose() }
            renderer.qualitySettings = MetalQualitySettings(uploadBudgetBytes: 4096)
            renderer.render(Scene(), PerspectiveCamera())
            #expect(renderer.context.uploadBudget.limit == 4096)

            let budget = MetalUploadBudget()
            budget.limit = 250
            budget.beginFrame(1)
            #expect(budget.request(190))
            #expect(budget.used == 190)
            #expect(!budget.request(190))
            #expect(budget.request(190, urgent: true))
            budget.beginFrame(2)
            #expect(budget.used == 0)
            #expect(budget.request(190))

            let device = try #require(MTLCreateSystemDefaultDevice())
            let geometryBudget = MetalUploadBudget()
            geometryBudget.limit = 250
            geometryBudget.beginFrame(1)
            let uploader = GeometryUploader(
                bufferUploader: BufferUploader(device: device),
                uploadBudget: geometryBudget,
            )
            let first = BufferGeometry()
            first.setAttribute(
                .position,
                Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
            )
            #expect(try uploader.upload(first) != nil)
            let second = BufferGeometry()
            second.setAttribute(
                .position,
                Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
            )
            #expect(try uploader.upload(second) == nil)
            geometryBudget.beginFrame(2)
            #expect(try uploader.upload(second) != nil)
        }
    }
#endif
