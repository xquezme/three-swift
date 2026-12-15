import ThreeMacros

/// The shape of the end of a line.
@ThreeCaseNames
public enum LineCap: String, Sendable, Hashable, CaseIterable {
    /// End the line at the final point.
    case butt
    /// Add a semicircle to the end of the line.
    case round
    /// Add a square to the end of the line.
    case square
}
