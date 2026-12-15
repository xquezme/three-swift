#if canImport(Metal)
    import Testing
    import simd
    @testable import ThreeRenderMetal

    @Suite("Uniform memory layout")
    struct UniformMemoryLayoutTests {
        @Test("Background uniform mirror matches the MSL layout")
        func backgroundLayout() {
            UniformLayoutTestSupportSupport.expectUniformLayout(ThreeBackgroundUniforms.self, size: 180, stride: 192)
            UniformLayoutTestSupportSupport.expectUniformOffsets(
                ThreeBackgroundUniforms.self,
                [
                    ("inverseViewProjection", \ThreeBackgroundUniforms.inverseViewProjection, 0),
                    ("rotation", \ThreeBackgroundUniforms.rotation, 64),
                    ("uvTransform", \ThreeBackgroundUniforms.uvTransform, 112),
                    ("backgroundIntensity", \ThreeBackgroundUniforms.backgroundIntensity, 160),
                    ("backgroundBlurriness", \ThreeBackgroundUniforms.backgroundBlurriness, 164),
                    ("envMapMaxLod", \ThreeBackgroundUniforms.envMapMaxLod, 168),
                    ("reversedDepth", \ThreeBackgroundUniforms.reversedDepth, 172),
                    ("toneMappingExposure", \ThreeBackgroundUniforms.toneMappingExposure, 176),
                ],
            )
        }

        @Test("Environment uniform mirror matches the MSL layout")
        func environmentLayout() {
            UniformLayoutTestSupportSupport.expectUniformLayout(ThreeEnvironmentUniforms.self, size: 104, stride: 112)
            UniformLayoutTestSupportSupport.expectUniformOffsets(
                ThreeEnvironmentUniforms.self,
                [
                    ("viewToWorld", \ThreeEnvironmentUniforms.viewToWorld, 0),
                    ("envMapRotation", \ThreeEnvironmentUniforms.envMapRotation, 48),
                    ("envMapIntensity", \ThreeEnvironmentUniforms.envMapIntensity, 96),
                    ("envMapMaxLod", \ThreeEnvironmentUniforms.envMapMaxLod, 100),
                ],
            )
        }

        @Test("Direct binding writes float values at MSL offsets")
        func directBindingValues() {
            var uniforms = ThreeSpriteUniforms(
                modelViewMatrix: matrix_identity_float4x4,
                modelMatrix: matrix_identity_float4x4,
                projectionMatrix: matrix_identity_float4x4,
                mapTransform: matrix_identity_float3x3,
                color: SIMD4<Float>(1, 2, 3, 4),
                fogColor: SIMD3<Float>(5, 6, 7),
                center: SIMD2<Float>(8, 9),
                rotation: 10,
                opacity: 11,
                alphaTest: 12,
                fogNear: 13,
                fogFar: 14,
                fogDensity: 15,
                toneMappingExposure: 16,
            )
            var bytes: [UInt8] = []
            withUnsafeBytes(of: &uniforms) { bytes = Array($0) }
            #expect(bytes.count == MemoryLayout<ThreeSpriteUniforms>.size)
            func float(at offset: Int) -> Float {
                let bits =
                    UInt32(bytes[offset])
                    | (UInt32(bytes[offset + 1]) << 8)
                    | (UInt32(bytes[offset + 2]) << 16)
                    | (UInt32(bytes[offset + 3]) << 24)
                return Float(bitPattern: bits)
            }
            #expect(float(at: 240) == 1)
            #expect(float(at: 252) == 4)
            #expect(float(at: 256) == 5)
            #expect(float(at: 272) == 8)
            #expect(float(at: 276) == 9)
            #expect(float(at: 280) == 10)
            #expect(float(at: 284) == 11)
            #expect(float(at: 304) == 16)
        }
    }
#endif
