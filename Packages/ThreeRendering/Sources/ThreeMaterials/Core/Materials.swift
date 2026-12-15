@_spi(ThreeSwiftInternal) import ThreeCore

/// Registry of the built-in material types.
///
/// ```js
/// const material = new THREE.MeshBasicMaterial();
/// ```
///
/// ```swift
/// let material = Materials.create("MeshBasicMaterial")
/// ```
public enum Materials: Sendable {
    /// The Three.js type name for each supported built-in material class.
    public static let typeNames: [MaterialType] = [
        "Material",
        "MeshBasicMaterial",
        "MeshDepthMaterial",
        "MeshDistanceMaterial",
        "MeshLambertMaterial",
        "MeshMatcapMaterial",
        "MeshNormalMaterial",
        "MeshPhongMaterial",
        "MeshPhysicalMaterial",
        "MeshStandardMaterial",
        "MeshToonMaterial",
        "PointsMaterial",
        "LineBasicMaterial",
        "LineDashedMaterial",
        "SpriteMaterial",
        "ShadowMaterial",
        "ShaderMaterial",
        "RawShaderMaterial",
    ]

    /// Creates a built-in material instance for the given Three.js type.
    public static func create(_ type: MaterialType) -> Material? {
        switch type {
        case .material: Material()
        case .meshBasicMaterial: MeshBasicMaterial()
        case .meshDepthMaterial: MeshDepthMaterial()
        case .meshDistanceMaterial: MeshDistanceMaterial()
        case .meshLambertMaterial: MeshLambertMaterial()
        case .meshMatcapMaterial: MeshMatcapMaterial()
        case .meshNormalMaterial: MeshNormalMaterial()
        case .meshPhongMaterial: MeshPhongMaterial()
        case .meshPhysicalMaterial: MeshPhysicalMaterial()
        case .meshStandardMaterial: MeshStandardMaterial()
        case .meshToonMaterial: MeshToonMaterial()
        case .pointsMaterial: PointsMaterial()
        case .lineBasicMaterial: LineBasicMaterial()
        case .lineDashedMaterial: LineDashedMaterial()
        case .spriteMaterial: SpriteMaterial()
        case .shadowMaterial: ShadowMaterial()
        case .shaderMaterial: ShaderMaterial()
        case .rawShaderMaterial: RawShaderMaterial()
        default: nil
        }
    }
}
