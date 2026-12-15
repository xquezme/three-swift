import Testing
@_spi(ThreeSwiftInternal) import ThreeCore
import ThreeLoaders

@MainActor
@Suite("PDBLoader")
struct PDBLoaderTests {
    @Test("Parses atoms, elements, colors, and bonds")
    func parse() throws {
        let text = """
            HETATM    1  C1  MOL     1       1.000   2.000   3.000  1.00  0.00           C
            HETATM    2  O1  MOL     1       4.000   5.000   6.000  1.00  0.00           O
            CONECT    1    2
            """
        let result = PDBLoader().parse(text)
        #expect(result.atoms.count == 2)
        let positions = (try #require(result.geometryAtoms.getAttribute(.position, as: BufferAttribute.self)))
            .toArray()
        #expect(positions == [1, 2, 3, 4, 5, 6])
        let colors = (try #require(result.geometryAtoms.getAttribute(.color, as: BufferAttribute.self))).toArray()
        #expect(colors.count == 6)
        let bonds = (try #require(result.geometryBonds.getAttribute(.position, as: BufferAttribute.self))).toArray()
        #expect(bonds == [1, 2, 3, 4, 5, 6])
        #expect(result.atoms[0].element == "C")
        #expect(result.atoms[1].element == "O")
    }

    @Test("Falls back to the atom name when element data is absent")
    func fallbackElement() {
        let text = "ATOM      1  N   MOL     1       0.000   0.000   0.000  1.00  0.00            "
        let result = PDBLoader().parse(text)
        #expect(result.atoms[0].element == "N")
    }
}
