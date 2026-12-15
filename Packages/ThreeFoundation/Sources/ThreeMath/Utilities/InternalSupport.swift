import CoreGraphics
import Foundation

struct ComponentIndexError: Error, CustomStringConvertible, Sendable {
    let typeName: String
    let index: Int

    var description: String {
        "THREE.\(typeName): index is out of range: \(index)"
    }
}

extension Array where Element == Float {
    @_spi(ThreeSwiftInternal) public mutating func ensureSize(_ count: Int) {
        if self.count < count {
            append(contentsOf: Array(repeating: 0, count: count - self.count))
        }
    }
}

extension Float {
    func jsRound() -> Float {
        (self + 0.5).rounded(.down)
    }
}
