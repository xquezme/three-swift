// Verifies every public export of the three.js r187 core entry point exists in ThreeSwift.
// Usage: swift Scripts/check-api-parity.swift

import Foundation

let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()

let coreExports = [
    "AmbientLight", "AnimationAction", "AnimationClip", "AnimationLoader", "AnimationMixer", "AnimationObjectGroup",
    "AnimationUtils", "ArcCurve", "ArrayCamera", "ArrowHelper", "Audio", "AudioAnalyser",
    "AudioContext", "AudioListener", "AudioLoader", "AxesHelper", "BatchedMesh", "BezierInterpolant",
    "Bone", "BooleanKeyframeTrack", "Box2", "Box3", "Box3Helper", "BoxGeometry",
    "BoxHelper", "BufferAttribute", "BufferGeometry", "BufferGeometryLoader", "Cache", "Camera",
    "CameraHelper", "CanvasTexture", "CapsuleGeometry", "CatmullRomCurve3", "CircleGeometry", "Clock",
    "Color", "ColorKeyframeTrack", "ColorManagement", "CompressedArrayTexture", "CompressedCubeTexture", "CompressedTexture",
    "CompressedTextureLoader", "ConeGeometry", "Controls", "CubeCamera", "CubeDepthTexture", "CubeTexture",
    "CubeTextureLoader", "CubicBezierCurve", "CubicBezierCurve3", "CubicInterpolant", "Curve", "CurvePath",
    "CylinderGeometry", "Cylindrical", "Data3DTexture", "DataArrayTexture", "DataTexture", "DataTextureLoader",
    "DataUtils", "DefaultLoadingManager", "DepthTexture", "DirectionalLight", "DirectionalLightHelper", "DiscreteInterpolant",
    "DodecahedronGeometry", "EdgesGeometry", "EllipseCurve", "Euler", "EventDispatcher", "ExternalTexture",
    "ExtrudeGeometry", "FileLoader", "Float16BufferAttribute", "Float32BufferAttribute", "Fog", "FogExp2",
    "FramebufferTexture", "Frustum", "FrustumArray", "GLBufferAttribute", "GridHelper", "Group",
    "HTMLTexture", "HemisphereLight", "HemisphereLightHelper", "IcosahedronGeometry", "ImageBitmapLoader", "ImageLoader",
    "ImageUtils", "InstancedBufferAttribute", "InstancedBufferGeometry", "InstancedInterleavedBuffer", "InstancedMesh", "Int16BufferAttribute",
    "Int32BufferAttribute", "Int8BufferAttribute", "InterleavedBuffer", "InterleavedBufferAttribute", "Interpolant", "KeyframeTrack",
    "LOD", "LatheGeometry", "Layers", "Light", "LightProbe", "LightShadow",
    "Line", "Line3", "LineBasicMaterial", "LineCurve", "LineCurve3", "LineDashedMaterial",
    "LineLoop", "LineSegments", "LinearInterpolant", "Loader", "LoaderUtils", "LoadingManager",
    "Material", "MaterialLoader", "MathUtils", "Matrix2", "Matrix3", "Matrix4",
    "Mesh", "MeshBasicMaterial", "MeshDepthMaterial", "MeshDistanceMaterial", "MeshLambertMaterial", "MeshMatcapMaterial",
    "MeshNormalMaterial", "MeshPhongMaterial", "MeshPhysicalMaterial", "MeshStandardMaterial", "MeshToonMaterial", "NumberKeyframeTrack",
    "Object3D", "ObjectLoader", "OctahedronGeometry", "OrthographicCamera", "PMREMGenerator", "Path",
    "PerspectiveCamera", "Plane", "PlaneGeometry", "PlaneHelper", "PointLight", "PointLightHelper",
    "Points", "PointsMaterial", "PolarGridHelper", "PolyhedronGeometry", "PositionalAudio", "PropertyBinding",
    "PropertyMixer", "QuadraticBezierCurve", "QuadraticBezierCurve3", "Quaternion", "QuaternionKeyframeTrack", "QuaternionLinearInterpolant",
    "RawShaderMaterial", "Ray", "Raycaster", "RectAreaLight", "RenderTarget", "RenderTarget3D",
    "RingGeometry", "Scene", "ShaderChunk", "ShaderLib", "ShaderMaterial", "ShadowMaterial",
    "Shape", "ShapeGeometry", "ShapePath", "ShapeUtils", "Skeleton", "SkeletonHelper",
    "SkinnedMesh", "Source", "Sphere", "SphereGeometry", "Spherical", "SphericalHarmonics3",
    "SplineCurve", "SpotLight", "SpotLightHelper", "Sprite", "SpriteMaterial", "StereoCamera",
    "StringKeyframeTrack", "TetrahedronGeometry", "Texture", "TextureLoader", "TextureSource", "TextureUtils",
    "Timer", "TorusGeometry", "TorusKnotGeometry", "Triangle", "TubeGeometry", "Uint16BufferAttribute",
    "Uint32BufferAttribute", "Uint8BufferAttribute", "Uint8ClampedBufferAttribute", "Uniform", "UniformsGroup", "UniformsLib",
    "UniformsUtils", "Vector2", "Vector3", "Vector4", "VectorKeyframeTrack", "VideoFrameTexture",
    "VideoTexture", "WebGL3DRenderTarget", "WebGLArrayRenderTarget", "WebGLCubeRenderTarget", "WebGLRenderTarget", "WebGLRenderer",
    "WebGLUtils", "WebXRController", "WireframeGeometry", "createCanvasElement", "error", "getConsoleFunction",
    "log", "setConsoleFunction", "warn", "warnOnce",
]

let sourceRoot = root.appendingPathComponent("Sources")
let enumerator = FileManager.default.enumerator(at: sourceRoot, includingPropertiesForKeys: nil)
var publicSource = ""
while let url = enumerator?.nextObject() as? URL {
    guard url.pathExtension == "swift" else { continue }
    if let text = try? String(contentsOf: url, encoding: .utf8) {
        publicSource += text + "\n"
    }
}
let nsSource = publicSource as NSString
var missing: [String] = []
for name in coreExports {
    let pattern = "\\b(?:class|struct|enum|protocol|actor|typealias|func|let|var)\\s+" + NSRegularExpression.escapedPattern(for: name) + "\\b"
    guard let regex = try? NSRegularExpression(pattern: pattern) else {
        missing.append(name)
        continue
    }
    let range = NSRange(location: 0, length: nsSource.length)
    if regex.firstMatch(in: publicSource, range: range) == nil {
        missing.append(name)
    }
}
if missing.isEmpty {
    print("API parity ok: \(coreExports.count)/\(coreExports.count) core three.js r187 public exports present")
} else {
    for name in missing.sorted() {
        print("ERROR: missing three.js core public API: \(name)")
    }
    exit(1)
}
