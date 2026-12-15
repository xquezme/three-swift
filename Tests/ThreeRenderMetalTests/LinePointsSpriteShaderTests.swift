#if canImport(Metal)
import Metal
import Testing
@testable import ThreeRenderMetal

@MainActor
@Suite("LinePointsSpriteShaders")
struct LinePointsSpriteShaderTests {
    private func compile(_ source: String, device: any MTLDevice) throws -> any MTLLibrary {
        try device.makeLibrary(source: source, options: nil)
    }

    @Test("Registry provides line, points, and sprite chunk names")
    func registryProvidesObjectChunks() {
        let required = [
            "pointsUniforms",
            "spriteUniforms",
            "map_particle_pars_fragment",
            "map_particle_fragment",
        ]
        for name in required {
            #expect(ShaderChunks.chunks[name] != nil, "missing chunk \(name)")
        }
    }

    @Test("LineBasicShader exposes its function names and compiles")
    @MainActor
    func lineBasicShaderCompiles() throws {
        let device = try #require(MTLCreateSystemDefaultDevice())
        let shader = LineBasicShader.shader
        #expect(shader.vertexFunction == "linebasic_vert")
        #expect(shader.fragmentFunction == "linebasic_frag")
        #expect(shader.vertex.contains("#include <three:project_vertex>"))
        #expect(shader.fragment.contains("#include <three:alphatest_fragment>"))
        let source = try LineBasicShader.make()
        #expect(!source.contains("<three:"))
        #expect(source.contains("struct ThreeBasicUniforms"))
        #expect(!source.contains("texture2d<float> map [[texture(0)]]"))
        let library = try compile(source, device: device)
        #expect(library.makeFunction(name: shader.vertexFunction) != nil)
        #expect(library.makeFunction(name: shader.fragmentFunction) != nil)
    }

