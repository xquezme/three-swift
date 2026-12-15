import ThreeMacros

/// The shape of the corner between two line segments.
@ThreeCaseNames
public enum LineJoin: String, Sendable, Hashable, CaseIterable {
    /// Round the corner.
    case round
    /// Bevel the corner.
    case bevel
    /// Extend the corner to a sharp point.
    case miter
}
