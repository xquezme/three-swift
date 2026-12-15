import ThreeMacros

/// The value type stored by a keyframe track or a property mixer.
@ThreeCaseNames
public enum KeyframeValueType: String, Sendable, Hashable, CaseIterable {
    /// No value type is assigned.
    case unspecified = ""
    /// A scalar number.
    case number
    /// A boolean value.
    case bool
    /// A string value.
    case string
    /// A color value.
    case color
    /// A numeric vector.
    case vector
    /// A quaternion.
    case quaternion
}
