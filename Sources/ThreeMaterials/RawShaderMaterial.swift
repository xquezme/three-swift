import ThreeCore
import ThreeMacros

/// A material for custom shaders without built-in shader prefix injection.
///
/// ```js
/// const material = new THREE.RawShaderMaterial( { vertexShader, fragmentShader } );
/// ```
///
/// ```swift
/// let material = RawShaderMaterial(parameters: .init(vertexShader: vertexShader, fragmentShader: fragmentShader))
/// ```
@MainActor
@ThreeFlag("isRawShaderMaterial")
open class RawShaderMaterial: ShaderMaterial {
    /// The constructor parameters accepted by `RawShaderMaterial`.
    public typealias Parameters = ShaderMaterial.Parameters

    /// Creates a material with default values.
    public required init() {
        super.init()
        type = "RawShaderMaterial"
    }
}
