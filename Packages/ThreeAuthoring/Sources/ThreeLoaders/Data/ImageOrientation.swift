import ThreeMacros

/// The orientation of an image bitmap.
@ThreeCaseNames
public enum ImageOrientation: String, Sendable, Hashable, CaseIterable {
    /// Keep the decoded image orientation.
    case none
    /// Flip the decoded image vertically.
    case flipY
}
