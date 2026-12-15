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
    import ThreeTextures
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("Material rendering")
    struct MaterialRenderTests {
        @Test("MeshNormalMaterial encodes view-space normals as RGB")
        func normalMaterialEncoding() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer(pixelFormat: .rgba8Unorm)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(Mesh(PlaneGeometry(4, 4), MeshNormalMaterial()))
            renderer.render(
                scene,
                MaterialRenderTestsPrivateSupport.makeMaterialCamera(left: -1, right: 1, top: 1, bottom: -1),
            )
            let front = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(abs(Int(front[0]) - 128) <= 2)
            #expect(abs(Int(front[1]) - 128) <= 2)
            #expect(abs(Int(front[2]) - 255) <= 2)

            let rotatedScene = Scene()
            rotatedScene.background = Color(0, 0, 1)
            let rotated = Mesh(PlaneGeometry(4, 4), MeshNormalMaterial())
            let angle: Float = 0.6
            rotated.rotation.y = angle
            rotatedScene.add(rotated)
            renderer.render(
                rotatedScene,
                MaterialRenderTestsPrivateSupport.makeMaterialCamera(left: -1, right: 1, top: 1, bottom: -1),
            )
            let side = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            let expectedRed = UInt8(((sin(angle) * 0.5 + 0.5) * 255).rounded())
            let expectedBlue = UInt8(((cos(angle) * 0.5 + 0.5) * 255).rounded())
            #expect(abs(Int(side[0]) - Int(expectedRed)) <= 3)
            #expect(abs(Int(side[1]) - 128) <= 3)
            #expect(abs(Int(side[2]) - Int(expectedBlue)) <= 3)
        }

        @Test("MeshNormalMaterial samples tangent-space normal maps")
        func normalMaterialNormalMap() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer(pixelFormat: .rgba8Unorm)
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera(left: -1, right: 1, top: 1, bottom: -1)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshNormalMaterial()
            let mesh = Mesh(PlaneGeometry(4, 4), material)
            scene.add(mesh)
            renderer.render(scene, camera)
            let baseline = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(abs(Int(baseline[0]) - 128) <= 2)
            #expect(abs(Int(baseline[1]) - 128) <= 2)
            #expect(baseline[2] >= 253)

            material.normalMap = MaterialRenderTestsPrivateSupport.materialDataTexture(
                width: 1,
                height: 1,
                bytes: [255, 128, 128, 255],
            )
            renderer.render(scene, camera)
            let perturbed = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(abs(Int(perturbed[0]) - 128) > 100)
            #expect(perturbed[2] < 180)
            #expect(perturbed != baseline)
        }

        @Test("MeshNormalMaterial flat shading derives the face normal from view position")
        func normalMaterialFlatShading() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer(pixelFormat: .rgba8Unorm)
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
            let indices = [0, 1, 2, 0, 2, 3]
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera(
                left: -1.2,
                right: 1.2,
                top: 1.2,
                bottom: -1.2,
            )

            let smoothScene = Scene()
            smoothScene.background = Color(0, 0, 1)
            smoothScene.add(
                Mesh(
                    MaterialRenderTestsPrivateSupport.materialGeometryWithNormals(
                        positions: positions,
                        normals: normals,
                        indices: indices,
                    ),
                    MeshNormalMaterial(),
                )
            )
            renderer.render(smoothScene, camera)
            let smooth = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(smooth[0] != 255 || smooth[2] != 128)

            let flatMaterial = MeshNormalMaterial(parameters: .init(flatShading: true))
            let flatScene = Scene()
            flatScene.background = Color(0, 0, 1)
            flatScene.add(
                Mesh(
                    MaterialRenderTestsPrivateSupport.materialGeometryWithNormals(
                        positions: positions,
                        normals: normals,
                        indices: indices,
                    ),
                    flatMaterial,
                )
            )
            renderer.render(flatScene, camera)
            let flat = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(abs(Int(flat[0]) - 128) > 20)
            #expect(abs(Int(flat[1]) - 128) <= 4)
            #expect(flat != smooth)
        }

        @Test("MeshDepthMaterial Basic packing writes inverse depth and opacity")
        func depthBasicPacking() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer(pixelFormat: .rgba8Unorm)
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshDepthMaterial(parameters: .init(opacity: 0.75))
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, camera)
            let depth = MaterialRenderTestsPrivateSupport.projectedDepth(camera: camera, worldPoint: Vector3(0, 0, 0))
            let expected = UInt8((max(0, min(1, 1 - depth)) * 255).rounded())
            let pixel = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(abs(Int(pixel[0]) - Int(expected)) <= 2)
            #expect(pixel[0] == pixel[1])
            #expect(pixel[1] == pixel[2])
            #expect(abs(Int(pixel[3]) - Int((0.75 * 255).rounded())) <= 2)
        }

        @Test("MeshDepthMaterial RGBA packing stores the packed depth channels")
        func depthRGBAPacking() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer(pixelFormat: .rgba8Unorm)
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshDepthMaterial(parameters: .init(depthPacking: RGBADepthPacking))
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, camera)
            let depth = MaterialRenderTestsPrivateSupport.projectedDepth(camera: camera, worldPoint: Vector3(0, 0, 0))
            let expected = MaterialRenderTestsPrivateSupport.packedDepthBytes(depth)
            let pixel = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            for channel in 0..<4 {
                #expect(abs(Int(pixel[channel]) - Int(expected[channel])) <= 4)
            }
        }

        @Test("MeshDepthMaterial map, alphaMap, and alphaTest cut out fragments")
        func depthAlphaCutout() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer(pixelFormat: .rgba8Unorm)
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshDepthMaterial(parameters: .init(alphaTest: 0.5))
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            material.alphaMap = MaterialRenderTestsPrivateSupport.materialSolidTexture(red: 0, green: 0, blue: 0)
            renderer.render(scene, camera)
            let cut = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(cut == [0, 0, 255, 255])

            material.alphaMap = MaterialRenderTestsPrivateSupport.materialSolidTexture(red: 0, green: 255, blue: 0)
            renderer.render(scene, camera)
            let opaque = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(opaque[2] < 255)
            #expect(opaque[0] > 100)

            material.alphaMap = nil
            material.map = MaterialRenderTestsPrivateSupport.materialDataTexture(
                width: 1,
                height: 1,
                bytes: [255, 255, 255, 0],
            )
            renderer.render(scene, camera)
            let mapped = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(mapped == [0, 0, 255, 255])
        }

        @Test("MeshDepthMaterial and MeshNormalMaterial apply displacement maps")
        func surfaceDisplacement() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer(pixelFormat: .rgba8Unorm)
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera(
                left: -1.5,
                right: 1.5,
                top: 1.5,
                bottom: -1.5,
            )
            let whiteDisplacement = MaterialRenderTestsPrivateSupport.materialSolidTexture(
                red: 255,
                green: 255,
                blue: 255,
            )
            let sampleX = 64 + Int((1.2 / 1.5 * 64).rounded())

            for useDepth in [false, true] {
                let scene = Scene()
                scene.background = Color(0, 0, 1)
                let material: Material =
                    useDepth
                    ? MeshDepthMaterial(parameters: .init(displacementScale: 0.5))
                    : MeshNormalMaterial(parameters: .init(displacementScale: 0.5))
                let mesh = Mesh(SphereGeometry(1, 24, 12), material)
                scene.add(mesh)
                if let depth = material as? MeshDepthMaterial {
                    depth.displacementMap = whiteDisplacement
                } else if let normal = material as? MeshNormalMaterial {
                    normal.displacementMap = whiteDisplacement
                }
                renderer.render(scene, camera)
                let expanded = MaterialRenderTestsPrivateSupport.materialPixel(
                    try await renderer.readPixels(),
                    sampleX,
                    64,
                )
                #expect(expanded != [0, 0, 255, 255])

                let baselineScene = Scene()
                baselineScene.background = Color(0, 0, 1)
                let baselineMaterial: Material = useDepth ? MeshDepthMaterial() : MeshNormalMaterial()
                baselineScene.add(Mesh(SphereGeometry(1, 24, 12), baselineMaterial))
                renderer.render(baselineScene, camera)
                let baseline = MaterialRenderTestsPrivateSupport.materialPixel(
                    try await renderer.readPixels(),
                    sampleX,
                    64,
                )
                #expect(baseline == [0, 0, 255, 255])
            }
        }

        @Test("MeshDistanceMaterial writes camera-normalized distance in the red channel")
        func distanceMaterial() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer(pixelFormat: .rgba8Unorm)
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(Mesh(PlaneGeometry(4, 4), MeshDistanceMaterial()))
            renderer.render(scene, camera)
            let nearDistance = (5 - camera.near) / (camera.far - camera.near)
            let nearPixel = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(abs(Int(nearPixel[0]) - Int((nearDistance * 255).rounded())) <= 2)
            #expect(nearPixel[1] == 0)
            #expect(nearPixel[2] == 0)
            #expect(nearPixel[3] == 255)

            camera.position.set(0, 0, 10)
            renderer.render(scene, camera)
            let farDistance = (10 - camera.near) / (camera.far - camera.near)
            let farPixel = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(abs(Int(farPixel[0]) - Int((farDistance * 255).rounded())) <= 2)
            #expect(farPixel[0] > nearPixel[0])
        }

        @Test("MeshToonMaterial samples nearest gradient LUT bands for direct light")
        func toonGradientMap() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer()
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshToonMaterial(parameters: .init(color: 0xffffff))
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let light = DirectionalLight(0xffffff, Float.pi)
            light.position.set(0, 0, 5)
            scene.add(light)
            let gradient = MaterialRenderTestsPrivateSupport.materialDataTexture(
                width: 2,
                height: 1,
                bytes: [0, 0, 0, 255, 255, 255, 255, 255],
            )
            gradient.minFilter = .nearest
            gradient.magFilter = .nearest
            material.gradientMap = gradient

            renderer.render(scene, camera)
            let lit = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(lit == [255, 255, 255, 255])

            light.position.set(0, 0, -5)
            renderer.render(scene, camera)
            let unlit = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(unlit == [0, 0, 0, 255])

            material.gradientMap = nil
            renderer.render(scene, camera)
            let fallback = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            let expected = MaterialRenderTestsPrivateSupport.materialSRGB(0.7)
            #expect(abs(Int(fallback[0]) - expected) <= 3)
        }

        @Test("MeshToonMaterial supports light maps and alpha cutouts")
        func toonMaterialMaps() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer()
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera(left: -1, right: 1, top: 1, bottom: -1)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshToonMaterial(parameters: .init(color: 0xffffff))
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let lightMap = MaterialRenderTestsPrivateSupport.materialDataTexture(
                width: 1,
                height: 1,
                bytes: [0, 255, 0, 255],
                colorSpace: SRGBColorSpace,
            )
            material.lightMap = lightMap
            material.lightMapIntensity = .pi
            renderer.render(scene, camera)
            let lit = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(lit == [0, 255, 0, 255])

            material.lightMap = nil
            material.alphaMap = MaterialRenderTestsPrivateSupport.materialSolidTexture(red: 0, green: 0, blue: 0)
            material.alphaTest = 0.5
            renderer.render(scene, camera)
            let cut = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(cut == [0, 0, 255, 255])
        }

        @Test("MeshMatcapMaterial samples view-space normal matcap coordinates")
        func matcapMaterial() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer()
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera(left: -1, right: 1, top: 1, bottom: -1)
            let matcap = MaterialRenderTestsPrivateSupport.materialDataTexture(
                width: 2,
                height: 1,
                bytes: [0, 0, 255, 255, 255, 0, 0, 255],
            )
            matcap.minFilter = .nearest
            matcap.magFilter = .nearest
            matcap.wrapS = .clampToEdge

            let rightScene = Scene()
            rightScene.background = Color(0, 1, 0)
            let rightMaterial = MeshMatcapMaterial(parameters: .init(color: 0xffffff, matcap: matcap))
            let rightPlane = Mesh(PlaneGeometry(4, 4), rightMaterial)
            rightPlane.rotation.y = 1.2
            rightScene.add(rightPlane)
            renderer.render(rightScene, camera)
            let rightPixel = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(rightPixel == [255, 0, 0, 255])

            let leftScene = Scene()
            leftScene.background = Color(0, 1, 0)
            let leftMaterial = MeshMatcapMaterial(parameters: .init(color: 0xffffff, matcap: matcap))
            let leftPlane = Mesh(PlaneGeometry(4, 4), leftMaterial)
            leftPlane.rotation.y = -1.2
            leftScene.add(leftPlane)
            renderer.render(leftScene, camera)
            let leftPixel = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(leftPixel == [0, 0, 255, 255])

            let plainScene = Scene()
            plainScene.background = Color(0, 1, 0)
            let plainMaterial = MeshMatcapMaterial(parameters: .init(color: 0xffffff))
            let plain = Mesh(PlaneGeometry(4, 4), plainMaterial)
            let whiteMatcap = MaterialRenderTestsPrivateSupport.materialSolidTexture(red: 255, green: 255, blue: 255)
            plainMaterial.matcap = whiteMatcap
            plainMaterial.alphaMap = MaterialRenderTestsPrivateSupport.materialSolidTexture(red: 0, green: 0, blue: 0)
            plainMaterial.alphaTest = 0.5
            plainScene.add(plain)
            renderer.render(plainScene, camera)
            let cutout = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(cutout == [0, 255, 0, 255])

            plainMaterial.alphaMap = nil
            plainMaterial.alphaTest = 0
            plainMaterial.map = MaterialRenderTestsPrivateSupport.materialSolidTexture(red: 255, green: 0, blue: 0)
            renderer.render(plainScene, camera)
            let mapped = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            #expect(mapped == [255, 0, 0, 255])
        }

        @Test("MeshMatcapMaterial falls back to the default matcap gradient")
        func matcapFallback() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer()
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera(left: -1, right: 1, top: 1, bottom: -1)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(Mesh(PlaneGeometry(4, 4), MeshMatcapMaterial(parameters: .init(color: 0xffffff))))
            renderer.render(scene, camera)
            let pixel = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 64, 64)
            let expected = MaterialRenderTestsPrivateSupport.materialSRGB(0.5)
            #expect(abs(Int(pixel[0]) - expected) <= 3)
            #expect(pixel[0] == pixel[1])
            #expect(pixel[1] == pixel[2])
        }

        @Test("ShadowMaterial overlays shadowed regions using shadow factor alpha")
        func shadowMaterial() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer()
            renderer.shadowMap.enabled = true
            renderer.shadowMap.type = .pcf
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let shadowMaterial = ShadowMaterial()
            shadowMaterial.color = Color(0, 0, 0)
            shadowMaterial.opacity = 0.5
            let ground = Mesh(PlaneGeometry(4, 4), shadowMaterial)
            ground.receiveShadow = true
            scene.add(ground)
            let caster = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
            caster.position.set(0.8, 0.8, 1.5)
            caster.castShadow = true
            scene.add(caster)
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(2, 3, 4)
            light.castShadow = true
            scene.add(light)
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            let shadowed = MaterialRenderTestsPrivateSupport.materialPixel(readback, 56, 56)
            let expectedBlue = UInt8((Float(0.5).linearToSRGB() * 255).rounded())
            #expect(shadowed[0] == 0)
            #expect(shadowed[1] == 0)
            #expect(abs(Int(shadowed[2]) - Int(expectedBlue)) <= 3)
            let lit = MaterialRenderTestsPrivateSupport.materialPixel(readback, 24, 96)
            #expect(lit == [0, 0, 255, 255])

            ground.receiveShadow = false
            renderer.render(scene, camera)
            let noReceive = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 56, 56)
            #expect(noReceive == [0, 0, 255, 255])

            ground.receiveShadow = true
            renderer.shadowMap.enabled = false
            renderer.render(scene, camera)
            let noShadows = MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 56, 56)
            #expect(noShadows == [0, 0, 255, 255])
        }

        @Test("LineDashedMaterial discards gap fragments using computed line distances")
        func dashedLine() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer()
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera()
            let geometry = BufferGeometry()
            geometry.setAttribute(
                .position,
                Float32BufferAttribute([-2, 0, 0, 2, 0, 0], 3),
            )
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let material = LineDashedMaterial()
            material.color = Color(1, 0, 0)
            material.dashSize = 1
            material.gapSize = 1
            material.scale = 1
            scene.add(Line(geometry, material))
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            func hasRed(xRange: ClosedRange<Int>) -> Bool {
                for x in xRange {
                    for y in 60...68
                    where MaterialRenderTestsPrivateSupport.materialPixel(readback, x, y) == [255, 0, 0, 255] {
                        return true
                    }
                }
                return false
            }
            #expect(hasRed(xRange: 8...24))
            #expect(!hasRed(xRange: 40...56))
            #expect(hasRed(xRange: 72...88))
            #expect(!hasRed(xRange: 104...120))

            material.gapSize = 0
            renderer.render(scene, camera)
            let solid = try await renderer.readPixels()
            #expect(MaterialRenderTestsPrivateSupport.materialPixel(solid, 48, 63) == [255, 0, 0, 255])
        }

        @Test("Wireframe materials draw triangle edges with one-pixel lines")
        func wireframeRendering() async throws {
            let renderer = try MaterialRenderTestsPrivateSupport.makeMaterialRenderer()
            let camera = MaterialRenderTestsPrivateSupport.makeMaterialCamera()
            let solidScene = Scene()
            solidScene.background = Color(0, 1, 0)
            solidScene.add(Mesh(PlaneGeometry(4, 4), MeshBasicMaterial(parameters: .init(color: 0xff0000))))
            renderer.render(solidScene, camera)
            #expect(
                MaterialRenderTestsPrivateSupport.materialPixel(try await renderer.readPixels(), 32, 48) == [
                    255, 0, 0, 255,
                ]
            )

            let wireMaterial = MeshBasicMaterial(parameters: .init(color: 0xff0000, wireframe: true))
            let wireScene = Scene()
            wireScene.background = Color(0, 1, 0)
            wireScene.add(Mesh(PlaneGeometry(4, 4), wireMaterial))
            renderer.render(wireScene, camera)
            let readback = try await renderer.readPixels()
            #expect(MaterialRenderTestsPrivateSupport.materialPixel(readback, 32, 48) == [0, 255, 0, 255])
            var redCount = 0
            for y in 0..<readback.height {
                for x in 0..<readback.width
                where MaterialRenderTestsPrivateSupport.materialPixel(readback, x, y) == [255, 0, 0, 255] {
                    redCount += 1
                }
            }
            #expect(redCount > 100)
            #expect(redCount < readback.width * readback.height / 2)
        }
    }
    private enum MaterialRenderTestsPrivateSupport {
        @MainActor
        static func makeMaterialRenderer(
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
        static func makeMaterialCamera(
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

        static func materialPixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
            let offset = (y * readback.width + x) * 4
            return Array(readback.pixels[offset..<(offset + 4)])
        }

        static func materialSRGB(_ linear: Float) -> Int {
            Int(((max(0, min(1, linear))).linearToSRGB() * 255).rounded())
        }

        @MainActor
        static func materialDataTexture(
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
        static func materialSolidTexture(
            red: UInt8,
            green: UInt8,
            blue: UInt8,
            alpha: UInt8 = 255,
            colorSpace: ColorSpace = NoColorSpace,
        ) -> Texture {
            MaterialRenderTestsPrivateSupport.materialDataTexture(
                width: 1,
                height: 1,
                bytes: [red, green, blue, alpha],
                colorSpace: colorSpace,
            )
        }

        @MainActor
        static func materialGeometryWithNormals(
            positions: [Float],
            normals: [Float],
            indices: [Int]? = nil,
        ) -> BufferGeometry {
            let geometry = BufferGeometry()
            geometry.setAttribute(.position, Float32BufferAttribute(positions, 3))
            geometry.setAttribute(.normal, Float32BufferAttribute(normals, 3))
            if let indices {
                geometry.setIndex(indices)
            }
            return geometry
        }

        @MainActor
        static func projectedDepth(
            camera: OrthographicCamera,
            worldPoint: Vector3,
        ) -> Float {
            camera.updateMatrixWorld()
            camera.updateProjectionMatrix()
            let projection = (camera.projectionMatrix).metalClipProjection(coordinateSystem: camera.coordinateSystem)
            var viewProjection = Matrix4()
            viewProjection.multiplyMatrices(projection, camera.matrixWorldInverse)
            var point = Vector4(worldPoint.x, worldPoint.y, worldPoint.z, 1)
            point.applyMatrix4(viewProjection)
            return point.z / point.w
        }

        static func packedDepthBytes(_ value: Float) -> [UInt8] {
            let packFactors = (Float(1), Float(256), Float(256 * 256), Float(256 * 256 * 256))
            let upscale = Float(256) / 255
            let shift = Float(1) / 256
            let inv255 = Float(1) / 255
            if value <= 0 { return [0, 0, 0, 0] }
            if value >= 1 { return [255, 255, 255, 255] }
            let scaled = value * packFactors.3
            let af = scaled - floor(scaled)
            var vuf = floor(scaled)
            var shifted = vuf * shift
            let bf = shifted - floor(shifted)
            vuf = floor(shifted)
            shifted = vuf * shift
            let gf = shifted - floor(shifted)
            vuf = floor(shifted)
            let channels: [Float] = [
                vuf * inv255,
                gf * upscale,
                bf * upscale,
                af,
            ]
            return channels.map { UInt8((max(0, min(1, $0)) * 255).rounded()) }
        }
    }

#endif