    @Test("LineBasicShader feature variants compile with Metal")
    @MainActor
    func lineBasicFeatureVariantsCompile() throws {
        let device = try #require(MTLCreateSystemDefaultDevice())
        let variants: [(String, [String: String])] = [
            ("color", ["USE_COLOR": ""]),
            ("color alpha", ["USE_COLOR_ALPHA": ""]),
            ("map", ["USE_MAP": ""]),
            ("alphatest", ["USE_ALPHATEST": ""]),
            ("fog", ["USE_FOG": ""]),
            ("fog exp2", ["USE_FOG": "", "FOG_EXP2": ""]),
            ("tone mapping", ["TONE_MAPPING": "", "TONE_MAPPING_ACES": ""]),
            ("srgb", ["SRGB_TRANSFER": ""]),
        ]
        for (label, defines) in variants {
            let source = try LineBasicShader.make(defines: defines)
            if defines["USE_MAP"] != nil {
                #expect(source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
                #expect(source.contains("sampler mapSampler [[sampler(0)]]"), "\(label)")
            } else {
                #expect(!source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
            }
            let library = try compile(source, device: device)
            #expect(
                library.makeFunction(name: LineBasicShader.shader.vertexFunction) != nil,
                "\(label): vertex"
            )
            #expect(
                library.makeFunction(name: LineBasicShader.shader.fragmentFunction) != nil,
                "\(label): fragment"
            )
        }
    }

    @Test("PointsShader emits point size and point coordinate inputs")
    @MainActor
    func pointsShaderCompiles() throws {
        let device = try #require(MTLCreateSystemDefaultDevice())
        let shader = PointsShader.shader
        #expect(shader.vertexFunction == "points_vert")
        #expect(shader.fragmentFunction == "points_frag")
        #expect(shader.vertex.contains("[[point_size]]"))
        #expect(shader.fragment.contains("[[point_coord]]"))
        let source = try PointsShader.make()
        #expect(!source.contains("<three:"))
        #expect(source.contains("struct ThreePointsUniforms"))
        #expect(!source.contains("texture2d<float> map [[texture(0)]]"))
        let library = try compile(source, device: device)
        #expect(library.makeFunction(name: shader.vertexFunction) != nil)
        #expect(library.makeFunction(name: shader.fragmentFunction) != nil)
    }

    @Test("PointsShader feature variants compile with Metal")
    @MainActor
    func pointsFeatureVariantsCompile() throws {
        let device = try #require(MTLCreateSystemDefaultDevice())
        let variants: [(String, [String: String])] = [
            ("color", ["USE_COLOR": ""]),
            ("color alpha", ["USE_COLOR_ALPHA": ""]),
            ("map", ["USE_MAP": ""]),
            ("map with color", ["USE_MAP": "", "USE_COLOR": ""]),
            ("size attenuation", ["USE_SIZEATTENUATION": ""]),
            ("alphatest", ["USE_ALPHATEST": ""]),
            ("fog", ["USE_FOG": ""]),
            ("fog exp2", ["USE_FOG": "", "FOG_EXP2": ""]),
            ("tone mapping", ["TONE_MAPPING": "", "TONE_MAPPING_REINHARD": ""]),
            ("srgb", ["SRGB_TRANSFER": ""]),
        ]
        for (label, defines) in variants {
            let source = try PointsShader.make(defines: defines)
            if defines["USE_MAP"] != nil {
                #expect(source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
            } else {
                #expect(!source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
            }
            let library = try compile(source, device: device)
            #expect(
                library.makeFunction(name: PointsShader.shader.vertexFunction) != nil,
                "\(label): vertex"
            )
            #expect(
                library.makeFunction(name: PointsShader.shader.fragmentFunction) != nil,
                "\(label): fragment"
            )
        }
    }

    @Test("SpriteShader generates its quad from vertex_id and compiles")
    @MainActor
    func spriteShaderCompiles() throws {
        let device = try #require(MTLCreateSystemDefaultDevice())
        let shader = SpriteShader.shader
        #expect(shader.vertexFunction == "sprite_vert")
        #expect(shader.fragmentFunction == "sprite_frag")
        #expect(shader.vertex.contains("[[vertex_id]]"))
        #expect(shader.vertex.contains("uniforms.modelMatrix"))
        #expect(shader.vertex.contains("uniforms.center"))
        #expect(shader.vertex.contains("uniforms.rotation"))
        let source = try SpriteShader.make()
        #expect(!source.contains("<three:"))
        #expect(source.contains("struct ThreeSpriteUniforms"))
        #expect(!source.contains("texture2d<float> map [[texture(0)]]"))
        let library = try compile(source, device: device)
        #expect(library.makeFunction(name: shader.vertexFunction) != nil)
        #expect(library.makeFunction(name: shader.fragmentFunction) != nil)
    }

    @Test("SpriteShader feature variants compile with Metal")
    @MainActor
    func spriteFeatureVariantsCompile() throws {
        let device = try #require(MTLCreateSystemDefaultDevice())
        let variants: [(String, [String: String])] = [
            ("map", ["USE_MAP": ""]),
            ("size attenuation", ["USE_SIZEATTENUATION": ""]),
            ("map and size attenuation", ["USE_MAP": "", "USE_SIZEATTENUATION": ""]),
            ("alphatest", ["USE_ALPHATEST": ""]),
            ("fog", ["USE_FOG": ""]),
            ("fog exp2", ["USE_FOG": "", "FOG_EXP2": ""]),
            ("tone mapping", ["TONE_MAPPING": "", "TONE_MAPPING_ACES": ""]),
            ("srgb", ["SRGB_TRANSFER": ""]),
        ]
        for (label, defines) in variants {
            let source = try SpriteShader.make(defines: defines)
            if defines["USE_MAP"] != nil {
                #expect(source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
            } else {
                #expect(!source.contains("texture2d<float> map [[texture(0)]]"), "\(label)")
            }
            let library = try compile(source, device: device)
            #expect(
                library.makeFunction(name: SpriteShader.shader.vertexFunction) != nil,
                "\(label): vertex"
            )
            #expect(
                library.makeFunction(name: SpriteShader.shader.fragmentFunction) != nil,
                "\(label): fragment"
            )
        }
    }

    @Test("Points uniform mirror matches the MSL layout")
    func pointsUniformLayout() {
        typealias Uniforms = ThreePointsUniforms
        #expect(MemoryLayout<Uniforms>.size == 240)
        #expect(MemoryLayout<Uniforms>.stride == 240)
        #expect(MemoryLayout<Uniforms>.alignment == 16)
        let offsets: [(String, PartialKeyPath<Uniforms>, Int)] = [
            ("modelViewMatrix", \Uniforms.modelViewMatrix, 0),
            ("projectionMatrix", \Uniforms.projectionMatrix, 64),
            ("mapTransform", \Uniforms.mapTransform, 128),
            ("color", \Uniforms.color, 176),
            ("fogColor", \Uniforms.fogColor, 192),
            ("opacity", \Uniforms.opacity, 208),
            ("alphaTest", \Uniforms.alphaTest, 212),
            ("size", \Uniforms.size, 216),
            ("scale", \Uniforms.scale, 220),
            ("fogNear", \Uniforms.fogNear, 224),
            ("fogFar", \Uniforms.fogFar, 228),
            ("fogDensity", \Uniforms.fogDensity, 232),
            ("toneMappingExposure", \Uniforms.toneMappingExposure, 236),
        ]
        for (name, keyPath, expected) in offsets {
            let offset = MemoryLayout<Uniforms>.offset(of: keyPath)
            #expect(offset == expected, "\(name): \(String(describing: offset))")
        }
    }

    @Test("Sprite uniform mirror matches the MSL layout")
    func spriteUniformLayout() {
        typealias Uniforms = ThreeSpriteUniforms
        #expect(MemoryLayout<Uniforms>.size == 308)
        #expect(MemoryLayout<Uniforms>.stride == 320)
        #expect(MemoryLayout<Uniforms>.alignment == 16)
        let offsets: [(String, PartialKeyPath<Uniforms>, Int)] = [
            ("modelViewMatrix", \Uniforms.modelViewMatrix, 0),
            ("modelMatrix", \Uniforms.modelMatrix, 64),
            ("projectionMatrix", \Uniforms.projectionMatrix, 128),
            ("mapTransform", \Uniforms.mapTransform, 192),
            ("color", \Uniforms.color, 240),
            ("fogColor", \Uniforms.fogColor, 256),
            ("center", \Uniforms.center, 272),
            ("rotation", \Uniforms.rotation, 280),
            ("opacity", \Uniforms.opacity, 284),
            ("alphaTest", \Uniforms.alphaTest, 288),
            ("fogNear", \Uniforms.fogNear, 292),
            ("fogFar", \Uniforms.fogFar, 296),
            ("fogDensity", \Uniforms.fogDensity, 300),
            ("toneMappingExposure", \Uniforms.toneMappingExposure, 304),
        ]
        for (name, keyPath, expected) in offsets {
            let offset = MemoryLayout<Uniforms>.offset(of: keyPath)
            #expect(offset == expected, "\(name): \(String(describing: offset))")
        }
    }
}
#endif
