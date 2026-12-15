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

    @MainActor
    @Suite("InstancedMesh rendering")
    struct InstancedMeshRenderTests {
        @Test("Three instances render at their transforms with their colors")
        func threeInstances() async throws {
            let renderer = try InstancedMeshRenderTestsPrivateSupport.instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let mesh = InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                geometry: PlaneGeometry(1, 1),
                material: material,
                transforms: [
                    InstancedMeshRenderTestsPrivateSupport.instancedTransform(Vector3(-1, 0, 0)),
                    InstancedMeshRenderTestsPrivateSupport.instancedTransform(Vector3(0, 0, 0)),
                    InstancedMeshRenderTestsPrivateSupport.instancedTransform(Vector3(1, 0, 0)),
                ],
                colors: [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)],
            )
            scene.add(mesh)
            renderer.render(scene, InstancedMeshRenderTestsPrivateSupport.instancedOrthoCamera())
            let readback = try await renderer.readPixels()

            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    readback,
                    worldX: -1,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    readback,
                    worldX: 0,
                    worldY: 0,
                    color: [0, 255, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    readback,
                    worldX: 1,
                    worldY: 0,
                    color: [0, 0, 255, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    readback,
                    worldX: -1,
                    worldY: 0.8,
                    color: [0, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    readback,
                    worldX: 0,
                    worldY: -0.8,
                    color: [0, 0, 0, 255],
                )
            )
        }

        @Test("Matrix and color updates reupload and re-render")
        func updates() async throws {
            let renderer = try InstancedMeshRenderTestsPrivateSupport.instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let mesh = InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                geometry: PlaneGeometry(0.5, 0.5),
                material: material,
                transforms: [
                    InstancedMeshRenderTestsPrivateSupport.instancedTransform(Vector3(-1, 0, 0)),
                    InstancedMeshRenderTestsPrivateSupport.instancedTransform(Vector3(1, 0, 0)),
                ],
                colors: [Color(1, 0, 0), Color(0, 0, 1)],
            )
            scene.add(mesh)
            let camera = InstancedMeshRenderTestsPrivateSupport.instancedOrthoCamera()
            renderer.render(scene, camera)
            let initial = try await renderer.readPixels()
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    initial,
                    worldX: -1,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    initial,
                    worldX: -0.5,
                    worldY: 0,
                    color: [0, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    initial,
                    worldX: 1,
                    worldY: 0,
                    color: [0, 0, 255, 255],
                )
            )

            mesh.setMatrixAt(0, InstancedMeshRenderTestsPrivateSupport.instancedTransform(Vector3(-0.5, 0, 0)))
            mesh.setColorAt(0, Color(1, 1, 0))
            mesh.instanceMatrix.needsUpdate = true
            mesh.instanceColor?.needsUpdate = true
            mesh.computeBoundingSphere()
            renderer.render(scene, camera)
            let updated = try await renderer.readPixels()
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    updated,
                    worldX: -1,
                    worldY: 0,
                    color: [0, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    updated,
                    worldX: -0.5,
                    worldY: 0,
                    color: [255, 255, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    updated,
                    worldX: 1,
                    worldY: 0,
                    color: [0, 0, 255, 255],
                )
            )
        }

        @Test("Instance count limits the draw and can grow back")
        func countChange() async throws {
            let renderer = try InstancedMeshRenderTestsPrivateSupport.instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let mesh = InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                geometry: PlaneGeometry(0.5, 0.5),
                material: material,
                transforms: [
                    InstancedMeshRenderTestsPrivateSupport.instancedTransform(Vector3(-1, 0, 0)),
                    InstancedMeshRenderTestsPrivateSupport.instancedTransform(Vector3(0, 0, 0)),
                    InstancedMeshRenderTestsPrivateSupport.instancedTransform(Vector3(1, 0, 0)),
                ],
                colors: [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1)],
            )
            scene.add(mesh)
            let camera = InstancedMeshRenderTestsPrivateSupport.instancedOrthoCamera()
            renderer.render(scene, camera)
            let all = try await renderer.readPixels()
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    all,
                    worldX: -1,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    all,
                    worldX: 0,
                    worldY: 0,
                    color: [0, 255, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    all,
                    worldX: 1,
                    worldY: 0,
                    color: [0, 0, 255, 255],
                )
            )

            mesh.count = 1
            renderer.render(scene, camera)
            let reduced = try await renderer.readPixels()
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    reduced,
                    worldX: -1,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    reduced,
                    worldX: 0,
                    worldY: 0,
                    color: [0, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    reduced,
                    worldX: 1,
                    worldY: 0,
                    color: [0, 0, 0, 255],
                )
            )

            mesh.count = 3
            renderer.render(scene, camera)
            let restored = try await renderer.readPixels()
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    restored,
                    worldX: -1,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    restored,
                    worldX: 0,
                    worldY: 0,
                    color: [0, 255, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    restored,
                    worldX: 1,
                    worldY: 0,
                    color: [0, 0, 255, 255],
                )
            )
        }

        @Test("Instance scale and rotation transform the geometry")
        func scaleAndRotation() async throws {
            let renderer = try InstancedMeshRenderTestsPrivateSupport.instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let mesh = InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                geometry: PlaneGeometry(1, 1),
                material: material,
                transforms: [
                    InstancedMeshRenderTestsPrivateSupport.instancedTransform(
                        Vector3(0, 0, 0),
                        Vector3(0, 0, 0),
                        Vector3(2, 1, 1),
                    )
                ],
                colors: [Color(1, 0, 0)],
            )
            scene.add(mesh)
            let camera = InstancedMeshRenderTestsPrivateSupport.instancedOrthoCamera()
            renderer.render(scene, camera)
            let scaled = try await renderer.readPixels()
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    scaled,
                    worldX: 0.9,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    scaled,
                    worldX: -0.9,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    scaled,
                    worldX: 0.9,
                    worldY: 0.6,
                    color: [0, 0, 0, 255],
                )
            )

            mesh.setMatrixAt(
                0,
                InstancedMeshRenderTestsPrivateSupport.instancedTransform(
                    Vector3(0, 0, 0),
                    Vector3(0, 0, Float.pi / 4),
                ),
            )
            mesh.instanceMatrix.needsUpdate = true
            mesh.computeBoundingSphere()
            renderer.render(scene, camera)
            let rotated = try await renderer.readPixels()
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    rotated,
                    worldX: 0,
                    worldY: 0.6,
                    color: [255, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    rotated,
                    worldX: 0.5,
                    worldY: 0.5,
                    color: [0, 0, 0, 255],
                )
            )
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    rotated,
                    worldX: 0.45,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                )
            )
        }

        @Test("Frustum culling uses the instance bounds")
        func frustumCulling() async throws {
            let renderer = try InstancedMeshRenderTestsPrivateSupport.instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let mesh = InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                geometry: PlaneGeometry(0.5, 0.5),
                material: material,
                transforms: [InstancedMeshRenderTestsPrivateSupport.instancedTransform(Vector3(1.5, 0, 0))],
                colors: [Color(1, 0, 0)],
            )
            #expect(mesh.frustumCulled)
            scene.add(mesh)
            let camera = InstancedMeshRenderTestsPrivateSupport.instancedOrthoCamera(
                left: 0.75,
                right: 2.25,
                top: 1,
                bottom: -1,
            )
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    readback,
                    worldX: 1.5,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                    left: 0.75,
                    right: 2.25,
                    top: 1,
                    bottom: -1,
                )
            )
        }

        @Test("Standard lit instances match equivalent meshes")
        func standardLitInstances() async throws {
            let renderer = try InstancedMeshRenderTestsPrivateSupport.instancedRenderer()
            let geometry = BoxGeometry(1, 0.8, 0.9)
            let material = MeshStandardMaterial(parameters: .init(color: 0xffffff, roughness: 0.6, metalness: 0))
            let positions = [Vector3(-0.95, 0.1, 0.2), Vector3(0.9, -0.15, -0.2)]
            let rotations = [Vector3(0.3, 0.6, 0), Vector3(-0.2, 0.4, 0.25)]

            func buildScene(instanced: Bool) -> Scene {
                let scene = Scene()
                scene.background = Color(0, 0, 0)
                scene.add(AmbientLight(0xffffff, 0.25))
                let light = DirectionalLight(0xffffff, 2)
                light.position.set(2, 3, 4)
                scene.add(light)
                if instanced {
                    let mesh = InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                        geometry: geometry,
                        material: material,
                        transforms: [
                            InstancedMeshRenderTestsPrivateSupport.instancedTransform(positions[0], rotations[0]),
                            InstancedMeshRenderTestsPrivateSupport.instancedTransform(positions[1], rotations[1]),
                        ],
                    )
                    scene.add(mesh)
                } else {
                    for index in 0..<2 {
                        let mesh = Mesh(geometry, material)
                        mesh.position.copy(positions[index])
                        mesh.rotation.set(rotations[index].x, rotations[index].y, rotations[index].z)
                        scene.add(mesh)
                    }
                }
                return scene
            }

            let camera = InstancedMeshRenderTestsPrivateSupport.instancedOrthoCamera()
            renderer.render(buildScene(instanced: true), camera)
            let instanced = try await renderer.readPixels()
            renderer.render(buildScene(instanced: false), camera)
            let ordinary = try await renderer.readPixels()

            #expect(InstancedMeshRenderTestsPrivateSupport.instancedMismatches(instanced, ordinary, tolerance: 1) == 0)
            #expect(
                !InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    instanced,
                    worldX: positions[0].x,
                    worldY: positions[0].y,
                    color: [0, 0, 0, 255],
                )
            )
        }

        @Test("Basic, Lambert, Phong, Standard, and Physical instances match meshes")
        func materialSupport() async throws {
            let renderer = try InstancedMeshRenderTestsPrivateSupport.instancedRenderer()
            let geometry = BoxGeometry(1, 1, 1)
            let factories: [(String, () -> Material)] = [
                ("basic", { MeshBasicMaterial(parameters: .init(color: 0xffffff)) }),
                ("lambert", { MeshLambertMaterial(parameters: .init(color: 0xffffff)) }),
                ("phong", { MeshPhongMaterial(parameters: .init(color: 0xffffff)) }),
                (
                    "standard",
                    { MeshStandardMaterial(parameters: .init(color: 0xffffff, roughness: 0.5, metalness: 0.1)) },
                ),
                (
                    "physical",
                    { MeshPhysicalMaterial(parameters: .init(color: 0xffffff, roughness: 0.5, metalness: 0.1)) },
                ),
            ]
            let camera = InstancedMeshRenderTestsPrivateSupport.instancedOrthoCamera()
            let positions = [Vector3(-0.95, 0, 0), Vector3(0.95, 0, 0)]
            let rotations = [Vector3(0.2, 0.5, 0), Vector3(-0.2, 0.4, 0.1)]
            for (name, factory) in factories {
                let material = factory()
                func buildScene(instanced: Bool) -> Scene {
                    let scene = Scene()
                    scene.background = Color(0, 0, 0)
                    scene.add(AmbientLight(0xffffff, 0.3))
                    let light = DirectionalLight(0xffffff, 2)
                    light.position.set(2, 3, 4)
                    scene.add(light)
                    if instanced {
                        let transforms = [
                            InstancedMeshRenderTestsPrivateSupport.instancedTransform(positions[0], rotations[0]),
                            InstancedMeshRenderTestsPrivateSupport.instancedTransform(positions[1], rotations[1]),
                        ]
                        scene.add(
                            InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                                geometry: geometry,
                                material: material,
                                transforms: transforms,
                            )
                        )
                    } else {
                        for index in 0..<2 {
                            let mesh = Mesh(geometry, material)
                            mesh.position.copy(positions[index])
                            mesh.rotation.set(rotations[index].x, rotations[index].y, rotations[index].z)
                            scene.add(mesh)
                        }
                    }
                    return scene
                }
                renderer.render(buildScene(instanced: true), camera)
                let instanced = try await renderer.readPixels()
                renderer.render(buildScene(instanced: false), camera)
                let ordinary = try await renderer.readPixels()
                #expect(
                    InstancedMeshRenderTestsPrivateSupport.instancedMismatches(instanced, ordinary, tolerance: 1) == 0,
                    "\(name) instanced render differs from the equivalent mesh render",
                )
            }
        }

        @Test("Instance colors modulate vertex colors and map textures")
        func colorsWithVertexColorsAndMap() async throws {
            let renderer = try InstancedMeshRenderTestsPrivateSupport.instancedRenderer()
            let camera = InstancedMeshRenderTestsPrivateSupport.instancedOrthoCamera()

            let vertexScene = Scene()
            vertexScene.background = Color(0, 0, 0)
            let vertexGeometry = PlaneGeometry(1, 1)
            InstancedMeshRenderTestsPrivateSupport.makeColoredVertexGeometry(vertexGeometry, color: Color(1, 1, 0))
            let vertexMaterial = MeshBasicMaterial(parameters: .init(vertexColors: true, color: 0xffffff))
            vertexScene.add(
                InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                    geometry: vertexGeometry,
                    material: vertexMaterial,
                    transforms: [InstancedMeshRenderTestsPrivateSupport.instancedTransform()],
                    colors: [Color(1, 0, 0)],
                )
            )
            renderer.render(vertexScene, camera)
            let vertexReadback = try await renderer.readPixels()
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    vertexReadback,
                    worldX: 0,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                )
            )

            let mapScene = Scene()
            mapScene.background = Color(0, 0, 0)
            let texture = InstancedMeshRenderTestsPrivateSupport.instancedSolidTexture(red: 1, green: 1, blue: 0)
            let mapMaterial = MeshBasicMaterial(parameters: .init(color: 0xffffff, map: texture))
            mapScene.add(
                InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                    geometry: PlaneGeometry(1, 1),
                    material: mapMaterial,
                    transforms: [InstancedMeshRenderTestsPrivateSupport.instancedTransform()],
                    colors: [Color(1, 0, 0)],
                )
            )
            renderer.render(mapScene, camera)
            let mapReadback = try await renderer.readPixels()
            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    mapReadback,
                    worldX: 0,
                    worldY: 0,
                    color: [255, 0, 0, 255],
                )
            )
        }

        @Test("InstancedMesh respects fog using instance-transformed depth")
        func instancedFog() async throws {
            let renderer = try InstancedMeshRenderTestsPrivateSupport.instancedRenderer()
            let geometry = PlaneGeometry(1, 1)
            let material = MeshBasicMaterial(parameters: .init(color: 0x00ff00))
            func buildScene(instanced: Bool) -> Scene {
                let scene = Scene()
                scene.background = Color(0, 0, 0)
                scene.fog = Fog(0xff0000, 4, 8)
                if instanced {
                    scene.add(
                        InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                            geometry: geometry,
                            material: material,
                            transforms: [InstancedMeshRenderTestsPrivateSupport.instancedTransform(Vector3(0, 0, -1))],
                        )
                    )
                } else {
                    let mesh = Mesh(geometry, material)
                    mesh.position.set(0, 0, -1)
                    scene.add(mesh)
                }
                return scene
            }
            let camera = InstancedMeshRenderTestsPrivateSupport.instancedOrthoCamera()
            renderer.render(buildScene(instanced: true), camera)
            let instanced = try await renderer.readPixels()
            renderer.render(buildScene(instanced: false), camera)
            let ordinary = try await renderer.readPixels()
            #expect(InstancedMeshRenderTestsPrivateSupport.instancedMismatches(instanced, ordinary, tolerance: 1) == 0)
            #expect(
                !InstancedMeshRenderTestsPrivateSupport.instancedPixelMatches(
                    instanced,
                    worldX: 0,
                    worldY: 0,
                    color: [0, 255, 0, 255],
                )
            )
        }

        @Test("Transparent instanced material blends with the background")
        func transparentInstance() async throws {
            let renderer = try InstancedMeshRenderTestsPrivateSupport.instancedRenderer()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshBasicMaterial(parameters: .init(color: 0xff0000))
            material.color = Color(1, 0, 0)
            material.transparent = true
            material.opacity = 0.5
            scene.add(
                InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                    geometry: PlaneGeometry(4, 4),
                    material: material,
                    transforms: [InstancedMeshRenderTestsPrivateSupport.instancedTransform()],
                )
            )
            renderer.render(
                scene,
                InstancedMeshRenderTestsPrivateSupport.instancedOrthoCamera(left: -1, right: 1, top: 1, bottom: -1),
            )
            let readback = try await renderer.readPixels()
            let blended = InstancedMeshRenderTestsPrivateSupport.instancedPixel(
                readback,
                worldX: 0,
                worldY: 0,
                left: -1,
                right: 1,
                top: 1,
                bottom: -1,
            )
            let expected = UInt8((Float(0.5).linearToSRGB() * 255).rounded())
            #expect(blended == [expected, 0, expected, 255])
        }

        @Test("InstancedMesh casts shadows through the depth pass")
        func instancedShadows() async throws {
            let positions = [Vector3(0.8, 0.8, 1.5), Vector3(-0.5, 0.35, 1.5)]
            func buildScene(instanced: Bool, castShadow: Bool) -> Scene {
                let scene = Scene()
                scene.background = Color(0, 0, 1)
                let floor = Mesh(
                    PlaneGeometry(4, 4),
                    MeshLambertMaterial(parameters: .init(color: 0xffffff)),
                )
                floor.receiveShadow = true
                scene.add(floor)
                let casterMaterial = MeshLambertMaterial(parameters: .init(color: 0xffffff))
                if instanced {
                    let mesh = InstancedMeshRenderTestsPrivateSupport.instancedMesh(
                        geometry: BoxGeometry(1, 1, 1),
                        material: casterMaterial,
                        transforms: positions.map { InstancedMeshRenderTestsPrivateSupport.instancedTransform($0) },
                    )
                    mesh.castShadow = castShadow
                    scene.add(mesh)
                } else {
                    for position in positions {
                        let mesh = Mesh(BoxGeometry(1, 1, 1), casterMaterial)
                        mesh.position.copy(position)
                        mesh.castShadow = castShadow
                        scene.add(mesh)
                    }
                }
                let light = DirectionalLight(0xffffff, 1)
                light.position.set(2, 3, 4)
                light.castShadow = true
                scene.add(light)
                return scene
            }

            let renderer = try InstancedMeshRenderTestsPrivateSupport.instancedRenderer()
            renderer.shadowMap.enabled = true
            renderer.shadowMap.type = .pcf
            let camera = InstancedMeshRenderTestsPrivateSupport.instancedOrthoCamera()

            renderer.render(buildScene(instanced: true, castShadow: true), camera)
            let instancedShadow = try await renderer.readPixels()
            renderer.render(buildScene(instanced: false, castShadow: true), camera)
            let ordinaryShadow = try await renderer.readPixels()
            renderer.render(buildScene(instanced: true, castShadow: false), camera)
            let unshadowed = try await renderer.readPixels()

            #expect(
                InstancedMeshRenderTestsPrivateSupport.instancedMismatches(
                    instancedShadow,
                    ordinaryShadow,
                    tolerance: 1,
                ) == 0
            )
            var shadowedPixelCount = 0
            for index in 0..<(instancedShadow.width * instancedShadow.height) {
                let offset = index * 4
                let shadowPixel = Array(instancedShadow.pixels[offset..<(offset + 4)])
                let litPixel = Array(unshadowed.pixels[offset..<(offset + 4)])
                if InstancedMeshRenderTestsPrivateSupport.instancedLuminance(shadowPixel) + 30
                    < InstancedMeshRenderTestsPrivateSupport.instancedLuminance(litPixel)
                {
                    shadowedPixelCount += 1
                }
            }
            #expect(shadowedPixelCount > 50)
        }
    }
    private enum InstancedMeshRenderTestsPrivateSupport {
        @MainActor
        static func instancedRenderer() throws -> MetalRenderer {
            _ = try #require(MTLCreateSystemDefaultDevice())
            return try MetalRenderer(offscreenWidth: 128, offscreenHeight: 128)
        }

        @MainActor
        static func instancedOrthoCamera(
            left: Float = -2,
            right: Float = 2,
            top: Float = 2,
            bottom: Float = -2,
        ) -> OrthographicCamera {
            let camera = OrthographicCamera(left, right, top, bottom, 0.1, 100)
            camera.position.set(0, 0, 5)
            return camera
        }

        @MainActor
        static func instancedTransform(
            _ position: Vector3 = Vector3(0, 0, 0),
            _ rotation: Vector3 = Vector3(0, 0, 0),
            _ scale: Vector3 = Vector3(1, 1, 1),
        ) -> Matrix4 {
            var quaternion = Quaternion()
            quaternion.setFromEuler(Euler(rotation.x, rotation.y, rotation.z))
            var matrix = Matrix4()
            matrix.compose(position, quaternion, scale)
            return matrix
        }

        @MainActor
        static func instancedMesh(
            geometry: BufferGeometry,
            material: Material,
            transforms: [Matrix4],
            colors: [Color?] = [],
        ) -> InstancedMesh {
            let mesh = InstancedMesh(geometry, material, transforms.count)
            for (index, matrix) in transforms.enumerated() {
                mesh.setMatrixAt(index, matrix)
                if index < colors.count, let color = colors[index] {
                    mesh.setColorAt(index, color)
                }
            }
            mesh.instanceMatrix.needsUpdate = true
            mesh.instanceColor?.needsUpdate = true
            mesh.computeBoundingSphere()
            return mesh
        }

        static func instancedPixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
            let offset = (y * readback.width + x) * 4
            return Array(readback.pixels[offset..<(offset + 4)])
        }

        static func instancedPixel(
            _ readback: MetalReadback,
            worldX: Float,
            worldY: Float,
            left: Float = -2,
            right: Float = 2,
            top: Float = 2,
            bottom: Float = -2,
        ) -> [UInt8] {
            let x = Int((((worldX - left) / (right - left)) * Float(readback.width)).rounded())
            let y = Int((((top - worldY) / (top - bottom)) * Float(readback.height)).rounded())
            let clampedX = min(max(0, x), readback.width - 1)
            let clampedY = min(max(0, y), readback.height - 1)
            return InstancedMeshRenderTestsPrivateSupport.instancedPixel(readback, clampedX, clampedY)
        }

        static func instancedPixelMatches(
            _ readback: MetalReadback,
            worldX: Float,
            worldY: Float,
            color: [UInt8],
            tolerance: Int = 1,
            left: Float = -2,
            right: Float = 2,
            top: Float = 2,
            bottom: Float = -2,
        ) -> Bool {
            let pixel = InstancedMeshRenderTestsPrivateSupport.instancedPixel(
                readback,
                worldX: worldX,
                worldY: worldY,
                left: left,
                right: right,
                top: top,
                bottom: bottom,
            )
            for channel in 0..<4 where abs(Int(pixel[channel]) - Int(color[channel])) > tolerance {
                return false
            }
            return true
        }

        static func instancedMismatches(
            _ lhs: MetalReadback,
            _ rhs: MetalReadback,
            tolerance: Int,
        ) -> Int {
            var mismatches = 0
            let pixelCount = min(lhs.pixels.count, rhs.pixels.count) / 4
            for index in 0..<pixelCount {
                let offset = index * 4
                for channel in 0..<4
                where abs(Int(lhs.pixels[offset + channel]) - Int(rhs.pixels[offset + channel])) > tolerance {
                    mismatches += 1
                    break
                }
            }
            return mismatches
        }

        static func instancedLuminance(_ pixel: [UInt8]) -> Int {
            Int(pixel[0]) + Int(pixel[1]) + Int(pixel[2])
        }

        @MainActor
        static func instancedSolidTexture(red: Float, green: Float, blue: Float) -> Texture {
            let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
            guard
                let context = CGContext(
                    data: nil,
                    width: 2,
                    height: 2,
                    bitsPerComponent: 8,
                    bytesPerRow: 8,
                    space: colorSpace,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
                )
            else { preconditionFailure("Unable to create test graphics context") }
            context.setFillColor(red: CGFloat(red), green: CGFloat(green), blue: CGFloat(blue), alpha: 1)
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
            guard let image = context.makeImage() else { preconditionFailure("Unable to create test image") }
            let texture = Texture(.cgImage(image))
            texture.colorSpace = SRGBColorSpace
            return texture
        }

        @MainActor
        static func makeColoredVertexGeometry(_ geometry: BufferGeometry, color: Color) {
            guard let position = geometry.attributes[.position] else { return }
            var values: [Float] = []
            values.reserveCapacity(position.count * 3)
            for _ in 0..<position.count {
                values.append(contentsOf: [color.r, color.g, color.b])
            }
            geometry.setAttribute(.color, Float32BufferAttribute(values, 3))
        }
    }

#endif
