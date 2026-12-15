#if canImport(Metal)
import simd
import Testing
import ThreeMath
import ThreeObjects
@testable import ThreeRenderMetal

@Suite("LightingUniforms")
struct LightingUniformsTests {
    @Test("Lighting uniform mirror matches the MSL layout")
    func lightingUniformLayout() {
        typealias Uniforms = ThreeLightingUniforms
        #expect(MemoryLayout<Uniforms>.size == 736)
        #expect(MemoryLayout<Uniforms>.stride == 736)
        #expect(MemoryLayout<Uniforms>.alignment == 16)
        #expect(MemoryLayout<ThreeDirectionalLightUniform>.stride == 32)
        #expect(MemoryLayout<ThreePointLightUniform>.stride == 32)
        #expect(MemoryLayout<ThreeSpotLightUniform>.stride == 64)
        #expect(MemoryLayout<ThreeHemisphereLightUniform>.stride == 48)
        let offsets: [(String, PartialKeyPath<Uniforms>, Int)] = [
            ("ambient", \Uniforms.ambient, 0),
            ("counts", \Uniforms.counts, 16),
            ("directionalLights", \Uniforms.directionalLights, 32),
            ("pointLights", \Uniforms.pointLights, 160),
            ("spotLights", \Uniforms.spotLights, 288),
            ("hemisphereLights", \Uniforms.hemisphereLights, 544),
        ]
        for (name, keyPath, expected) in offsets {
            let offset = MemoryLayout<Uniforms>.offset(of: keyPath)
            #expect(offset == expected, "\(name): \(String(describing: offset))")
        }

        var uniforms = Uniforms()
        uniforms.ambient = SIMD4<Float>(1, 2, 3, 4)
        var directional = [ThreeDirectionalLightUniform()]
        directional[0].direction = SIMD4<Float>(0, 1, 0, 0)
        directional[0].color = SIMD4<Float>(5, 6, 7, 0)
        uniforms.setDirectional(directional)
        let bytes = withUnsafeBytes(of: &uniforms) { Array($0) }
        func float(at byteOffset: Int) -> Float {
            let range = byteOffset..<(byteOffset + 4)
            let raw = bytes[range].reversed().reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
            return Float(bitPattern: raw)
        }
        #expect(float(at: 0) == 1)
        #expect(float(at: 12) == 4)
        #expect(float(at: 32) == 0)
        #expect(float(at: 36) == 1)
        #expect(float(at: 48) == 5)
        #expect(float(at: 56) == 7)
    }

    @Test("Lit uniform mirror matches the MSL layout")
    func litUniformLayout() {
        typealias Uniforms = ThreeLitUniforms
        #expect(MemoryLayout<Uniforms>.size == 560)
        #expect(MemoryLayout<Uniforms>.stride == 560)
        #expect(MemoryLayout<Uniforms>.alignment == 16)
        let offsets: [(String, PartialKeyPath<Uniforms>, Int)] = [
            ("modelViewMatrix", \Uniforms.modelViewMatrix, 0),
            ("projectionMatrix", \Uniforms.projectionMatrix, 64),
            ("normalMatrix", \Uniforms.normalMatrix, 128),
            ("mapTransform", \Uniforms.mapTransform, 176),
            ("emissiveMapTransform", \Uniforms.emissiveMapTransform, 224),
            ("roughnessMapTransform", \Uniforms.roughnessMapTransform, 272),
            ("metalnessMapTransform", \Uniforms.metalnessMapTransform, 320),
            ("color", \Uniforms.color, 368),
            ("emissive", \Uniforms.emissive, 384),
            ("specular", \Uniforms.specular, 400),
            ("material", \Uniforms.material, 416),
            ("fogColor", \Uniforms.fogColor, 432),
            ("cameraPosition", \Uniforms.cameraPosition, 448),
            ("opacity", \Uniforms.opacity, 464),
            ("alphaTest", \Uniforms.alphaTest, 468),
            ("fogNear", \Uniforms.fogNear, 472),
            ("fogFar", \Uniforms.fogFar, 476),
            ("fogDensity", \Uniforms.fogDensity, 480),
            ("toneMappingExposure", \Uniforms.toneMappingExposure, 484),
            ("modelMatrix", \Uniforms.modelMatrix, 496),
        ]
        for (name, keyPath, expected) in offsets {
            let offset = MemoryLayout<Uniforms>.offset(of: keyPath)
            #expect(offset == expected, "\(name): \(String(describing: offset))")
        }
    }
}

