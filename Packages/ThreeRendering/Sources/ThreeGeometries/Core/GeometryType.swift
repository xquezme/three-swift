import Foundation

/// Built-in geometry type names.
///
/// Use `custom(_:)` for application-specific subclasses. String literals resolve
/// to the matching built-in case or to `custom(_:)`.
public enum GeometryType: Hashable, Comparable, Sendable, RawRepresentable, ExpressibleByStringLiteral,
    CustomStringConvertible
{
    case bufferGeometry
    case instancedBufferGeometry
    case boxGeometry
    case capsuleGeometry
    case circleGeometry
    case coneGeometry
    case cylinderGeometry
    case dodecahedronGeometry
    case edgesGeometry
    case extrudeGeometry
    case icosahedronGeometry
    case latheGeometry
    case loftGeometry
    case octahedronGeometry
    case parametricGeometry
    case planeGeometry
    case polyhedronGeometry
    case ringGeometry
    case roundedBoxGeometry
    case shapeGeometry
    case sphereGeometry
    case teapotGeometry
    case tetrahedronGeometry
    case torusGeometry
    case torusKnotGeometry
    case tubeGeometry
    case wireframeGeometry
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
        case .bufferGeometry: "BufferGeometry"
        case .instancedBufferGeometry: "InstancedBufferGeometry"
        case .boxGeometry: "BoxGeometry"
        case .capsuleGeometry: "CapsuleGeometry"
        case .circleGeometry: "CircleGeometry"
        case .coneGeometry: "ConeGeometry"
        case .cylinderGeometry: "CylinderGeometry"
        case .dodecahedronGeometry: "DodecahedronGeometry"
        case .edgesGeometry: "EdgesGeometry"
        case .extrudeGeometry: "ExtrudeGeometry"
        case .icosahedronGeometry: "IcosahedronGeometry"
        case .latheGeometry: "LatheGeometry"
        case .loftGeometry: "LoftGeometry"
        case .octahedronGeometry: "OctahedronGeometry"
        case .parametricGeometry: "ParametricGeometry"
        case .planeGeometry: "PlaneGeometry"
        case .polyhedronGeometry: "PolyhedronGeometry"
        case .ringGeometry: "RingGeometry"
        case .roundedBoxGeometry: "RoundedBoxGeometry"
        case .shapeGeometry: "ShapeGeometry"
        case .sphereGeometry: "SphereGeometry"
        case .teapotGeometry: "TeapotGeometry"
        case .tetrahedronGeometry: "TetrahedronGeometry"
        case .torusGeometry: "TorusGeometry"
        case .torusKnotGeometry: "TorusKnotGeometry"
        case .tubeGeometry: "TubeGeometry"
        case .wireframeGeometry: "WireframeGeometry"
        case .custom(let value): value
        }
    }

    public var description: String { rawValue }

    public static func < (lhs: GeometryType, rhs: GeometryType) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    private static func resolve(_ rawValue: String) -> GeometryType {
        switch rawValue {
        case "BufferGeometry": .bufferGeometry
        case "InstancedBufferGeometry": .instancedBufferGeometry
        case "BoxGeometry": .boxGeometry
        case "CapsuleGeometry": .capsuleGeometry
        case "CircleGeometry": .circleGeometry
        case "ConeGeometry": .coneGeometry
        case "CylinderGeometry": .cylinderGeometry
        case "DodecahedronGeometry": .dodecahedronGeometry
        case "EdgesGeometry": .edgesGeometry
        case "ExtrudeGeometry": .extrudeGeometry
        case "IcosahedronGeometry": .icosahedronGeometry
        case "LatheGeometry": .latheGeometry
        case "LoftGeometry": .loftGeometry
        case "OctahedronGeometry": .octahedronGeometry
        case "ParametricGeometry": .parametricGeometry
        case "PlaneGeometry": .planeGeometry
        case "PolyhedronGeometry": .polyhedronGeometry
        case "RingGeometry": .ringGeometry
        case "RoundedBoxGeometry": .roundedBoxGeometry
        case "ShapeGeometry": .shapeGeometry
        case "SphereGeometry": .sphereGeometry
        case "TeapotGeometry": .teapotGeometry
        case "TetrahedronGeometry": .tetrahedronGeometry
        case "TorusGeometry": .torusGeometry
        case "TorusKnotGeometry": .torusKnotGeometry
        case "TubeGeometry": .tubeGeometry
        case "WireframeGeometry": .wireframeGeometry
        default: .custom(rawValue)
        }
    }
}
