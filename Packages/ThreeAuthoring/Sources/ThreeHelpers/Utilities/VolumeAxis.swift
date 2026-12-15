import ThreeMacros

/// The axis of a volume slice.
@ThreeCaseNames
public enum VolumeAxis: String, Sendable, Hashable, CaseIterable {
    /// Use the X axis.
    case x
    /// Use the Y axis.
    case y
    /// Use the Z axis.
    case z
}
