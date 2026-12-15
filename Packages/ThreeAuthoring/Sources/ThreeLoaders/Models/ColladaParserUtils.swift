import CoreGraphics
import Foundation

extension XMLNode {
    /// Returns the direct child nodes of `xml` matching the given node name.
    ///
    /// Non-recursive, mirroring the Collada add-on helper.
    ///
    /// ```js
    /// const nodes = getElementsByTagName( xml, 'geometry' );
    /// ```
    ///
    /// ```swift
    /// let nodes = (xml).getElementsByTagName("geometry")
    /// ```
    public func getElementsByTagName(_ name: String) -> [XMLNode] {
        (self.children ?? []).filter { $0.name == name }
    }
}

extension String {
    /// Splits whitespace-separated text into strings.
    ///
    /// ```js
    /// const values = parseStrings( text );
    /// ```
    ///
    /// ```swift
    /// let values = (text).parseStrings()
    /// ```
    public func parseStrings() -> [String] {
        if self.isEmpty { return [] }
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
            .split(whereSeparator: { $0.isWhitespace })
            .map(String.init)
    }
}

extension String {
    /// Removes the leading prefix character from an identifier reference.
    ///
    /// ```js
    /// const id = parseId( '#geometry-0' );
    /// ```
    ///
    /// ```swift
    /// let id = ("#geometry-0").parseId()
    /// ```
    public func parseId() -> String {
        if self.isEmpty { return "" }
        return String(self.dropFirst())
    }
}

extension String {
    /// Splits whitespace-separated text into floating-point values.
    ///
    /// ```js
    /// const values = parseFloats( text );
    /// ```
    ///
    /// ```swift
    /// let values = (text).parseFloats()
    /// ```
    public func parseFloats() -> [Float] {
        if self.isEmpty { return [] }
        return (self).parseStrings().map { Float($0) ?? 0 }
    }
}

extension String {
    /// Splits whitespace-separated text into integer values.
    ///
    /// ```js
    /// const values = parseInts( text );
    /// ```
    ///
    /// ```swift
    /// let values = (text).parseInts()
    /// ```
    public func parseInts() -> [Int] {
        if self.isEmpty { return [] }
        return (self).parseStrings().map { token in
            if let value = Int(token) { return value }
            if let value = Double(token), value.isFinite { return Int(value) }
            return 0
        }
    }
}
