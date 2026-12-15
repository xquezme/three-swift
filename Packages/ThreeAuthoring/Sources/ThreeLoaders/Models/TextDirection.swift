import ThreeMacros

/// The writing direction used to lay out text glyphs.
@ThreeCaseNames
public enum TextDirection: String, Sendable, Hashable, CaseIterable {
    /// Lay out text from left to right.
    case ltr
    /// Lay out text from right to left.
    case rtl
    /// Lay out text from top to bottom.
    case tb
}
