import ThreeMacros

/// The hand that holds a WebXR input source.
@ThreeCaseNames
public enum WebXRHandedness: String, Sendable, Hashable, CaseIterable {
    /// No hand is assigned.
    case none
    /// The left hand.
    case left
    /// The right hand.
    case right
}
