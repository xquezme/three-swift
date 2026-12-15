import Foundation
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeNodes

@MainActor
@Suite("WoodNodeMaterial")
struct WoodNodeMaterialTests {
    @Test("Returns presets for every genus and finish")
    func presets() {
        #expect(WoodGenuses.count == 10)
        #expect(Finishes == ["raw", "matte", "semigloss", "gloss"])
        let raw = WoodPreset("teak", "raw")
        #expect(raw.genus == "teak")
        #expect(raw.finish == "raw")
        #expect(raw.clearcoat == 0)
        #expect(raw.clearcoatRoughness == 0)
        #expect(raw.clearcoatDarken == 1)
        let gloss = WoodPreset("walnut", "gloss")
        #expect(gloss.clearcoat == 1)
        #expect(gloss.clearcoatRoughness == 0.1)
        #expect(gloss.clearcoatDarken == 0.2)
        #expect(abs(gloss.ringThickness - 1.0 / 32.0) < 1e-6)
        #expect(gloss.transformationMatrix.elements == raw.transformationMatrix.elements)
        let unknown = WoodPreset("unknown", "unknown")
        #expect(unknown.genus == "unknown")
        #expect(unknown.clearcoat == 0)
    }

    @Test("Builds wood node material shader program")
    func material() throws {
        let material = WoodNodeMaterial.fromPreset("cherry", "semigloss")
        #expect(material.isWoodNodeMaterial)
        #expect(material.type == "WoodNodeMaterial")
        #expect(material.genus == "cherry")
        #expect(material.finish == "semigloss")
        #expect(material.clearcoat == 1)
        #expect(material.colorNode != nil)
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.source.contains("woodColor_"))
        let defaultMaterial = WoodNodeMaterial()
        #expect(defaultMaterial.genus == "teak")
        #expect(defaultMaterial.finish == "raw")
    }
}
