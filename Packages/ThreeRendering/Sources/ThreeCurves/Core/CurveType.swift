import Foundation

/// Built-in curve and path type names.
///
/// Use `custom(_:)` for application-specific subclasses. String literals resolve
/// to the matching built-in case or to `custom(_:)`.
public enum CurveType: Hashable, Comparable, Sendable, RawRepresentable, ExpressibleByStringLiteral,
    CustomStringConvertible
{
    case curve
    case lineCurve
    case lineCurve3
    case quadraticBezierCurve
    case quadraticBezierCurve3
    case cubicBezierCurve
    case cubicBezierCurve3
    case ellipseCurve
    case arcCurve
    case splineCurve
    case catmullRomCurve3
    case nurbsCurve
    case path
    case shape
    case curvePath
    case shapePath
    case custom(String)

    public typealias RawValue = String

    public init?(rawValue: String) {
        self = Self.resolve(rawValue)
    }

    public init(_ rawValue: String) {
        self = Self.resolve(rawValue)
    }

    public init(stringLiteral value: String) {
        self = Self.resolve(value)
    }

    public var rawValue: String {
        switch self {
        case .curve: "Curve"
        case .lineCurve: "LineCurve"
        case .lineCurve3: "LineCurve3"
        case .quadraticBezierCurve: "QuadraticBezierCurve"
        case .quadraticBezierCurve3: "QuadraticBezierCurve3"
        case .cubicBezierCurve: "CubicBezierCurve"
        case .cubicBezierCurve3: "CubicBezierCurve3"
        case .ellipseCurve: "EllipseCurve"
        case .arcCurve: "ArcCurve"
        case .splineCurve: "SplineCurve"
        case .catmullRomCurve3: "CatmullRomCurve3"
        case .nurbsCurve: "NURBSCurve"
        case .path: "Path"
        case .shape: "Shape"
        case .curvePath: "CurvePath"
        case .shapePath: "ShapePath"
        case .custom(let value): value
        }
    }

    public var description: String { rawValue }

    public static func < (lhs: CurveType, rhs: CurveType) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    private static func resolve(_ rawValue: String) -> CurveType {
        switch rawValue {
        case "Curve": .curve
        case "LineCurve": .lineCurve
        case "LineCurve3": .lineCurve3
        case "QuadraticBezierCurve": .quadraticBezierCurve
        case "QuadraticBezierCurve3": .quadraticBezierCurve3
        case "CubicBezierCurve": .cubicBezierCurve
        case "CubicBezierCurve3": .cubicBezierCurve3
        case "EllipseCurve": .ellipseCurve
        case "ArcCurve": .arcCurve
        case "SplineCurve": .splineCurve
        case "CatmullRomCurve3": .catmullRomCurve3
        case "NURBSCurve": .nurbsCurve
        case "Path": .path
        case "Shape": .shape
        case "CurvePath": .curvePath
        case "ShapePath": .shapePath
        default: .custom(rawValue)
        }
    }
}
