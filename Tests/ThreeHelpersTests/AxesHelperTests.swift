import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
@_spi(ThreeSwiftInternal) import ThreeMath
@_spi(ThreeSwiftInternal) import ThreeObjects

@MainActor
@Suite("AxesHelper")
struct AxesHelperTests {
    @Test("Extending")
    func extending() {
        let object = AxesHelper()
        let base: LineSegments = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = AxesHelper()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = AxesHelper()
        #expect(object.type == "AxesHelper")
    }

    @Test("isAxesHelper")
    func isAxesHelper() {
        let object = AxesHelper()
        #expect(object.isAxesHelper)
    }

    @Test("dispose")
    func dispose() {
        let object = AxesHelper()
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let helper = AxesHelper()
        #expect(TestSupportSupport.geometryAttributeValues(helper.geometry, "position").count == 18)
        #expect(TestSupportSupport.geometryAttributeValues(helper.geometry, "color").count == 18)
        #expect(
            TestSupportSupport.geometryAttributeValues(helper.geometry, "position") == [
                0, 0, 0, 1, 0, 0,
                0, 0, 0, 0, 1, 0,
                0, 0, 0, 0, 0, 1,
            ]
        )
        TestSupportSupport.expectAttributeClose(
            TestSupportSupport.geometryAttributeValues(helper.geometry, "color"),
            [
                1, 0, 0, 1, 0.6, 0,
                0, 1, 0, 0.6, 1, 0,
                0, 0, 1, 0, 0.6, 1,
            ],
        )
        if let material = helper.material as? LineBasicMaterial {
            #expect(material.vertexColors)
            #expect(!material.toneMapped)
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
    }

    @Test("size")
    func size() {
        let helper = AxesHelper(5)
        #expect(
            TestSupportSupport.geometryAttributeValues(helper.geometry, "position") == [
                0, 0, 0, 5, 0, 0,
                0, 0, 0, 0, 5, 0,
                0, 0, 0, 0, 0, 5,
            ]
        )
    }

    @Test("setColors")
    func setColors() {
        let helper = AxesHelper()
        let result = helper.setColors(0xff0000, 0x00ff00, 0x0000ff)
        #expect(result === helper)
        let colors = TestSupportSupport.geometryAttributeValues(helper.geometry, "color")
        let expected = [
            Color(0xff0000), Color(0xff0000),
            Color(0x00ff00), Color(0x00ff00),
            Color(0x0000ff), Color(0x0000ff),
        ].flatMap { $0.toArray() }
        TestSupportSupport.expectAttributeClose(colors, expected)
    }
}
