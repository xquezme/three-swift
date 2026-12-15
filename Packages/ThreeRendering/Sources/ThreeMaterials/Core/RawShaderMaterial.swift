@_spi(ThreeSwiftInternal) import ThreeCore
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
@ThreeFlag("isRawShaderMaterial")
@ThreeDefaultInit("RawShaderMaterial")
open class RawShaderMaterial: ShaderMaterial {
}
