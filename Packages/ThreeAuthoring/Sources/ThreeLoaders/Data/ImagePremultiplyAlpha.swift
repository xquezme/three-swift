import ThreeMacros

/// The alpha premultiplication mode of an image bitmap.
@ThreeCaseNames
public enum ImagePremultiplyAlpha: String, Sendable, Hashable, CaseIterable {
    /// Keep the decoded alpha values.
    case none
    /// Multiply the color channels by alpha.
    case premultiply
    /// Use the platform default mode.
    case `default`
}
