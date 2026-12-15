#if canImport(Metal)
    import Metal
    import Testing
    @_spi(ThreeSwiftInternal) import ThreeCore
    @_spi(ThreeSwiftInternal) import ThreeGeometries
    import ThreeMaterials
    @_spi(ThreeSwiftInternal) import ThreeMath
    @_spi(ThreeSwiftInternal) import ThreeNodes
    @_spi(ThreeSwiftInternal) import ThreeObjects
    import ThreeRenderMetal
    import ThreeSnapshotTesting
    import ThreeTextures
    import CoreGraphics

    @MainActor
    @Suite("NodeMaterial rendering")
    struct NodeMaterialRenderTests {
        @Test("Solid colorNode renders a red plane")
        func solidColor() async throws {
            let renderer = try NodeMaterialRenderTestsPrivateSupport.makeNodeRenderer(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let material = NodeMaterial()
            material.colorNode = ColorNode(0xff0000)
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, NodeMaterialRenderTestsPrivateSupport.makeOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(NodeMaterialRenderTestsPrivateSupport.pixel(readback, 32, 32) == [255, 0, 0, 255])
        }

        @Test("Uniform color updates render without rebuilding the pipeline")
        func uniformColorUpdate() async throws {
            let renderer = try NodeMaterialRenderTestsPrivateSupport.makeNodeRenderer(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let tint = UniformNode(Color(0, 1, 0), nodeType: "color")
            tint.setName("tint")
            let material = MeshBasicNodeMaterial()
            material.colorNode = tint
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let camera = NodeMaterialRenderTestsPrivateSupport.makeOrthoCamera()

            renderer.render(scene, camera)
            #expect(
                NodeMaterialRenderTestsPrivateSupport.pixel(try await renderer.readPixels(), 32, 32) == [
                    0, 255, 0, 255,
                ]
            )

            tint.setValue(Color(1, 0, 0))
            renderer.render(scene, camera)
            #expect(
                NodeMaterialRenderTestsPrivateSupport.pixel(try await renderer.readPixels(), 32, 32) == [
                    255, 0, 0, 255,
                ]
            )
        }

        @Test("Texture nodes sample an uploaded texture")
        func textureSampling() async throws {
            let renderer = try NodeMaterialRenderTestsPrivateSupport.makeNodeRenderer(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let sourceTexture = Texture(.data(Data([0, 0, 255, 255]), width: 1, height: 1))
            sourceTexture.colorSpace = SRGBColorSpace
            let material = NodeMaterial()
            material.colorNode = TextureNode(sourceTexture).rgb
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, NodeMaterialRenderTestsPrivateSupport.makeOrthoCamera())
            #expect(
                NodeMaterialRenderTestsPrivateSupport.pixel(try await renderer.readPixels(), 32, 32) == [
                    0, 0, 255, 255,
                ]
            )
        }

        @Test("Default NodeMaterial color and map render through node texture sampling")
        func defaultColorAndMap() async throws {
            let renderer = try NodeMaterialRenderTestsPrivateSupport.makeNodeRenderer(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(1, 0, 0)
            let sourceTexture = Texture(.data(Data([0, 255, 0, 255]), width: 1, height: 1))
            sourceTexture.colorSpace = SRGBColorSpace
            let material = NodeMaterial()
            material.color = Color(1, 1, 1)
            material.map = sourceTexture
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, NodeMaterialRenderTestsPrivateSupport.makeOrthoCamera())
            #expect(
                NodeMaterialRenderTestsPrivateSupport.pixel(try await renderer.readPixels(), 32, 32) == [
                    0, 255, 0, 255,
                ]
            )
        }

        @Test("UV varying creates a horizontal gradient across a plane")
        func uvGradient() async throws {
            let renderer = try NodeMaterialRenderTestsPrivateSupport.makeNodeRenderer(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let material = NodeMaterial()
            material.colorNode = UVNode().x.vec3(0, 0)
            scene.add(Mesh(PlaneGeometry(2, 2), material))
            renderer.render(scene, NodeMaterialRenderTestsPrivateSupport.makeOrthoCamera())
            let readback = try await renderer.readPixels()
            let left = NodeMaterialRenderTestsPrivateSupport.pixel(readback, 4, 32)
            let right = NodeMaterialRenderTestsPrivateSupport.pixel(readback, 60, 32)
            #expect(left[1] == 0)
            #expect(right[1] == 0)
            #expect(left[2] == 0)
            #expect(right[2] == 0)
            #expect(Int(left[0]) < 100)
            #expect(Int(right[0]) > 190)
        }

        @Test("Vertex colors multiply the diffuse color")
        func vertexColors() async throws {
            let renderer = try NodeMaterialRenderTestsPrivateSupport.makeNodeRenderer(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let geometry = PlaneGeometry(4, 4)
            let count = geometry.attributes[.position]?.count ?? 0
            var colors: [Float] = []
            for _ in 0..<count {
                colors.append(contentsOf: [0, 1, 0, 1])
            }
            geometry.setAttribute(.color, Float32BufferAttribute(colors, 4))
            let material = NodeMaterial()
            material.vertexColors = true
            scene.add(Mesh(geometry, material))
            renderer.render(scene, NodeMaterialRenderTestsPrivateSupport.makeOrthoCamera())
            #expect(
                NodeMaterialRenderTestsPrivateSupport.pixel(try await renderer.readPixels(), 32, 32) == [
                    0, 255, 0, 255,
                ]
            )
        }

        @Test("Opacity nodes blend transparent node materials")
        func opacityBlending() async throws {
            let renderer = try NodeMaterialRenderTestsPrivateSupport.makeNodeRenderer(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = NodeMaterial()
            material.colorNode = ColorNode(0xff0000)
            material.opacityNode = ConstNode(float: 0.5)
            material.transparent = true
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, NodeMaterialRenderTestsPrivateSupport.makeOrthoCamera())
            let blended = NodeMaterialRenderTestsPrivateSupport.pixel(try await renderer.readPixels(), 32, 32)
            #expect(blended[1] == 0)
            #expect(Int(blended[0]) > 150)
            #expect(Int(blended[2]) > 150)
            #expect(blended[3] == 255)
        }

        @Test("Alpha testing discards transparent fragments")
        func alphaTest() async throws {
            let renderer = try NodeMaterialRenderTestsPrivateSupport.makeNodeRenderer(width: 64, height: 64)
            let camera = NodeMaterialRenderTestsPrivateSupport.makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let material = NodeMaterial()
            material.colorNode = ColorNode(0xff0000)
            material.opacityNode = ConstNode(float: 0.25)
            material.alphaTest = 0.5
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, camera)
            #expect(
                NodeMaterialRenderTestsPrivateSupport.pixel(try await renderer.readPixels(), 32, 32) == [
                    0, 255, 0, 255,
                ]
            )

            material.opacityNode = ConstNode(float: 1)
            renderer.render(scene, camera)
            #expect(
                NodeMaterialRenderTestsPrivateSupport.pixel(try await renderer.readPixels(), 32, 32) == [
                    255, 0, 0, 255,
                ]
            )
        }

        @Test("Vertex positionNode offsets geometry")
        func positionNodeOffsetsGeometry() async throws {
            let renderer = try NodeMaterialRenderTestsPrivateSupport.makeNodeRenderer(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = NodeMaterial()
            material.colorNode = ColorNode(0x00ff00)
            material.positionNode = PositionNode(.local).add(Vector3Node(1, 0, 0))
            let mesh = Mesh(PlaneGeometry(1, 2), material)
            mesh.position.set(-1, 0, 0)
            scene.add(mesh)
            renderer.render(scene, NodeMaterialRenderTestsPrivateSupport.makeOrthoCamera())
            let readback = try await reader(renderer)
            #expect(NodeMaterialRenderTestsPrivateSupport.pixel(readback, 42, 32) == [0, 255, 0, 255])
            #expect(NodeMaterialRenderTestsPrivateSupport.pixel(readback, 12, 32) == [0, 0, 255, 255])
        }

        private func reader(_ renderer: MetalRenderer) async throws -> MetalReadback {
            try await renderer.readPixels()
        }

        @Test("Node material functions and loops render")
        func functionLoopRender() async throws {
            let renderer = try NodeMaterialRenderTestsPrivateSupport.makeNodeRenderer(width: 64, height: 64)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let accumulate = FunctionNode("accumulateFactor", inputs: [("x", "float")], returnType: "float") {
                args,
                builder in
                let sum = ConstNode(float: 0).toVar("sum")
                _ = builder.build(sum, "float")
                let loop = LoopNode(4) { index, loopBuilder in
                    let term = args[0].mul(index.float().add(1).mul(0.25))
                    _ = loopBuilder.build(sum.addAssign(term), "void")
                }
                _ = builder.build(loop, "void")
                return sum
            }
            let material = NodeMaterial()
            material.colorNode = Vector3Node(0, accumulate.call(ConstNode(float: 0.25)), 0)
            scene.add(Mesh(PlaneGeometry(2, 2), material))
            renderer.render(scene, NodeMaterialRenderTestsPrivateSupport.makeOrthoCamera())
            let readback = try await renderer.readPixels()
            let center = NodeMaterialRenderTestsPrivateSupport.pixel(readback, 32, 32)
            #expect(center[0] == 0)
            #expect(center[1] > 180)
            #expect(center[2] == 0)
        }

        @Test("Node material scene snapshot")
        func snapshot() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let scene = Scene()
            scene.background = Color(0, 0.25, 0.5)

            let solid = NodeMaterial()
            solid.colorNode = ColorNode(0xff0000)
            let solidMesh = Mesh(BoxGeometry(1, 1, 1), solid)
            solidMesh.position.set(-0.9, 0, 0)
            solidMesh.rotation.y = 0.5
            solidMesh.rotation.x = 0.3

            let gradient = NodeMaterial()
            gradient.colorNode = UVNode().x.vec3(UVNode().y, 0.25)
            let gradientMesh = Mesh(BoxGeometry(1, 1, 1), gradient)
            gradientMesh.position.set(0.9, 0.2, -1.5)
            gradientMesh.scale.set(1.2, 1.2, 1.2)

            scene.add(solidMesh, gradientMesh)
            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 0, 6)
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            let bitmap = SnapshotBitmap(width: readback.width, height: readback.height, pixels: readback.pixels)
            let store = SnapshotStore.standard(file: #filePath)
            try store.verify(
                bitmap,
                named: "node-material-scene",
                module: "ThreeNodesTests",
                file: #filePath,
            )
        }
    }
    private enum NodeMaterialRenderTestsPrivateSupport {
        @MainActor
        static func makeNodeRenderer(width: Int = 128, height: Int = 128) throws -> MetalRenderer {
            _ = try #require(MTLCreateSystemDefaultDevice())
            return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
        }

        @MainActor
        static func makeOrthoCamera() -> OrthographicCamera {
            let camera = OrthographicCamera(-1, 1, 1, -1, 0.1, 100)
            camera.position.copy(Vector3(0, 0, 5))
            return camera
        }

        static func pixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
            let offset = (y * readback.width + x) * 4
            return Array(readback.pixels[offset..<(offset + 4)])
        }
    }

#endif
