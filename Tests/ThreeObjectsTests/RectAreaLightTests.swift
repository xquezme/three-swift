import CoreGraphics
import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

@MainActor
@Suite("RectAreaLight")
struct RectAreaLightTests {
    private func makeLights() -> [RectAreaLight] {
        [
            RectAreaLight(0xaaaaaa),
            RectAreaLight(0xaaaaaa, 0.5),
            RectAreaLight(0xaaaaaa, 0.5, 100),
            RectAreaLight(0xaaaaaa, 0.5, 100, 50),
        ]
    }

    @Test("Extending")
    func extending() {
        let object = RectAreaLight()
        let base: Light = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = RectAreaLight()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = RectAreaLight()
        #expect(object.type == "RectAreaLight")
    }

    @Test("power")
    func power() {
        let a = RectAreaLight(0xaaaaaa, 1, 10, 5)
        a.intensity = 100
        TestSupportSupport.expectClose(a.power, 100 * 10 * 5 * Float.pi)
        a.intensity = 40
        TestSupportSupport.expectClose(a.power, 40 * 10 * 5 * Float.pi)
        a.power = 100
        TestSupportSupport.expectClose(a.intensity, 100 / (10 * 5 * Float.pi))
    }

    @Test("defaults")
    func defaults() {
        let light = RectAreaLight()
        #expect(light.width == 10)
        #expect(light.height == 10)
        #expect(light.width == 10)
    }

    @Test("isRectAreaLight")
    func isRectAreaLight() {
        let object = RectAreaLight()
        #expect(object.isRectAreaLight)
    }

    @Test("copy")
    func copy() {
        let source = RectAreaLight(0xaaaaaa, 2, 30, 20)
        let copy = source.clone()
        #expect(copy.width == 30)
        #expect(copy.height == 20)
        #expect(copy.color == source.color)
        #expect(copy.intensity == source.intensity)
    }

    @Test("Standard light tests")
    func standardLightTests() {
        for light in makeLights() {
            LightTestSupportSupport.expectStandardLightTests(light) { RectAreaLight($0, 1, 10, 10) }
        }
    }
}
