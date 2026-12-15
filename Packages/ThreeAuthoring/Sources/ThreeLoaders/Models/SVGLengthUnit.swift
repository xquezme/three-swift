import ThreeMacros

/// The unit of an SVG length value.
@ThreeCaseNames
public enum SVGLengthUnit: String, Sendable, Hashable, CaseIterable {
    /// Measure the length in pixels.
    case px
    /// Measure the length in points.
    case pt
    /// Measure the length in picas.
    case pc
    /// Measure the length in millimeters.
    case mm
    /// Measure the length in centimeters.
    case cm
    /// Measure the length in inches.
    case `in`
}
