import Foundation

extension Collection where Element: BinaryFloatingPoint {
    /// Returns the smallest value in the collection, or positive infinity when empty.
    public func arrayMin() -> Element {
        guard let first else { return .infinity }
        var minimum = first
        for value in dropFirst() where value < minimum {
            minimum = value
        }
        return minimum
    }

    /// Returns the largest value in the collection, or negative infinity when empty.
    public func arrayMax() -> Element {
        guard let first else { return -.infinity }
        var maximum = first
        for value in dropFirst() where value > maximum {
            maximum = value
        }
        return maximum
    }
}
