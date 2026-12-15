import ThreeMacros

/// The severity of a MaterialX diagnostic entry.
@ThreeCaseNames
public enum MaterialXLogSeverity: String, Sendable, Hashable, CaseIterable {
    /// An error that prevents correct translation.
    case error
    /// A warning about a translation detail.
    case warning
}
