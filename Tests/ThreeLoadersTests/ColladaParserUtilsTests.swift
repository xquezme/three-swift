import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("ColladaParserUtils")
struct ColladaParserUtilsTests {
    @Test("Parses strings and identifiers")
    func strings() {
        #expect(("").parseStrings() == [])
        #expect(("  a b\n c  ").parseStrings() == ["a", "b", "c"])
        #expect(("#geometry-0").parseId() == "geometry-0")
        #expect(("+material").parseId() == "material")
        #expect(("").parseId() == "")
        #expect((" 1.5 -2.25 3 ").parseFloats() == [1.5, -2.25, 3])
        #expect(("").parseFloats() == [])
        #expect((" 1 2 3 ").parseInts() == [1, 2, 3])
        #expect(("4.9 7").parseInts() == [4, 7])
        #expect(("").parseInts() == [])
    }

    @Test("Returns matching direct child XML nodes")
    func elements() throws {
        let document = try XMLDocument(
            xmlString:
                "<collada><library_geometries id=\"g\"><geometry/></library_geometries><library_geometries/><library_visual_scenes/></collada>"
        )
        let root = try #require(document.rootElement())
        let geometries = root.getElementsByTagName("library_geometries")
        #expect(geometries.count == 2)
        #expect(root.getElementsByTagName("missing").isEmpty)
        let geometry = root.getElementsByTagName("geometry")
        #expect(geometry.isEmpty)
    }
}
