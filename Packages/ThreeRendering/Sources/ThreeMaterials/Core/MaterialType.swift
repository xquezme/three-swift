import Foundation

/// Built-in material type names.
///
/// Use `custom(_:)` for application-specific subclasses. String literals resolve
/// to the matching built-in case or to `custom(_:)`.
public enum MaterialType: Hashable, Comparable, Sendable, RawRepresentable, ExpressibleByStringLiteral,
    CustomStringConvertible
{
    case material
    case meshBasicMaterial
    case meshDepthMaterial
    case meshDistanceMaterial
    case meshLambertMaterial
    case meshMatcapMaterial
    case meshNormalMaterial
    case meshPhongMaterial
    case meshStandardMaterial
    case meshPhysicalMaterial
    case meshToonMaterial
    case pointsMaterial
    case lineBasicMaterial
    case lineDashedMaterial
    case spriteMaterial
    case shadowMaterial
    case shaderMaterial
    case rawShaderMaterial
    case ldrawConditionalLineMaterial
    case nodeMaterial
    case meshBasicNodeMaterial
    case nodeMaterialInstance
    case woodNodeMaterial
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
        case .material: "Material"
        case .meshBasicMaterial: "MeshBasicMaterial"
        case .meshDepthMaterial: "MeshDepthMaterial"
        case .meshDistanceMaterial: "MeshDistanceMaterial"
        case .meshLambertMaterial: "MeshLambertMaterial"
        case .meshMatcapMaterial: "MeshMatcapMaterial"
        case .meshNormalMaterial: "MeshNormalMaterial"
        case .meshPhongMaterial: "MeshPhongMaterial"
        case .meshStandardMaterial: "MeshStandardMaterial"
        case .meshPhysicalMaterial: "MeshPhysicalMaterial"
        case .meshToonMaterial: "MeshToonMaterial"
        case .pointsMaterial: "PointsMaterial"
        case .lineBasicMaterial: "LineBasicMaterial"
        case .lineDashedMaterial: "LineDashedMaterial"
        case .spriteMaterial: "SpriteMaterial"
        case .shadowMaterial: "ShadowMaterial"
        case .shaderMaterial: "ShaderMaterial"
        case .rawShaderMaterial: "RawShaderMaterial"
        case .ldrawConditionalLineMaterial: "LDrawConditionalLineMaterial"
        case .nodeMaterial: "NodeMaterial"
        case .meshBasicNodeMaterial: "MeshBasicNodeMaterial"
        case .nodeMaterialInstance: "NodeMaterialInstance"
        case .woodNodeMaterial: "WoodNodeMaterial"
        case .custom(let value): value
        }
    }

    public var description: String { rawValue }

    public static func < (lhs: MaterialType, rhs: MaterialType) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    private static func resolve(_ rawValue: String) -> MaterialType {
        switch rawValue {
        case "Material": .material
        case "MeshBasicMaterial": .meshBasicMaterial
        case "MeshDepthMaterial": .meshDepthMaterial
        case "MeshDistanceMaterial": .meshDistanceMaterial
        case "MeshLambertMaterial": .meshLambertMaterial
        case "MeshMatcapMaterial": .meshMatcapMaterial
        case "MeshNormalMaterial": .meshNormalMaterial
        case "MeshPhongMaterial": .meshPhongMaterial
        case "MeshStandardMaterial": .meshStandardMaterial
        case "MeshPhysicalMaterial": .meshPhysicalMaterial
        case "MeshToonMaterial": .meshToonMaterial
        case "PointsMaterial": .pointsMaterial
        case "LineBasicMaterial": .lineBasicMaterial
        case "LineDashedMaterial": .lineDashedMaterial
        case "SpriteMaterial": .spriteMaterial
        case "ShadowMaterial": .shadowMaterial
        case "ShaderMaterial": .shaderMaterial
        case "RawShaderMaterial": .rawShaderMaterial
        case "LDrawConditionalLineMaterial": .ldrawConditionalLineMaterial
        case "NodeMaterial": .nodeMaterial
        case "MeshBasicNodeMaterial": .meshBasicNodeMaterial
        case "NodeMaterialInstance": .nodeMaterialInstance
        case "WoodNodeMaterial": .woodNodeMaterial
        default: .custom(rawValue)
        }
    }
}
