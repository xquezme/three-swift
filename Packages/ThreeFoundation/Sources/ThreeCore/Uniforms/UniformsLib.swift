import CoreGraphics
import Foundation
@_spi(ThreeSwiftInternal) import ThreeMath

/// Shared uniform definitions used by Three.js built-in shader programs.
///
/// The values mirror the GLSL uniform library names. ThreeSwift's Metal shader
/// pipeline packs the same data into typed uniform structs, and these groups are
/// available for custom material translation and tooling.
///
/// ```js
/// const uniforms = THREE.UniformsUtils.clone( THREE.UniformsLib.common );
/// ```
///
/// ```swift
/// let uniforms = UniformsUtils.cloneUniforms(UniformsLib.common)
/// ```
public enum UniformsLib: Sendable {
    nonisolated(unsafe) public static let common: [String: Uniform] = [
        "diffuse": Uniform(Color(0xffffff)),
        "opacity": Uniform(Float(1)),
        "map": Uniform(NSNull()),
        "mapTransform": Uniform(Matrix3()),
        "alphaMap": Uniform(NSNull()),
        "alphaMapTransform": Uniform(Matrix3()),
        "alphaTest": Uniform(Float(0)),
    ]

    nonisolated(unsafe) public static let specularmap: [String: Uniform] = [
        "specularMap": Uniform(NSNull()),
        "specularMapTransform": Uniform(Matrix3()),
    ]

    nonisolated(unsafe) public static let envmap: [String: Uniform] = [
        "envMap": Uniform(NSNull()),
        "envMapRotation": Uniform(Matrix3()),
        "reflectivity": Uniform(Float(1)),
        "ior": Uniform(Float(1.5)),
        "refractionRatio": Uniform(Float(0.98)),
        "dfgLUT": Uniform(NSNull()),
    ]

    nonisolated(unsafe) public static let aomap: [String: Uniform] = [
        "aoMap": Uniform(NSNull()),
        "aoMapIntensity": Uniform(Float(1)),
        "aoMapTransform": Uniform(Matrix3()),
    ]

    nonisolated(unsafe) public static let lightmap: [String: Uniform] = [
        "lightMap": Uniform(NSNull()),
        "lightMapIntensity": Uniform(Float(1)),
        "lightMapTransform": Uniform(Matrix3()),
    ]

    nonisolated(unsafe) public static let bumpmap: [String: Uniform] = [
        "bumpMap": Uniform(NSNull()),
        "bumpMapTransform": Uniform(Matrix3()),
        "bumpScale": Uniform(Float(1)),
    ]

    nonisolated(unsafe) public static let normalmap: [String: Uniform] = [
        "normalMap": Uniform(NSNull()),
        "normalMapTransform": Uniform(Matrix3()),
        "normalScale": Uniform(Vector2(1, 1)),
    ]

    nonisolated(unsafe) public static let displacementmap: [String: Uniform] = [
        "displacementMap": Uniform(NSNull()),
        "displacementMapTransform": Uniform(Matrix3()),
        "displacementScale": Uniform(Float(1)),
        "displacementBias": Uniform(Float(0)),
    ]

    nonisolated(unsafe) public static let roughnessmap: [String: Uniform] = [
        "roughnessMap": Uniform(NSNull()),
        "roughnessMapTransform": Uniform(Matrix3()),
    ]

    nonisolated(unsafe) public static let metalnessmap: [String: Uniform] = [
        "metalnessMap": Uniform(NSNull()),
        "metalnessMapTransform": Uniform(Matrix3()),
    ]

    nonisolated(unsafe) public static let emissivemap: [String: Uniform] = [
        "emissiveMap": Uniform(NSNull()),
        "emissiveMapIntensity": Uniform(Float(1)),
        "emissiveMapTransform": Uniform(Matrix3()),
    ]

    nonisolated(unsafe) public static let gradientmap: [String: Uniform] = [
        "gradientMap": Uniform(NSNull())
    ]

    nonisolated(unsafe) public static let fog: [String: Uniform] = [
        "fogDensity": Uniform(Float(0.00025)),
        "fogNear": Uniform(Float(1)),
        "fogFar": Uniform(Float(2000)),
        "fogColor": Uniform(Color(0xffffff)),
    ]

    nonisolated(unsafe) public static let lights: [String: Uniform] = [
        "ambientLightColor": Uniform([Color]()),
        "directionalLights": Uniform([Any]()),
        "directionalLightShadows": Uniform([Any]()),
        "pointLights": Uniform([Any]()),
        "pointLightShadows": Uniform([Any]()),
        "spotLights": Uniform([Any]()),
        "spotLightShadows": Uniform([Any]()),
        "hemisphereLights": Uniform([Any]()),
        "lightProbe": Uniform([Any]()),
    ]
}
