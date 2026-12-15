import CoreGraphics
import simd

/// Swift mirror of the `ThreePointsUniforms` MSL struct, ordered to match its buffer layout.
struct ThreePointsUniforms: Sendable {
    var modelViewMatrix: simd_float4x4
    var projectionMatrix: simd_float4x4
    var mapTransform: simd_float3x3
    var color: SIMD4<Float>
    var fogColor: SIMD3<Float>
    var opacity: Float
    var alphaTest: Float
    var size: Float
    var scale: Float
    var fogNear: Float
    var fogFar: Float
    var fogDensity: Float
    var toneMappingExposure: Float
}
