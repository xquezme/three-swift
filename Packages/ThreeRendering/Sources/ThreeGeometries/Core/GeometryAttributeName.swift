/// The name of a geometry attribute.
///
/// Built-in Three.js attributes have dedicated cases. Use `custom(_:)` for
/// application-specific attribute names. String literals resolve to the matching
/// built-in case or to `custom(_:)`.
public enum GeometryAttributeName: Hashable, Comparable, Sendable, RawRepresentable, ExpressibleByStringLiteral,
    CustomStringConvertible
{
    case position
    case normal
    case tangent
    case uv
    case uv1
    case uv2
    case uv3
    case uv4
    case color
    case skinIndex
    case skinWeight
    case lineDistance
    case instanceStart
    case instanceEnd
    case instanceColorStart
    case instanceColorEnd
    case instanceDistanceStart
    case instanceDistanceEnd
    case instanceUVW
    case partId
    case covariance
    case sphericalHarmonics1
    case sphericalHarmonics2
    case sphericalHarmonics3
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
        case .position: "position"
        case .normal: "normal"
        case .tangent: "tangent"
        case .uv: "uv"
        case .uv1: "uv1"
        case .uv2: "uv2"
        case .uv3: "uv3"
        case .uv4: "uv4"
        case .color: "color"
        case .skinIndex: "skinIndex"
        case .skinWeight: "skinWeight"
        case .lineDistance: "lineDistance"
        case .instanceStart: "instanceStart"
        case .instanceEnd: "instanceEnd"
        case .instanceColorStart: "instanceColorStart"
        case .instanceColorEnd: "instanceColorEnd"
        case .instanceDistanceStart: "instanceDistanceStart"
        case .instanceDistanceEnd: "instanceDistanceEnd"
        case .instanceUVW: "instanceUVW"
        case .partId: "partId"
        case .covariance: "covariance"
        case .sphericalHarmonics1: "sphericalHarmonics1"
        case .sphericalHarmonics2: "sphericalHarmonics2"
        case .sphericalHarmonics3: "sphericalHarmonics3"
        case .custom(let name): name
        }
    }

    public var description: String { rawValue }

    public static func < (lhs: GeometryAttributeName, rhs: GeometryAttributeName) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    /// Returns the spherical harmonics attribute for the given band.
    public static func sphericalHarmonics(_ degree: Int) -> GeometryAttributeName {
        switch degree {
        case 1: .sphericalHarmonics1
        case 2: .sphericalHarmonics2
        case 3: .sphericalHarmonics3
        default: .custom("sphericalHarmonics\(degree)")
        }
    }

    /// Returns the UV attribute for the given texture channel.
    public static func uvChannel(_ channel: Int) -> GeometryAttributeName {
        switch channel {
        case 1: .uv1
        case 2: .uv2
        case 3: .uv3
        case 4: .uv4
        default: channel <= 0 ? .uv : .custom("uv\(channel)")
        }
    }

    private static func resolve(_ rawValue: String) -> GeometryAttributeName {
        switch rawValue {
        case "position": .position
        case "normal": .normal
        case "tangent": .tangent
        case "uv": .uv
        case "uv1": .uv1
        case "uv2": .uv2
        case "uv3": .uv3
        case "uv4": .uv4
        case "color": .color
        case "skinIndex": .skinIndex
        case "skinWeight": .skinWeight
        case "lineDistance": .lineDistance
        case "instanceStart": .instanceStart
        case "instanceEnd": .instanceEnd
        case "instanceColorStart": .instanceColorStart
        case "instanceColorEnd": .instanceColorEnd
        case "instanceDistanceStart": .instanceDistanceStart
        case "instanceDistanceEnd": .instanceDistanceEnd
        case "instanceUVW": .instanceUVW
        case "partId": .partId
        case "covariance": .covariance
        case "sphericalHarmonics1": .sphericalHarmonics1
        case "sphericalHarmonics2": .sphericalHarmonics2
        case "sphericalHarmonics3": .sphericalHarmonics3
        default: .custom(rawValue)
        }
    }
}
