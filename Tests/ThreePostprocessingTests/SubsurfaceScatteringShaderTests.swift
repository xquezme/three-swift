import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreePostprocessing

@MainActor
@Suite("SubsurfaceScatteringShader")
struct SubsurfaceScatteringShaderTests {
    @Test("Defines Phong subsurface scattering shader")
    func defaults() {
        let shader = SubsurfaceScatteringShader()
        #expect(shader.name == "SubsurfaceScatteringShader")
        #expect(shader.vertexShader.hasPrefix("#define USE_UV"))
        #expect(shader.fragmentShader.contains("#define USE_UV"))
        #expect(shader.fragmentShader.contains("#define SUBSURFACE"))
        #expect(shader.fragmentShader.contains("RE_Direct_Scattering"))
        #expect(shader.uniforms["thicknessMap"] != nil)
        #expect(shader.uniforms["thicknessColor"] != nil)
        #expect((shader.uniforms["thicknessDistortion"]?.value as? Float) == 0.1)
        #expect((shader.uniforms["thicknessAmbient"]?.value as? Float) == 0)
        #expect((shader.uniforms["thicknessAttenuation"]?.value as? Float) == 0.1)
        #expect((shader.uniforms["thicknessPower"]?.value as? Float) == 2)
        #expect((shader.uniforms["thicknessScale"]?.value as? Float) == 10)
        #expect(shader.uniforms["diffuse"] != nil)
        #expect(shader.shader.name == "SubsurfaceScatteringShader")
    }
}
