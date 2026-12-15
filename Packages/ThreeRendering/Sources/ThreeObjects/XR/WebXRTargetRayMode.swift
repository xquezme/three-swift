import ThreeMacros

/// The target ray mode of a WebXR input source.
@ThreeCaseNames
public enum WebXRTargetRayMode: String, Sendable, Hashable, CaseIterable {
    /// The input source follows a tracked controller.
    case trackedPointer = "tracked-pointer"
    /// The input source follows the gaze of the viewer.
    case gaze
    /// The input source selects on a screen.
    case screen
}
