import CoreGraphics

extension Float {
    /// Parses a decimal or exponent string as a Float value.
    @_spi(ThreeSwiftInternal) public init?<S: StringProtocol>(_ text: S) {
        guard let value = Double(text) else { return nil }
        self.init(value)
    }

    /// Creates a value from an IEEE-754 single-precision bit pattern.
    @_spi(ThreeSwiftInternal) public init<Bits: BinaryInteger>(floatBits: Bits) {
        self.init(Float(bitPattern: UInt32(truncatingIfNeeded: floatBits)))
    }

    /// The IEEE-754 single-precision bit pattern of this value.
    @_spi(ThreeSwiftInternal) public var floatBitPattern: UInt32 {
        Float(self).bitPattern
    }
}
