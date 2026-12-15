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
    @Suite("SceneRenderer objects")
    struct SceneRenderObjectTests {
        @Test("Line renders a horizontal segment between two points")
        func horizontalLine() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let geometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [-1, 0, 0, 1, 0, 0])
            let material = LineBasicMaterial(parameters: .init(color: Color(1, 0, 0)))
            scene.add(Line(geometry, material))
            renderer.render(scene, SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera())
            let readback = try await renderer.readPixels()

            for x in [40, 64, 88] {
                #expect(
                    SceneRenderObjectTestsPrivateSupport.containsPixel(
                        readback,
                        xRange: x...x,
                        yRange: 60...68,
                        where: SceneRenderObjectTestsPrivateSupport.isRed,
                    ),
                    "expected red line pixel at column \(x)",
                )
            }
            #expect(
                !SceneRenderObjectTestsPrivateSupport.containsPixel(
                    readback,
                    xRange: 0...24,
                    yRange: 0...127,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(readback, 64, 40) == [0, 255, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(readback, 64, 96) == [0, 255, 0, 255])
        }

        @Test("LineSegments draws two segments with a background gap")
        func lineSegments() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let geometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [
                -1.5, 0, 0,
                -0.5, 0, 0,
                0.5, 0, 0,
                1.5, 0, 0,
            ])
            let material = LineBasicMaterial(parameters: .init(color: Color(1, 0, 0)))
            scene.add(LineSegments(geometry, material))
            renderer.render(scene, SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera())
            let readback = try await renderer.readPixels()

            #expect(
                SceneRenderObjectTestsPrivateSupport.containsPixel(
                    readback,
                    xRange: 28...36,
                    yRange: 60...68,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )
            #expect(
                SceneRenderObjectTestsPrivateSupport.containsPixel(
                    readback,
                    xRange: 92...100,
                    yRange: 60...68,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )
            #expect(
                !SceneRenderObjectTestsPrivateSupport.containsPixel(
                    readback,
                    xRange: 56...72,
                    yRange: 0...127,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )
            for y in 56...72 {
                #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(readback, 64, y) == [0, 255, 0, 255])
            }
        }

        @Test("LineLoop closes back to its first vertex")
        func lineLoop() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera()
            let positions: [Float] = [0, 1, 0, -1, -1, 0, 1, -1, 0]

            let openScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let openGeometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: positions)
            openScene.add(Line(openGeometry, LineBasicMaterial(parameters: .init(color: Color(1, 0, 0)))))
            renderer.render(openScene, camera)
            let open = try await renderer.readPixels()
            #expect(
                !SceneRenderObjectTestsPrivateSupport.containsPixel(
                    open,
                    xRange: 72...88,
                    yRange: 58...70,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )
            #expect(
                SceneRenderObjectTestsPrivateSupport.containsPixel(
                    open,
                    xRange: 40...56,
                    yRange: 58...70,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )
            #expect(
                SceneRenderObjectTestsPrivateSupport.containsPixel(
                    open,
                    xRange: 58...70,
                    yRange: 90...102,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )

            let loopScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let loopGeometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: positions)
            loopScene.add(LineLoop(loopGeometry, LineBasicMaterial(parameters: .init(color: Color(1, 0, 0)))))
            renderer.render(loopScene, camera)
            let loop = try await renderer.readPixels()
            #expect(
                SceneRenderObjectTestsPrivateSupport.containsPixel(
                    loop,
                    xRange: 72...88,
                    yRange: 58...70,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )
        }

        @Test("Indexed line geometry follows its index buffer")
        func indexedLine() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera()
            let positions: [Float] = [-1, 0, 0, 0, 1, 0, 1, 0, 0]

            let indexedScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let indexedGeometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(
                positions: positions,
                indices: [2, 0, 1],
            )
            indexedScene.add(
                Line(indexedGeometry, LineBasicMaterial(parameters: .init(color: Color(1, 0, 0))))
            )
            renderer.render(indexedScene, camera)
            let indexed = try await renderer.readPixels()
            #expect(
                SceneRenderObjectTestsPrivateSupport.containsPixel(
                    indexed,
                    xRange: 56...72,
                    yRange: 58...70,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )

            let sequentialScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let sequentialGeometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: positions)
            sequentialScene.add(
                Line(sequentialGeometry, LineBasicMaterial(parameters: .init(color: Color(1, 0, 0))))
            )
            renderer.render(sequentialScene, camera)
            let sequential = try await renderer.readPixels()
            #expect(
                !SceneRenderObjectTestsPrivateSupport.containsPixel(
                    sequential,
                    xRange: 58...70,
                    yRange: 60...68,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )
        }

        @Test("Line vertex colors modulate the line color")
        func lineVertexColors() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let geometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(
                positions: [-1, 0, 0, 1, 0, 0],
                colors: [0, 0, 1, 0, 0, 1],
            )
            let material = LineBasicMaterial(
                parameters: .init(
                    vertexColors: true,
                    color: Color(1, 1, 1),
                )
            )
            scene.add(Line(geometry, material))
            renderer.render(scene, SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(
                SceneRenderObjectTestsPrivateSupport.containsPixel(readback, xRange: 60...68, yRange: 60...68) {
                    pixel in
                    pixel == [0, 0, 255, 255]
                }
            )
        }

        @Test("Points render a colored point and size increases coverage")
        func pointsAndSize() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let geometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [0, 0, 0])
            let material = PointsMaterial(parameters: .init(color: Color(1, 0, 0), size: 4))
            let points = Points(geometry, material)
            scene.add(points)
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera()

            renderer.render(scene, camera)
            let small = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(small, 64, 64) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(small, 69, 64) == [0, 255, 0, 255])
            let smallCount = SceneRenderObjectTestsPrivateSupport.countPixels(small) { $0 == [255, 0, 0, 255] }
            #expect(smallCount > 0)

            material.size = 12
            renderer.render(scene, camera)
            let large = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(large, 64, 64) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(large, 69, 64) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(large, 64, 100) == [0, 255, 0, 255])
            let largeCount = SceneRenderObjectTestsPrivateSupport.countPixels(large) { $0 == [255, 0, 0, 255] }
            #expect(largeCount > smallCount * 3)
        }

        @Test("PointsMaterial map changes the point color")
        func pointsMap() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let geometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [0, 0, 0])
            let material = PointsMaterial(parameters: .init(color: Color(1, 1, 1), size: 10))
            scene.add(Points(geometry, material))
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera()

            material.map = SceneRenderObjectTestsPrivateSupport.solidTexture(red: 0, green: 0, blue: 1)
            renderer.render(scene, camera)
            let mapped = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(mapped, 64, 64) == [0, 0, 255, 255])
            #expect(renderer.sceneRenderer.textureCacheCount == 1)

            material.map = nil
            renderer.render(scene, camera)
            let unmapped = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(unmapped, 64, 64) == [255, 255, 255, 255])
        }

        @Test("Points map samples the point coordinate with upright texture orientation")
        func pointsMapOrientation() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let geometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [0, 0, 0])
            let material = PointsMaterial(
                parameters: .init(
                    color: Color(1, 1, 1),
                    size: 64,
                )
            )
            material.map = SceneRenderObjectTestsPrivateSupport.quadrantTexture()
            scene.add(Points(geometry, material))
            renderer.render(scene, SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(readback, 40, 40) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(readback, 88, 40) == [0, 255, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(readback, 40, 88) == [0, 0, 255, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(readback, 88, 88) == [255, 255, 0, 255])
        }

        @Test("Points sizeAttenuation shrinks points with perspective distance")
        func pointsSizeAttenuation() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let geometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [0, 0, 0])
            let material = PointsMaterial(
                parameters: .init(
                    color: Color(1, 0, 0),
                    size: 0.5,
                    sizeAttenuation: true,
                )
            )
            let points = Points(geometry, material)
            scene.add(points)
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectPerspectiveCamera()

            renderer.render(scene, camera)
            let near = try await renderer.readPixels()
            let nearCount = SceneRenderObjectTestsPrivateSupport.countPixels(near) { $0 == [255, 0, 0, 255] }
            #expect(nearCount > 0)

            points.position.z = -5
            renderer.render(scene, camera)
            let far = try await renderer.readPixels()
            let farCount = SceneRenderObjectTestsPrivateSupport.countPixels(far) { $0 == [255, 0, 0, 255] }
            #expect(farCount > 0)
            #expect(nearCount > farCount)
        }

        @Test("Points vertex colors modulate the point color")
        func pointsVertexColors() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let geometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(
                positions: [0, 0, 0],
                colors: [0, 1, 1],
            )
            let material = PointsMaterial(
                parameters: .init(
                    vertexColors: true,
                    color: Color(1, 1, 1),
                    size: 8,
                )
            )
            scene.add(Points(geometry, material))
            renderer.render(scene, SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera())
            #expect(
                SceneRenderObjectTestsPrivateSupport.objectPixel(try await renderer.readPixels(), 64, 64) == [
                    0, 255, 255, 255,
                ]
            )
        }

        @Test("Sprite renders a centered billboard with color, opacity, and map")
        func spriteColorOpacityAndMap() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera()

            let colorScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let material = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 0, 0),
                )
            )
            colorScene.add(Sprite(material))
            renderer.render(colorScene, camera)
            let colored = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(colored, 64, 64) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(colored, 56, 64) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(colored, 52, 52) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(colored, 44, 64) == [0, 255, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(colored, 64, 44) == [0, 255, 0, 255])

            let opacityScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene(background: Color(0, 0, 1))
            let opacityMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.5,
                    transparent: true,
                    color: Color(1, 0, 0),
                )
            )
            opacityScene.add(Sprite(opacityMaterial))
            renderer.render(opacityScene, camera)
            let blended = SceneRenderObjectTestsPrivateSupport.objectPixel(try await renderer.readPixels(), 64, 64)
            let expected = UInt8((Float(0.5).linearToSRGB() * 255).rounded())
            #expect(abs(Int(blended[0]) - Int(expected)) <= 1)
            #expect(blended[1] == 0)
            #expect(abs(Int(blended[2]) - Int(expected)) <= 1)
            #expect(blended[3] == 255)

            let mapScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene(background: Color(0, 0, 1))
            let mapMaterial = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 1, 1),
                    map: SceneRenderObjectTestsPrivateSupport.solidTexture(red: 1, green: 1, blue: 0),
                )
            )
            mapScene.add(Sprite(mapMaterial))
            renderer.render(mapScene, camera)
            let mapped = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(mapped, 64, 64) == [255, 255, 0, 255])
            #expect(renderer.sceneRenderer.textureCacheCount >= 1)
        }

        @Test("Sprite rotation rotates the billboard quad")
        func spriteRotation() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let material = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 0, 0),
                )
            )
            scene.add(Sprite(material))
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera()

            renderer.render(scene, camera)
            let unrotated = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(unrotated, 50, 50) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(unrotated, 82, 64) == [0, 255, 0, 255])

            material.rotation = Float.pi / 4
            renderer.render(scene, camera)
            let rotated = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(rotated, 64, 64) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(rotated, 50, 50) == [0, 255, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(rotated, 82, 64) == [255, 0, 0, 255])
        }

        @Test("Sprite center shifts the billboard anchor")
        func spriteCenter() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let material = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 0, 0),
                )
            )
            let sprite = Sprite(material)
            scene.add(sprite)
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera()

            renderer.render(scene, camera)
            let centered = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(centered, 80, 48) == [0, 255, 0, 255])

            sprite.center.set(0, 0)
            renderer.render(scene, camera)
            let anchored = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(anchored, 80, 48) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(anchored, 48, 48) == [0, 255, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(anchored, 80, 80) == [0, 255, 0, 255])
        }

        @Test("Sprite scale enlarges the billboard region")
        func spriteScale() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let material = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 0, 0),
                )
            )
            let sprite = Sprite(material)
            scene.add(sprite)
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera()

            renderer.render(scene, camera)
            let small = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(small, 56, 64) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(small, 40, 64) == [0, 255, 0, 255])

            sprite.scale.set(2, 2, 1)
            renderer.render(scene, camera)
            let large = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(large, 64, 64) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(large, 40, 64) == [255, 0, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(large, 100, 64) == [0, 255, 0, 255])
        }

        @Test("Sprite sizeAttenuation controls perspective size scaling")
        func spriteSizeAttenuation() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let material = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 0, 0),
                )
            )
            let sprite = Sprite(material)
            sprite.scale.set(0.25, 0.25, 1)
            scene.add(sprite)
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectPerspectiveCamera()

            material.sizeAttenuation = false
            renderer.render(scene, camera)
            let nearConstant = SceneRenderObjectTestsPrivateSupport.countPixels(try await renderer.readPixels()) {
                $0 == [255, 0, 0, 255]
            }
            sprite.position.z = -3
            renderer.render(scene, camera)
            let farConstant = SceneRenderObjectTestsPrivateSupport.countPixels(try await renderer.readPixels()) {
                $0 == [255, 0, 0, 255]
            }
            #expect(nearConstant > 0)
            #expect(farConstant > 0)
            #expect(abs(nearConstant - farConstant) <= max(12, nearConstant / 8))

            material.sizeAttenuation = true
            sprite.position.z = 0
            renderer.render(scene, camera)
            let nearAttenuated = SceneRenderObjectTestsPrivateSupport.countPixels(try await renderer.readPixels()) {
                $0 == [255, 0, 0, 255]
            }
            sprite.position.z = -3
            renderer.render(scene, camera)
            let farAttenuated = SceneRenderObjectTestsPrivateSupport.countPixels(try await renderer.readPixels()) {
                $0 == [255, 0, 0, 255]
            }
            #expect(nearAttenuated > farAttenuated)
        }

        @Test("Transparent sprites render back to front")
        func transparentSprites() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene(background: Color(0, 0, 0))
            let nearMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.5,
                    transparent: true,
                    color: Color(1, 0, 0),
                )
            )
            let farMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.5,
                    transparent: true,
                    color: Color(0, 1, 0),
                )
            )
            let near = Sprite(nearMaterial)
            near.position.set(0, 0, 0.5)
            let far = Sprite(farMaterial)
            far.position.set(0, 0, -1)
            scene.add(near, far)
            renderer.render(scene, SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera())
            let blended = SceneRenderObjectTestsPrivateSupport.objectPixel(try await renderer.readPixels(), 64, 64)
            let expectedRed = UInt8((Float(0.5).linearToSRGB() * 255).rounded())
            let expectedGreen = UInt8((Float(0.25).linearToSRGB() * 255).rounded())
            #expect(abs(Int(blended[0]) - Int(expectedRed)) <= 1)
            #expect(abs(Int(blended[1]) - Int(expectedGreen)) <= 1)
            #expect(blended[2] == 0)
            #expect(blended[3] == 255)
        }

        @Test("Alpha test discards line, points, and sprite fragments")
        func alphaTestObjects() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera()

            let lineScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let lineGeometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [-1, 0, 0, 1, 0, 0])
            let lineMaterial = LineBasicMaterial(
                parameters: .init(
                    opacity: 0.25,
                    alphaTest: 0.5,
                    color: Color(1, 0, 0),
                )
            )
            lineScene.add(Line(lineGeometry, lineMaterial))
            renderer.render(lineScene, camera)
            let line = try await renderer.readPixels()
            #expect(
                !SceneRenderObjectTestsPrivateSupport.containsPixel(
                    line,
                    xRange: 30...98,
                    yRange: 58...70,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )

            let pointsScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let pointsGeometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [0, 0, 0])
            let pointsMaterial = PointsMaterial(
                parameters: .init(
                    opacity: 0.25,
                    alphaTest: 0.5,
                    color: Color(1, 0, 0),
                    size: 10,
                )
            )
            pointsScene.add(Points(pointsGeometry, pointsMaterial))
            renderer.render(pointsScene, camera)
            let points = try await renderer.readPixels()
            #expect(
                !SceneRenderObjectTestsPrivateSupport.containsPixel(
                    points,
                    xRange: 50...78,
                    yRange: 50...78,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )

            let spriteScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let spriteMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.25,
                    transparent: false,
                    alphaTest: 0.5,
                    color: Color(1, 0, 0),
                )
            )
            spriteScene.add(Sprite(spriteMaterial))
            renderer.render(spriteScene, camera)
            let sprite = try await renderer.readPixels()
            #expect(
                !SceneRenderObjectTestsPrivateSupport.containsPixel(
                    sprite,
                    xRange: 0...127,
                    yRange: 0...127,
                    where: SceneRenderObjectTestsPrivateSupport.isRed,
                )
            )
        }

        @Test("Line applies scene fog")
        func lineFog() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene(background: Color(0, 0, 1))
            let geometry = SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [-1, 0, 0, 1, 0, 0])
            scene.add(Line(geometry, LineBasicMaterial(parameters: .init(color: Color(1, 1, 1)))))
            scene.fog = Fog(Color(1, 0, 0), 2, 8)
            renderer.render(scene, SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera())
            let readback = try await renderer.readPixels()
            let expected = UInt8((Float(0.5).linearToSRGB() * 255).rounded())
            let fogged = SceneRenderObjectTestsPrivateSupport.containsPixel(readback, xRange: 60...68, yRange: 60...68)
            { pixel in
                pixel[0] == 255
                    && abs(Int(pixel[1]) - Int(expected)) <= 3
                    && abs(Int(pixel[2]) - Int(expected)) <= 3
            }
            #expect(fogged)
        }

        @Test("Hidden lines, points, sprites, and parent subtrees are skipped")
        func hiddenObjects() async throws {
            let renderer = try SceneRenderObjectTestsPrivateSupport.makeObjectRenderer()
            let camera = SceneRenderObjectTestsPrivateSupport.makeObjectOrthoCamera()

            let scene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let line = Line(
                SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [-1, 0, 0, 1, 0, 0]),
                LineBasicMaterial(parameters: .init(color: Color(1, 0, 0))),
            )
            line.visible = false
            let points = Points(
                SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [0, 0, 0]),
                PointsMaterial(parameters: .init(color: Color(1, 0, 0), size: 12)),
            )
            points.visible = false
            let sprite = Sprite(SpriteMaterial(parameters: .init(color: Color(1, 0, 0))))
            sprite.visible = false
            scene.add(line, points, sprite)
            renderer.render(scene, camera)
            let hidden = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(hidden, 64, 64) == [0, 255, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.countPixels(hidden) { $0 == [255, 0, 0, 255] } == 0)

            let groupScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let group = Group()
            group.visible = false
            let groupedLine = Line(
                SceneRenderObjectTestsPrivateSupport.makeLineGeometry(positions: [-1, 0, 0, 1, 0, 0]),
                LineBasicMaterial(parameters: .init(color: Color(1, 0, 0))),
            )
            let groupedSprite = Sprite(SpriteMaterial(parameters: .init(color: Color(1, 0, 0))))
            group.add(groupedLine, groupedSprite)
            groupScene.add(group)
            renderer.render(groupScene, camera)
            let grouped = try await renderer.readPixels()
            #expect(SceneRenderObjectTestsPrivateSupport.objectPixel(grouped, 64, 64) == [0, 255, 0, 255])
            #expect(SceneRenderObjectTestsPrivateSupport.countPixels(grouped) { $0 == [255, 0, 0, 255] } == 0)

            let materialScene = SceneRenderObjectTestsPrivateSupport.makeObjectScene()
            let hiddenSpriteMaterial = SpriteMaterial(parameters: .init(color: Color(1, 0, 0)))
            hiddenSpriteMaterial.visible = false
            materialScene.add(Sprite(hiddenSpriteMaterial))
            renderer.render(materialScene, camera)
            #expect(
                SceneRenderObjectTestsPrivateSupport.objectPixel(try await renderer.readPixels(), 64, 64) == [
                    0, 255, 0, 255,
                ]
            )
        }
    }
    private enum SceneRenderObjectTestsPrivateSupport {
        @MainActor
        static func makeObjectRenderer(width: Int = 128, height: Int = 128) throws -> MetalRenderer {
            _ = try #require(MTLCreateSystemDefaultDevice())
            return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
        }

        @MainActor
        static func makeObjectOrthoCamera(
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

        @MainActor
        static func makeObjectPerspectiveCamera(
            fov: Float = 45,
            aspect: Float = 1,
            near: Float = 0.1,
            far: Float = 100,
            position: Vector3 = Vector3(0, 0, 5),
        ) -> PerspectiveCamera {
            let camera = PerspectiveCamera(fov, aspect, near, far)
            camera.position.copy(position)
            return camera
        }

        @MainActor
        static func makeObjectScene(background: Color = Color(0, 1, 0)) -> Scene {
            let scene = Scene()
            scene.background = background
            return scene
        }

        static func objectPixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
            let offset = (y * readback.width + x) * 4
            return Array(readback.pixels[offset..<(offset + 4)])
        }

        static func readbackMatches(
            _ readback: MetalReadback,
            x: Int,
            y: Int,
            color: [UInt8],
            tolerance: Int = 0,
        ) -> Bool {
            let pixel = SceneRenderObjectTestsPrivateSupport.objectPixel(readback, x, y)
            for channel in 0..<3 where abs(Int(pixel[channel]) - Int(color[channel])) > tolerance {
                return false
            }
            return true
        }

        static func countPixels(
            _ readback: MetalReadback,
            xRange: ClosedRange<Int>? = nil,
            yRange: ClosedRange<Int>? = nil,
            where predicate: ([UInt8]) -> Bool,
        ) -> Int {
            let xs = xRange ?? 0...(readback.width - 1)
            let ys = yRange ?? 0...(readback.height - 1)
            var count = 0
            for y in ys {
                for x in xs where predicate(SceneRenderObjectTestsPrivateSupport.objectPixel(readback, x, y)) {
                    count += 1
                }
            }
            return count
        }

        static func containsPixel(
            _ readback: MetalReadback,
            xRange: ClosedRange<Int>,
            yRange: ClosedRange<Int>,
            where predicate: ([UInt8]) -> Bool,
        ) -> Bool {
            SceneRenderObjectTestsPrivateSupport.countPixels(
                readback,
                xRange: xRange,
                yRange: yRange,
                where: predicate,
            ) > 0
        }

        static func isRed(_ pixel: [UInt8]) -> Bool {
            pixel == [255, 0, 0, 255]
        }

        static func isGreen(_ pixel: [UInt8]) -> Bool {
            pixel == [0, 255, 0, 255]
        }

        @MainActor
        static func makeLineGeometry(
            positions: [Float],
            colors: [Float]? = nil,
            colorItemSize: Int = 3,
            indices: [Int]? = nil,
        ) -> BufferGeometry {
            let geometry = BufferGeometry()
            geometry.setAttribute(.position, Float32BufferAttribute(positions, 3))
            if let colors {
                geometry.setAttribute(.color, Float32BufferAttribute(colors, colorItemSize))
            }
            if let indices {
                geometry.setIndex(indices)
            }
            return geometry
        }

        @MainActor
        static func solidObjectImage(
            width: Int,
            height: Int,
            red: Float,
            green: Float,
            blue: Float,
            alpha: Float = 1,
        ) -> CGImage {
            let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
            guard
                let context = CGContext(
                    data: nil,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: width * 4,
                    space: colorSpace,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
                )
            else { preconditionFailure("Unable to create test graphics context") }
            context.setFillColor(red: CGFloat(red), green: CGFloat(green), blue: CGFloat(blue), alpha: CGFloat(alpha))
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
            guard let image = context.makeImage() else { preconditionFailure("Unable to create test image") }
            return image
        }

        @MainActor
        static func solidTexture(
            red: Float,
            green: Float,
            blue: Float,
        ) -> Texture {
            let texture = Texture(
                .cgImage(
                    SceneRenderObjectTestsPrivateSupport.solidObjectImage(
                        width: 4,
                        height: 4,
                        red: red,
                        green: green,
                        blue: blue,
                    )
                )
            )
            texture.colorSpace = SRGBColorSpace
            texture.magFilter = .nearest
            texture.minFilter = .nearest
            texture.generateMipmaps = false
            return texture
        }

        @MainActor
        static func quadrantTexture() -> Texture {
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
            context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
            context.fill(CGRect(x: 0, y: 1, width: 1, height: 1))
            context.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
            context.fill(CGRect(x: 1, y: 1, width: 1, height: 1))
            context.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
            context.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
            context.setFillColor(red: 1, green: 1, blue: 0, alpha: 1)
            context.fill(CGRect(x: 1, y: 0, width: 1, height: 1))
            guard let image = context.makeImage() else { preconditionFailure("Unable to create test image") }
            let texture = Texture(.cgImage(image))
            texture.colorSpace = SRGBColorSpace
            texture.magFilter = .nearest
            texture.minFilter = .nearest
            texture.generateMipmaps = false
            return texture
        }
    }

#endif
