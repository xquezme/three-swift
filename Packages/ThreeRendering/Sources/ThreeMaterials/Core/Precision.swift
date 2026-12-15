/// The shader precision override for a material.
///
/// ```js
/// material.precision = 'highp';
/// ```
///
/// ```swift
/// material.precision = .highp
/// ```
public enum Precision: String, Sendable, Hashable, ExpressibleByStringLiteral {
    case highp = "highp"
    case mediump = "mediump"
    case lowp = "lowp"

    /// Creates a value from a string literal.
    public init(stringLiteral value: String) {
        switch value {
        case "highp": self = .highp
        case "mediump": self = .mediump
        case "lowp": self = .lowp
        default: preconditionFailure("Unknown precision: \(value)")
        }
    }
}
