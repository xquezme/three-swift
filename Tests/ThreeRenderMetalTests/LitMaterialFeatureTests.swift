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
    @Suite("Lit material features")
    struct LitMaterialFeatureTests {
        @Test("Normal maps respond to normalScale and derivative TBN frames")
        func normalMapResponse() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshStandardMaterial(
                parameters: .init(color: 0xffffff, roughness: 1, metalness: 0)
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let light = DirectionalLight(0xffffff, Float.pi)
            light.position.set(0, 0, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let flat = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(flat[0] > 240)

            let tilted = LitMaterialFeatureTestsPrivateSupport.litTexture(
                width: 1,
                height: 1,
                bytes: [255, 128, 128, 255],
            )
            material.normalMap = tilted
            material.normalScale = Vector2(0, 0)
            renderer.render(scene, camera)
            let scaledOff = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(scaledOff[0] > 240)

            material.normalScale = Vector2(1, 1)
            renderer.render(scene, camera)
            let perturbed = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(perturbed[0] < 100)
        }

        @Test("Bump maps perturb the surface normal from height derivatives")
        func bumpMapResponse() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshLambertMaterial(parameters: .init(color: 0xffffff))
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let light = DirectionalLight(0xffffff, Float.pi)
            light.position.set(2, 0, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let baseline = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)

            let bump = LitMaterialFeatureTestsPrivateSupport.litTexture(
                width: 2,
                height: 1,
                bytes: [0, 0, 0, 255, 255, 255, 255, 255],
            )
            material.bumpMap = bump
            material.bumpScale = 50
            renderer.render(scene, camera)
            let perturbed = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(abs(Int(perturbed[0]) - Int(baseline[0])) > 8)
        }

        @Test("Ambient occlusion samples uv, uv1, and uv2 channels with aoMapIntensity")
        func aoMapChannels() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let geometry = PlaneGeometry(4, 4)
            let count = geometry.attributes[.position]?.count ?? 0
            geometry.setAttribute(
                .uv,
                Float32BufferAttribute(Array(repeating: [Float(0.1), 0.5], count: count).flatMap { $0 }, 2),
            )
            geometry.setAttribute(
                .uv1,
                Float32BufferAttribute(Array(repeating: [Float(0.9), 0.5], count: count).flatMap { $0 }, 2),
            )
            geometry.setAttribute(
                .uv2,
                Float32BufferAttribute(Array(repeating: [Float(0.1), 0.5], count: count).flatMap { $0 }, 2),
            )
            let material = MeshStandardMaterial(
                parameters: .init(color: 0xffffff, roughness: 1, metalness: 0)
            )
            let ao = LitMaterialFeatureTestsPrivateSupport.litTexture(
                width: 2,
                height: 1,
                bytes: [
                    255, 255, 255, 255,
                    0, 0, 0, 255,
                ],
            )
            material.aoMap = ao
            scene.add(Mesh(geometry, material))
            scene.add(AmbientLight(0xffffff, .pi))
            renderer.render(scene, camera)
            let channel0 = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(channel0[0] > 240)

            ao.channel = 1
            material.aoMapIntensity = 1
            renderer.render(scene, camera)
            let channel1 = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(channel1[0] < 10)

            material.aoMapIntensity = 0
            renderer.render(scene, camera)
            let intensityZero = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(intensityZero[0] > 240)

            material.aoMapIntensity = 1
            ao.channel = 2
            renderer.render(scene, camera)
            let channel2 = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(channel2[0] > 240)
            #expect(renderer.sceneRenderer.textureCacheCount == 1)
        }

        @Test("Light maps add indirect irradiance scaled by lightMapIntensity")
        func lightMap() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshStandardMaterial(
                parameters: .init(color: 0xffffff, roughness: 1, metalness: 0)
            )
            let green = LitMaterialFeatureTestsPrivateSupport.litTexture(
                width: 1,
                height: 1,
                bytes: [0, 255, 0, 255],
                colorSpace: SRGBColorSpace,
            )
            material.lightMap = green
            material.lightMapIntensity = .pi
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, camera)
            let lit = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(lit == [0, 255, 0, 255])

            material.lightMapIntensity = 0
            renderer.render(scene, camera)
            let off = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(off == [0, 0, 0, 255])
        }

        @Test("Alpha maps cut out fragments with alphaTest")
        func alphaMapCutout() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshStandardMaterial(
                parameters: .init(color: 0xff0000, roughness: 1, metalness: 0)
            )
            material.alphaMap = LitMaterialFeatureTestsPrivateSupport.litSolid(0, 0, 0)
            material.alphaTest = 0.5
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            scene.add(AmbientLight(0xffffff, .pi))
            renderer.render(scene, camera)
            #expect(
                LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64) == [
                    0, 0, 255, 255,
                ]
            )

            material.alphaMap = LitMaterialFeatureTestsPrivateSupport.litSolid(0, 255, 0)
            renderer.render(scene, camera)
            let drawn = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(drawn == [255, 0, 0, 255])
        }

        @Test("Lambert material supports ambient-occlusion, light, alpha, normal, and displacement maps")
        func lambertMaps() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshLambertMaterial(parameters: .init(color: 0xffffff))
            let mesh = Mesh(PlaneGeometry(4, 4), material)
            scene.add(mesh)
            let ambient = AmbientLight(0xffffff, .pi)
            scene.add(ambient)
            material.aoMap = LitMaterialFeatureTestsPrivateSupport.litSolid(0, 0, 0)
            renderer.render(scene, camera)
            let occluded = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(occluded[0] < 10)

            material.aoMap = nil
            scene.remove(ambient)
            material.lightMap = LitMaterialFeatureTestsPrivateSupport.litTexture(
                width: 1,
                height: 1,
                bytes: [0, 255, 0, 255],
                colorSpace: SRGBColorSpace,
            )
            material.lightMapIntensity = .pi
            renderer.render(scene, camera)
            let lightMapped = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(lightMapped == [0, 255, 0, 255])

            material.lightMap = nil
            material.alphaMap = LitMaterialFeatureTestsPrivateSupport.litSolid(0, 0, 0)
            material.alphaTest = 0.5
            renderer.render(scene, camera)
            let cutout = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(cutout == [0, 0, 255, 255])

            material.alphaMap = nil
            material.alphaTest = 0
            let flatLight = DirectionalLight(0xffffff, .pi)
            flatLight.position.set(0, 0, 5)
            scene.add(flatLight)
            renderer.render(scene, camera)
            let flat = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(flat[0] > 240)

            material.normalMap = LitMaterialFeatureTestsPrivateSupport.litTexture(
                width: 1,
                height: 1,
                bytes: [255, 128, 128, 255],
            )
            renderer.render(scene, camera)
            let perturbed = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(perturbed[0] < 100)

            material.normalMap = nil
            scene.remove(flatLight)
            let displacementScene = Scene()
            displacementScene.background = Color(0, 0, 1)
            let displacementMaterial = MeshLambertMaterial(parameters: .init(color: 0xffffff))
            displacementMaterial.displacementMap = LitMaterialFeatureTestsPrivateSupport.litSolid(255, 255, 255)
            displacementMaterial.displacementScale = 0.5
            displacementScene.add(Mesh(SphereGeometry(1, 24, 12), displacementMaterial))
            displacementScene.add(AmbientLight(0xffffff, .pi))
            let boundsCamera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera(
                left: -1.5,
                right: 1.5,
                top: 1.5,
                bottom: -1.5,
            )
            let sampleX = 64 + Int((1.2 / 1.5 * 64).rounded())
            renderer.render(displacementScene, boundsCamera)
            let expanded = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), sampleX, 64)
            #expect(expanded == [255, 255, 255, 255])
        }

        @Test("Phong material supports normal maps and alpha cutouts")
        func phongMaps() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshPhongMaterial(
                parameters: .init(color: 0xffffff, specular: 0x222222, shininess: 20)
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let light = DirectionalLight(0xffffff, 2)
            light.position.set(0, 0, 5)
            scene.add(light)
            material.normalMap = LitMaterialFeatureTestsPrivateSupport.litTexture(
                width: 1,
                height: 1,
                bytes: [255, 128, 128, 255],
            )
            material.normalScale = Vector2(0, 0)
            renderer.render(scene, camera)
            let flat = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            material.normalScale = Vector2(1, 1)
            renderer.render(scene, camera)
            let perturbed = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(flat[0] > 180)
            #expect(Int(flat[0]) > Int(perturbed[0]) + 60)

            material.normalMap = nil
            scene.remove(light)
            scene.add(AmbientLight(0xffffff, .pi))
            material.alphaMap = LitMaterialFeatureTestsPrivateSupport.litSolid(0, 0, 0)
            material.alphaTest = 0.5
            renderer.render(scene, camera)
            let cutout = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(cutout == [0, 0, 255, 255])
        }

        @Test("Specular maps scale Phong specular highlights")
        func specularMap() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshPhongMaterial(
                parameters: .init(color: 0x000000, specular: 0xffffff, shininess: 100)
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(0, 0, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let base = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(base[0] > 240)

            material.specularMap = LitMaterialFeatureTestsPrivateSupport.litSolid(0, 0, 0)
            renderer.render(scene, camera)
            let blocked = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(blocked[0] < 10)

            material.specularMap = LitMaterialFeatureTestsPrivateSupport.litSolid(255, 255, 255)
            renderer.render(scene, camera)
            let restored = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(restored[0] > 240)
        }

        @Test("Emissive maps multiply by emissiveIntensity")
        func emissiveMapIntensity() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshStandardMaterial(
                parameters: .init(color: 0x000000, roughness: 1, metalness: 0)
            )
            material.emissive = Color(1, 1, 1)
            material.emissiveIntensity = 0.5
            material.emissiveMap = LitMaterialFeatureTestsPrivateSupport.litTexture(
                width: 1,
                height: 1,
                bytes: [0, 255, 0, 255],
                colorSpace: SRGBColorSpace,
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, camera)
            let pixel = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            let expected = LitMaterialFeatureTestsPrivateSupport.litSRGB(0.5)
            #expect(pixel[0] == 0)
            #expect(abs(Int(pixel[1]) - expected) <= 3)
            #expect(pixel[2] == 0)
        }

        @Test("Displacement maps move vertices along normals")
        func displacementMap() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera(
                left: -1.5,
                right: 1.5,
                top: 1.5,
                bottom: -1.5,
            )
            let sampleX = 64 + Int((1.2 / 1.5 * 64).rounded())
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshStandardMaterial(
                parameters: .init(color: 0xffffff, roughness: 1, metalness: 0, displacementScale: 0.5)
            )
            scene.add(Mesh(SphereGeometry(1, 24, 12), material))
            scene.add(AmbientLight(0xffffff, .pi))
            renderer.render(scene, camera)
            #expect(
                LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), sampleX, 64) == [
                    0, 0, 255, 255,
                ]
            )

            material.displacementMap = LitMaterialFeatureTestsPrivateSupport.litSolid(255, 255, 255)
            renderer.render(scene, camera)
            #expect(
                LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), sampleX, 64) == [
                    255, 255, 255, 255,
                ]
            )
        }

        @Test("Flat shading ignores vertex normals and uses face derivatives")
        func flatShadingLit() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera(
                left: -1.2,
                right: 1.2,
                top: 1.2,
                bottom: -1.2,
            )
            let positions: [Float] = [
                -1, -1, 0,
                1, -1, 0.8,
                1, 1, 0.8,
                -1, 1, 0,
            ]
            let normals: [Float] = [
                0, 0, 1,
                0, 0, 1,
                0, 0, 1,
                0, 0, 1,
            ]
            let geometry = LitMaterialFeatureTestsPrivateSupport.litGeometryWithNormals(
                positions: positions,
                normals: normals,
                indices: [0, 1, 2, 0, 2, 3],
            )
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshLambertMaterial(parameters: .init(color: 0xffffff))
            scene.add(Mesh(geometry, material))
            let light = DirectionalLight(0xffffff, .pi)
            light.position.set(0, 0, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let smooth = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(smooth[0] > 240)

            material.flatShading = true
            renderer.render(scene, camera)
            let flat = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(flat[0] < 235)
        }

        @Test("Vertex color alpha participates in alpha testing")
        func vertexColorAlpha() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let geometry = PlaneGeometry(4, 4)
            let count = geometry.attributes[.position]?.count ?? 0
            var colors: [Float] = []
            for _ in 0..<count {
                colors.append(contentsOf: [1, 0, 0, 0.25])
            }
            geometry.setAttribute(.color, Float32BufferAttribute(colors, 4))
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshStandardMaterial(
                parameters: .init(vertexColors: true, alphaTest: 0.5, color: 0xffffff, roughness: 1, metalness: 0)
            )
            scene.add(Mesh(geometry, material))
            scene.add(AmbientLight(0xffffff, .pi))
            renderer.render(scene, camera)
            let alphaLow = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(alphaLow[2] == 255)
            #expect(alphaLow[0] == 0)

            var opaqueColors: [Float] = []
            for _ in 0..<count {
                opaqueColors.append(contentsOf: [1, 0, 0, 0.75])
            }
            geometry.setAttribute(.color, Float32BufferAttribute(opaqueColors, 4))
            renderer.render(scene, camera)
            let alphaHigh = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(alphaHigh[0] > 240)
            #expect(alphaHigh[2] == 0)
        }

        @Test("MeshPhysicalMaterial clearcoat adds a sharp specular layer and samples maps")
        func clearcoatFeatures() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshPhysicalMaterial(
                parameters: .init(color: 0x000000, roughness: 1, metalness: 0)
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(0, 0, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let bare = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(bare[0] < 80)

            material.clearcoat = 1
            material.clearcoatRoughness = 0.08
            renderer.render(scene, camera)
            let coated = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(Int(coated[0]) > Int(bare[0]) + 80)

            material.clearcoatMap = LitMaterialFeatureTestsPrivateSupport.litSolid(0, 0, 0)
            renderer.render(scene, camera)
            let masked = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(abs(Int(masked[0]) - Int(bare[0])) <= 4)

            material.clearcoatMap = LitMaterialFeatureTestsPrivateSupport.litSolid(255, 255, 255)
            material.clearcoatRoughnessMap = LitMaterialFeatureTestsPrivateSupport.litSolid(255, 0, 0)
            material.clearcoatNormalMap = LitMaterialFeatureTestsPrivateSupport.litTexture(
                width: 1,
                height: 1,
                bytes: [128, 128, 255, 255],
            )
            renderer.render(scene, camera)
            let restored = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(Int(restored[0]) > Int(bare[0]) + 80)

            material.clearcoatNormalMap = LitMaterialFeatureTestsPrivateSupport.litTexture(
                width: 1,
                height: 1,
                bytes: [255, 128, 128, 255],
            )
            renderer.render(scene, camera)
            let tilted = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(Int(tilted[0]) + 80 < Int(restored[0]))
        }

        @Test("MeshPhysicalMaterial transmission blends toward the background with attenuation")
        func transmissionFeatures() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshPhysicalMaterial(
                parameters: .init(color: 0xffffff, roughness: 1, metalness: 0)
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, camera)
            let opaque = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(opaque == [0, 0, 0, 255])

            material.transmission = 1
            material.thickness = 0
            renderer.render(scene, camera)
            let glass = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(glass == [0, 0, 255, 255])

            material.thickness = 1
            material.attenuationDistance = 1
            material.attenuationColor = Color(1, 0.5, 0.5)
            renderer.render(scene, camera)
            let attenuated = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(attenuated[0] > 40)
            #expect(attenuated != glass)
            #expect(attenuated[2] < 255)

            material.transmissionMap = LitMaterialFeatureTestsPrivateSupport.litSolid(0, 0, 0)
            renderer.render(scene, camera)
            let masked = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(masked == [0, 0, 0, 255])

            material.transmissionMap = LitMaterialFeatureTestsPrivateSupport.litSolid(255, 255, 255)
            material.thicknessMap = LitMaterialFeatureTestsPrivateSupport.litSolid(255, 0, 0)
            renderer.render(scene, camera)
            let mappedThickness = LitMaterialFeatureTestsPrivateSupport.litPixel(
                try await renderer.readPixels(),
                64,
                64,
            )
            #expect(mappedThickness == [0, 0, 255, 255])
        }

        @Test("MeshPhysicalMaterial IOR changes dielectric specular reflectance")
        func physicalIOR() async throws {
            let renderer = try LitMaterialFeatureTestsPrivateSupport.makeLitRenderer()
            let camera = LitMaterialFeatureTestsPrivateSupport.makeLitCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshPhysicalMaterial(
                parameters: .init(color: 0x000000, roughness: 0.4, metalness: 0)
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let light = DirectionalLight(0xffffff, 0.2)
            light.position.set(0, 0, 5)
            scene.add(light)

            material.ior = 1
            renderer.render(scene, camera)
            let noReflection = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            material.ior = 1.5
            renderer.render(scene, camera)
            let defaultIOR = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            material.ior = 2
            renderer.render(scene, camera)
            let highIOR = LitMaterialFeatureTestsPrivateSupport.litPixel(try await renderer.readPixels(), 64, 64)
            #expect(noReflection[0] < 10)
            #expect(defaultIOR[0] > noReflection[0] + 20)
            #expect(highIOR[0] > defaultIOR[0])
        }
    }
    private enum LitMaterialFeatureTestsPrivateSupport {
        @MainActor
        static func makeLitRenderer(
            width: Int = 128,
            height: Int = 128,
            pixelFormat: MTLPixelFormat = .bgra8Unorm_srgb,
        ) throws -> MetalRenderer {
            _ = try #require(MTLCreateSystemDefaultDevice())
            return try MetalRenderer(
                offscreenWidth: width,
                offscreenHeight: height,
                pixelFormat: pixelFormat,
            )
        }

        @MainActor
        static func makeLitCamera(
            left: Float = -1,
            right: Float = 1,
            top: Float = 1,
            bottom: Float = -1,
            near: Float = 0.1,
            far: Float = 100,
            position: Vector3 = Vector3(0, 0, 5),
        ) -> OrthographicCamera {
            let camera = OrthographicCamera(left, right, top, bottom, near, far)
            camera.position.copy(position)
            return camera
        }

        static func litPixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
            let offset = (y * readback.width + x) * 4
            return Array(readback.pixels[offset..<(offset + 4)])
        }

        static func litSRGB(_ linear: Float) -> Int {
            Int(((max(0, min(1, linear))).linearToSRGB() * 255).rounded())
        }

        @MainActor
        static func litTexture(
            width: Int,
            height: Int,
            bytes: [UInt8],
            colorSpace: ColorSpace = NoColorSpace,
        ) -> Texture {
            let texture = Texture(.data(Data(bytes), width: width, height: height))
            texture.colorSpace = colorSpace
            return texture
        }

        @MainActor
        static func litSolid(_ red: UInt8, _ green: UInt8, _ blue: UInt8, alpha: UInt8 = 255) -> Texture {
            LitMaterialFeatureTestsPrivateSupport.litTexture(width: 1, height: 1, bytes: [red, green, blue, alpha])
        }

        @MainActor
        static func litGeometryWithNormals(
            positions: [Float],
            normals: [Float],
            indices: [Int],
        ) -> BufferGeometry {
            let geometry = BufferGeometry()
            geometry.setAttribute(.position, Float32BufferAttribute(positions, 3))
            geometry.setAttribute(.normal, Float32BufferAttribute(normals, 3))
            geometry.setIndex(indices)
            return geometry
        }
    }

#endif
