/// One parsed atom from a PDB file.
public struct PDBAtom: Sendable, Equatable {
    /// The atom X coordinate.
    public var x: Float
    /// The atom Y coordinate.
    public var y: Float
    /// The atom Z coordinate.
    public var z: Float
    /// The CPK color channels in the 0...255 range.
    public var color: [Int]
    /// The element name.
    public var element: String

    /// Creates an atom record.
    public init(x: Float, y: Float, z: Float, color: [Int], element: String) {
        self.x = x
        self.y = y
        self.z = z
        self.color = color
        self.element = element
    }
}
