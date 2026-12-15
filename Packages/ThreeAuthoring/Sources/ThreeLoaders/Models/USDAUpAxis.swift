import ThreeMacros

/// The up axis of a USD stage.
@ThreeCaseNames
public enum USDAUpAxis: String, Sendable, Hashable, CaseIterable {
    /// The Y axis points up.
    case y = "Y"
    /// The Z axis points up.
    case z = "Z"
}
