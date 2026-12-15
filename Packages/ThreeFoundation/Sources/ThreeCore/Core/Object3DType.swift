import Foundation

/// Built-in `Object3D` type names.
///
/// Use `custom(_:)` for application-specific subclasses. String literals resolve
/// to the matching built-in case or to `custom(_:)`.
public enum Object3DType: Hashable, Comparable, Sendable, RawRepresentable, ExpressibleByStringLiteral,
    CustomStringConvertible
{
    case object3D
    case group
    case scene
    case mesh
    case instancedMesh
    case batchedMesh
    case skinnedMesh
    case bone
    case line
    case lineSegments
    case lineLoop
    case points
    case sprite
    case camera
    case perspectiveCamera
    case orthographicCamera
    case arrayCamera
    case cubeCamera
    case stereoCamera
    case light
    case ambientLight
    case directionalLight
    case hemisphereLight
    case pointLight
    case spotLight
    case rectAreaLight
    case lightProbe
    case lod
    case clippingGroup
    case sky
    case skyMesh
    case waterMesh
    case water2Mesh
    case sunLight
    case gaussianSplat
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
        case .object3D: "Object3D"
        case .group: "Group"
        case .scene: "Scene"
        case .mesh: "Mesh"
        case .instancedMesh: "InstancedMesh"
        case .batchedMesh: "BatchedMesh"
        case .skinnedMesh: "SkinnedMesh"
        case .bone: "Bone"
        case .line: "Line"
        case .lineSegments: "LineSegments"
        case .lineLoop: "LineLoop"
        case .points: "Points"
        case .sprite: "Sprite"
        case .camera: "Camera"
        case .perspectiveCamera: "PerspectiveCamera"
        case .orthographicCamera: "OrthographicCamera"
        case .arrayCamera: "ArrayCamera"
        case .cubeCamera: "CubeCamera"
        case .stereoCamera: "StereoCamera"
        case .light: "Light"
        case .ambientLight: "AmbientLight"
        case .directionalLight: "DirectionalLight"
        case .hemisphereLight: "HemisphereLight"
        case .pointLight: "PointLight"
        case .spotLight: "SpotLight"
        case .rectAreaLight: "RectAreaLight"
        case .lightProbe: "LightProbe"
        case .lod: "LOD"
        case .clippingGroup: "ClippingGroup"
        case .sky: "Sky"
        case .skyMesh: "SkyMesh"
        case .waterMesh: "WaterMesh"
        case .water2Mesh: "Water2Mesh"
        case .sunLight: "SunLight"
        case .gaussianSplat: "GaussianSplat"
        case .custom(let value): value
        }
    }

    public var description: String { rawValue }

    public static func < (lhs: Object3DType, rhs: Object3DType) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    private static func resolve(_ rawValue: String) -> Object3DType {
        switch rawValue {
        case "Object3D": .object3D
        case "Group": .group
        case "Scene": .scene
        case "Mesh": .mesh
        case "InstancedMesh": .instancedMesh
        case "BatchedMesh": .batchedMesh
        case "SkinnedMesh": .skinnedMesh
        case "Bone": .bone
        case "Line": .line
        case "LineSegments": .lineSegments
        case "LineLoop": .lineLoop
        case "Points": .points
        case "Sprite": .sprite
        case "Camera": .camera
        case "PerspectiveCamera": .perspectiveCamera
        case "OrthographicCamera": .orthographicCamera
        case "ArrayCamera": .arrayCamera
        case "CubeCamera": .cubeCamera
        case "StereoCamera": .stereoCamera
        case "Light": .light
        case "AmbientLight": .ambientLight
        case "DirectionalLight": .directionalLight
        case "HemisphereLight": .hemisphereLight
        case "PointLight": .pointLight
        case "SpotLight": .spotLight
        case "RectAreaLight": .rectAreaLight
        case "LightProbe": .lightProbe
        case "LOD": .lod
        case "ClippingGroup": .clippingGroup
        case "Sky": .sky
        case "SkyMesh": .skyMesh
        case "WaterMesh": .waterMesh
        case "Water2Mesh": .water2Mesh
        case "SunLight": .sunLight
        case "GaussianSplat": .gaussianSplat
        default: .custom(rawValue)
        }
    }
}
