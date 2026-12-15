import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreePostprocessing

@MainActor
@Suite("BokehDepthShader")
struct BokehDepthShaderTests {
    @Test("Exposes depth uniforms and shader source")
    func defaults() {
        let shader = BokehDepthShader()
        #expect(shader.name == "BokehDepthShader")
        #expect(shader.uniforms.count == 2)
        #expect(shader.uniforms["mNear"]?.value as? Float == 1)
        #expect(shader.uniforms["mFar"]?.value as? Float == 1000)
        #expect(shader.vertexShader.contains("vViewZDepth"))
        #expect(shader.fragmentShader.contains("smoothstep"))
        #expect(shader.shader.name == "BokehDepthShader")
        #expect(BokehDepthShader(uniforms: ["mNear": Uniform(Float(2))]).uniforms.count == 1)
    }
}
