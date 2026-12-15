import ThreeMacros

/// A channel edited by the tone curve editor.
@ThreeCaseNames
public enum CurveChannel: String, Sendable, Hashable, CaseIterable {
    /// The master RGB curve.
    case rgb
    /// The red curve.
    case red
    /// The green curve.
    case green
    /// The blue curve.
    case blue
}
