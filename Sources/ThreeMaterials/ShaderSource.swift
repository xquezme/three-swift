/// The shader source passed to a material's `onBeforeCompile` callback.
///
/// ```js
/// material.onBeforeCompile = ( shader ) => {
///   shader.vertexShader = '// custom\n' + shader.vertexShader;
/// };
/// ```
///
/// ```swift
/// material.onBeforeCompile = { shader in
///     shader.vertexShader = "// custom\n" + shader.vertexShader
/// }
/// ```
public struct ShaderSource: Sendable, Equatable {
    /// The vertex shader source.
    public var vertexShader: String

    /// The fragment shader source.
    public var fragmentShader: String

    /// Shader preprocessor definitions.
    public var defines: [String: String]

    /// Creates a shader source value.
    public init(
        vertexShader: String = "",
        fragmentShader: String = "",
        defines: [String: String] = [:]
    ) {
        self.vertexShader = vertexShader
        self.fragmentShader = fragmentShader
        self.defines = defines
    }
}