@MainActor
@Suite("LightCollector")
struct LightCollectorTests {
    private func makeCamera(distance: Float = 5) -> PerspectiveCamera {
        let camera = PerspectiveCamera(45, 1, 0.1, 100)
        camera.position.set(0, 0, distance)
        camera.updateMatrixWorld()
        return camera
    }

    @Test("Collects visible lights into fixed slots")
    func collectsLights() throws {
        let scene = Scene()
        let ambient = AmbientLight(Color(0.25, 0.5, 0.75), 2)
        let hemisphere = HemisphereLight(Color(1, 0, 0), Color(0, 0, 1), 0.5)
        let directional = DirectionalLight(Color(1, 1, 1), 0.5)
        directional.position.set(0, 2, 0)
        let point = PointLight(Color(0, 1, 0), 3, 10, 1.5)
        point.position.set(1, 0, 0)
        let spot = SpotLight(Color(0, 0, 1), 4, 20, 0.5, 0.25, 2)
        spot.position.set(0, 0, 2)
        spot.target.position.set(0, 0, 0)
        scene.add(ambient, hemisphere, directional, point, spot)

        let hidden = PointLight(Color(1, 0, 0), 10)
        hidden.visible = false
        scene.add(hidden)
        let probe = LightProbe()
        let rect = RectAreaLight(Color(1, 0, 0), 10, 4, 4)
        scene.add(probe, rect)

        let collected = LightCollector.collect(scene: scene, camera: makeCamera())
        #expect(collected.directionalCount == 1)
        #expect(collected.pointCount == 1)
        #expect(collected.spotCount == 1)
        #expect(collected.hemisphereCount == 1)
        #expect(collected.defines["NUM_DIR_LIGHTS"] == "1")
        #expect(collected.defines["NUM_POINT_LIGHTS"] == "1")
        #expect(collected.defines["NUM_SPOT_LIGHTS"] == "1")
        #expect(collected.defines["NUM_HEMI_LIGHTS"] == "1")
        #expect(collected.uniforms.ambient.x == 0.5)
        #expect(collected.uniforms.ambient.y == 1.0)
        #expect(collected.uniforms.ambient.z == 1.5)

        let dir = collected.uniforms.directionalLights.0
        #expect(abs(dir.direction.x) < 1e-5)
        #expect(abs(dir.direction.y - 1) < 1e-5)
        #expect(abs(dir.direction.z) < 1e-5)
        #expect(dir.color.x == 0.5)
        #expect(dir.color.y == 0.5)
        #expect(dir.color.z == 0.5)

        let pointLight = collected.uniforms.pointLights.0
        #expect(abs(pointLight.positionDistance.x - 1) < 1e-5)
        #expect(abs(pointLight.positionDistance.z + 5) < 1e-5)
        #expect(pointLight.positionDistance.w == 10)
        #expect(pointLight.colorDecay.y == 3)
        #expect(pointLight.colorDecay.w == 1.5)

        let spotLight = collected.uniforms.spotLights.0
        #expect(abs(spotLight.directionConeCos.z - 1) < 1e-5)
        #expect(abs(spotLight.directionConeCos.w - cos(0.5)) < 1e-5)
        #expect(abs(spotLight.penumbraCos.x - cos(0.5 * 0.75)) < 1e-5)
        #expect(spotLight.positionDistance.w == 20)
        #expect(spotLight.colorDecay.w == 2)

        let hemi = collected.uniforms.hemisphereLights.0
        #expect(abs(hemi.direction.y - 1) < 1e-5)
        #expect(hemi.skyColor.x == 0.5)
        #expect(hemi.groundColor.z == 0.5)
    }

    @Test("Light counts clamp to the fixed maximum")
    func clampsCounts() {
        let scene = Scene()
        for _ in 0..<7 {
            let light = PointLight(Color(1, 1, 1), 1)
            scene.add(light)
        }
        let collected = LightCollector.collect(scene: scene, camera: makeCamera())
        #expect(collected.pointCount == LightLimits.point)
        #expect(collected.uniforms.counts.y == UInt32(LightLimits.point))
    }
}
#endif
