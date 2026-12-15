import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
import ThreePostprocessing
import ThreeTextures

@MainActor
@Suite("SAOShader")
struct SAOShaderTests {
    @Test("Defines uniforms and shader defaults")
    func defaults() {
        let shader = SAOShader()
        #expect(shader.name == "SAOShader")
        #expect(shader.defines["NUM_SAMPLES"] == "7")
        #expect(shader.defines["NUM_RINGS"] == "4")
        #expect(shader.defines["DIFFUSE_TEXTURE"] == "0")
        #expect(shader.defines["PERSPECTIVE_CAMERA"] == "1")
        let expectedKeys = [
            "tDepth", "tDiffuse", "tNormal", "size", "cameraNear", "cameraFar",
            "cameraProjectionMatrix", "cameraInverseProjectionMatrix", "scale",
            "intensity", "bias", "minResolution", "kernelRadius", "randomSeed",
        ]
        for key in expectedKeys {
            #expect(shader.uniforms[key] != nil)
        }
        #expect((shader.uniforms["size"]?.value as? Vector2)?.x == 512)
        #expect((shader.uniforms["cameraNear"]?.value as? Float) == 1)
        #expect((shader.uniforms["cameraFar"]?.value as? Float) == 100)
        #expect((shader.uniforms["intensity"]?.value as? Float) == 0.1)
        #expect((shader.uniforms["bias"]?.value as? Float) == 0.5)
        #expect((shader.uniforms["kernelRadius"]?.value as? Float) == 100)
        #expect(shader.vertexShader.contains("vUv = uv;"))
        #expect(shader.fragmentShader.contains("#include <common>"))
        #expect(shader.fragmentShader.contains("#include <packing>"))
        #expect(shader.fragmentShader.contains("getAmbientOcclusion"))
    }

    @Test("Wraps the shader definition for ShaderPass")
    func shaderPassWrapping() {
        let pass = ShaderPass(shader: SAOShader().shader)
        #expect(pass.material.defines["NUM_SAMPLES"] == "7")
        #expect(ShaderPass.Shader.sao.name == "SAOShader")
    }
}
