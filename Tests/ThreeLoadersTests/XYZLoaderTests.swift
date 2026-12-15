import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
@_spi(ThreeSwiftInternal) import ThreeGeometries
import ThreeLoaders
@_spi(ThreeSwiftInternal) import ThreeMath

@MainActor
@Suite("XYZLoader")
struct XYZLoaderTests {
    @Test("Parses XYZ positions and skips comments")
    func parseXYZ() throws {
        let geometry = XYZLoader().parse(
            """
            # comment
            1 2 3
            4 5 6
            """
        )
        let position = try #require(geometry.getAttribute(.position, as: BufferAttribute.self))
        #expect(position.count == 2)
        #expect(position.toArray() == [1, 2, 3, 4, 5, 6])
        #expect(geometry.attributes[.color] == nil)
    }

    @Test("Parses XYZRGB colors from sRGB")
    func parseXYZRGB() throws {
        let geometry = XYZLoader().parse("1 2 3 255 0 0\n4 5 6 0 255 0\n")
        let position = try #require(geometry.getAttribute(.position, as: BufferAttribute.self))
        let color = try #require(geometry.getAttribute(.color, as: BufferAttribute.self))
        #expect(position.toArray() == [1, 2, 3, 4, 5, 6])
        #expect(color.count == 2)
        #expect(abs(color.getX(0) - 1) < 1e-5)
        #expect(abs(color.getY(0)) < 1e-5)
        #expect(abs(color.getX(1)) < 1e-5)
        #expect(abs(color.getY(1) - 1) < 1e-5)
    }
}
